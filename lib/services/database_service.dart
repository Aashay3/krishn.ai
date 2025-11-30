import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/chat_message.dart';
import '../models/conversation.dart';

/// SQLite Database Service for offline chat storage
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'krishna_ai.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    // Create user profile table
    await db.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Create conversations table
    await db.execute('''
      CREATE TABLE conversations (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Create messages table
    await db.execute('''
      CREATE TABLE messages (
        id TEXT PRIMARY KEY,
        conversation_id TEXT NOT NULL,
        content TEXT NOT NULL,
        is_user INTEGER NOT NULL,
        is_voice INTEGER DEFAULT 0,
        timestamp TEXT NOT NULL,
        FOREIGN KEY (conversation_id) REFERENCES conversations (id) ON DELETE CASCADE
      )
    ''');

    // Create index for faster queries
    await db.execute('''
      CREATE INDEX idx_messages_conversation ON messages (conversation_id)
    ''');
  }

  Future<void> _upgradeDatabase(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add user profile table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS user_profile (
          id INTEGER PRIMARY KEY,
          name TEXT NOT NULL,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
    }
  }

  // ========== USER PROFILE OPERATIONS ==========

  /// Save user name
  Future<void> saveUserName(String name) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();

    // Check if profile exists
    final existing = await db.query('user_profile', limit: 1);

    if (existing.isEmpty) {
      await db.insert('user_profile', {
        'id': 1,
        'name': name,
        'created_at': now,
        'updated_at': now,
      });
    } else {
      await db.update(
        'user_profile',
        {'name': name, 'updated_at': now},
        where: 'id = ?',
        whereArgs: [1],
      );
    }
  }

  /// Get user name
  Future<String?> getUserName() async {
    final db = await database;
    final result = await db.query('user_profile', limit: 1);

    if (result.isEmpty) return null;
    return result.first['name'] as String?;
  }

  /// Check if user name exists
  Future<bool> hasUserName() async {
    final name = await getUserName();
    return name != null && name.isNotEmpty;
  }

  // ========== CONVERSATION OPERATIONS ==========

  /// Insert a new conversation
  Future<void> insertConversation(Conversation conversation) async {
    final db = await database;
    await db.insert(
      'conversations',
      {
        'id': conversation.id,
        'title': conversation.title,
        'created_at': conversation.createdAt.toIso8601String(),
        'updated_at': conversation.updatedAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Update an existing conversation
  Future<void> updateConversation(Conversation conversation) async {
    final db = await database;
    await db.update(
      'conversations',
      {
        'title': conversation.title,
        'updated_at': conversation.updatedAt.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [conversation.id],
    );
  }

  /// Get all conversations ordered by updated_at descending
  Future<List<Conversation>> getAllConversations() async {
    final db = await database;
    final List<Map<String, dynamic>> conversationMaps = await db.query(
      'conversations',
      orderBy: 'updated_at DESC',
    );

    List<Conversation> conversations = [];
    for (var convMap in conversationMaps) {
      final messages = await getMessagesForConversation(convMap['id'] as String);
      conversations.add(Conversation(
        id: convMap['id'] as String,
        title: convMap['title'] as String,
        createdAt: DateTime.parse(convMap['created_at'] as String),
        updatedAt: DateTime.parse(convMap['updated_at'] as String),
        messages: messages,
      ));
    }

    return conversations;
  }

  /// Get a single conversation by ID
  Future<Conversation?> getConversation(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'conversations',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;

    final convMap = maps.first;
    final messages = await getMessagesForConversation(id);

    return Conversation(
      id: convMap['id'] as String,
      title: convMap['title'] as String,
      createdAt: DateTime.parse(convMap['created_at'] as String),
      updatedAt: DateTime.parse(convMap['updated_at'] as String),
      messages: messages,
    );
  }

  /// Delete a conversation and its messages
  Future<void> deleteConversation(String id) async {
    final db = await database;
    await db.delete('messages', where: 'conversation_id = ?', whereArgs: [id]);
    await db.delete('conversations', where: 'id = ?', whereArgs: [id]);
  }

  /// Delete all conversations and messages
  Future<void> deleteAllConversations() async {
    final db = await database;
    await db.delete('messages');
    await db.delete('conversations');
  }

  // ========== MESSAGE OPERATIONS ==========

  /// Insert a new message
  Future<void> insertMessage(String conversationId, ChatMessage message, {bool isVoice = false}) async {
    final db = await database;
    await db.insert(
      'messages',
      {
        'id': message.id,
        'conversation_id': conversationId,
        'content': message.content,
        'is_user': message.isUser ? 1 : 0,
        'is_voice': isVoice ? 1 : 0,
        'timestamp': message.timestamp.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Update a message content (for streaming updates)
  Future<void> updateMessage(String messageId, String content) async {
    final db = await database;
    await db.update(
      'messages',
      {'content': content},
      where: 'id = ?',
      whereArgs: [messageId],
    );
  }

  /// Get all messages for a conversation
  Future<List<ChatMessage>> getMessagesForConversation(String conversationId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'messages',
      where: 'conversation_id = ?',
      whereArgs: [conversationId],
      orderBy: 'timestamp ASC',
    );

    return maps.map((map) => ChatMessage(
      id: map['id'] as String,
      content: map['content'] as String,
      isUser: (map['is_user'] as int) == 1,
      timestamp: DateTime.parse(map['timestamp'] as String),
    )).toList();
  }

  /// Delete a specific message
  Future<void> deleteMessage(String messageId) async {
    final db = await database;
    await db.delete('messages', where: 'id = ?', whereArgs: [messageId]);
  }

  /// Get the last message pair (user question + AI answer) for sharing
  Future<Map<String, String>?> getLastMessagePair(String conversationId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'messages',
      where: 'conversation_id = ?',
      whereArgs: [conversationId],
      orderBy: 'timestamp DESC',
      limit: 2,
    );

    if (maps.length < 2) return null;

    String? question;
    String? answer;

    for (var map in maps) {
      if ((map['is_user'] as int) == 1 && question == null) {
        question = map['content'] as String;
      } else if ((map['is_user'] as int) == 0 && answer == null) {
        answer = map['content'] as String;
      }
    }

    if (question != null && answer != null) {
      return {'question': question, 'answer': answer};
    }
    return null;
  }

  /// Close the database
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
