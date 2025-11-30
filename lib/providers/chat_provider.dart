import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/chat_message.dart';
import '../models/conversation.dart';
import '../services/openrouter_service.dart';
import '../services/storage_service.dart';
import '../services/database_service.dart';

/// Provider for managing chat state and interactions with Krishna AI
class ChatProvider with ChangeNotifier {
  final OpenRouterService _aiService = OpenRouterService();
  final StorageService _storageService = StorageService();
  final DatabaseService _databaseService = DatabaseService();

  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _isStreaming = false;
  String _error = '';
  String _streamingContent = '';
  String? _streamingMessageId;

  // Conversation management
  List<Conversation> _conversations = [];
  Conversation? _currentConversation;

  // User context for personalized AI responses
  String? _userName;

  // Getters
  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get isStreaming => _isStreaming;
  String get error => _error;
  bool get hasMessages => _messages.isNotEmpty;
  String get streamingContent => _streamingContent;
  String? get streamingMessageId => _streamingMessageId;
  List<Conversation> get conversations => _conversations;
  Conversation? get currentConversation => _currentConversation;
  bool get hasConversations => _conversations.isNotEmpty;

  /// Set the user's name for personalized AI responses
  void setUserName(String? name) {
    _userName = name;
  }

  /// Initialize the chat provider
  Future<void> init() async {
    await _storageService.init();
    await _loadConversations();
  }

  /// Send a message and get streaming AI response
  Future<void> sendMessage(String content, {bool isVoice = false}) async {
    if (content.trim().isEmpty) {
      _error = 'Message cannot be empty';
      notifyListeners();
      return;
    }

    // Add user message
    final userMessage = ChatMessage(
      content: content.trim(),
      isUser: true,
    );

    _messages.insert(0, userMessage);
    _error = '';
    _isLoading = true;
    _isStreaming = false;
    _streamingContent = '';
    notifyListeners();

    // Save user message to SQLite immediately
    await _saveMessageToDatabase(userMessage, isVoice: isVoice);

    try {
      // Get conversation history for context (excluding the just-added user message)
      final historyForContext = _messages.length > 1
          ? _messages.sublist(1).reversed.toList()
          : <ChatMessage>[];

      // Create placeholder for streaming response
      final streamingMessage = ChatMessage(
        content: '',
        isUser: false,
      );
      _streamingMessageId = streamingMessage.id;
      _messages.insert(0, streamingMessage);
      _isLoading = false;
      _isStreaming = true;
      notifyListeners();

      // Stream the response
      final StringBuffer responseBuffer = StringBuffer();

      await for (final chunk in _aiService.getStreamingResponse(
        content,
        conversationHistory: historyForContext,
        userName: _userName,
      )) {
        responseBuffer.write(chunk);
        _streamingContent = responseBuffer.toString();

        // Update the streaming message in the list
        final index = _messages.indexWhere((m) => m.id == _streamingMessageId);
        if (index != -1) {
          _messages[index] = ChatMessage(
            id: _streamingMessageId!,
            content: _streamingContent,
            isUser: false,
            timestamp: _messages[index].timestamp,
          );
        }
        notifyListeners();
      }

      // Finalize the message and save AI response to SQLite
      final aiMessage = _messages.firstWhere(
        (m) => m.id == _streamingMessageId,
        orElse: () => ChatMessage(content: '', isUser: false),
      );
      if (aiMessage.content.isNotEmpty) {
        await _saveMessageToDatabase(aiMessage);
      }

      _isStreaming = false;
      _streamingMessageId = null;
      _streamingContent = '';
      notifyListeners();

      // Update conversation metadata
      await _saveCurrentConversation();
    } catch (e) {
      debugPrint('Chat error: $e');
      _error = 'Failed to get response. Please check your connection and try again.';
      _isLoading = false;
      _isStreaming = false;
      _streamingMessageId = null;
      _streamingContent = '';

      // Remove the empty streaming message if it exists
      _messages.removeWhere((m) => m.id == _streamingMessageId && m.content.isEmpty);

      notifyListeners();
    }
  }

  /// Send a message with non-streaming response (fallback)
  Future<void> sendMessageNonStreaming(String content) async {
    if (content.trim().isEmpty) {
      _error = 'Message cannot be empty';
      notifyListeners();
      return;
    }

    final userMessage = ChatMessage(
      content: content.trim(),
      isUser: true,
    );

    _messages.insert(0, userMessage);
    _error = '';
    _isLoading = true;
    notifyListeners();

    try {
      final historyForContext = _messages.length > 1
          ? _messages.sublist(1).reversed.toList()
          : <ChatMessage>[];

      final response = await _aiService.getResponse(
        content,
        conversationHistory: historyForContext,
        userName: _userName,
      );

      final aiMessage = ChatMessage(
        content: response,
        isUser: false,
      );

      _messages.insert(0, aiMessage);
      _isLoading = false;
      notifyListeners();

      await _saveChatHistory();
    } catch (e) {
      _error = 'Failed to get response. Please try again.';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear all messages
  Future<void> clearMessages() async {
    _messages.clear();
    _error = '';
    _isStreaming = false;
    _streamingContent = '';
    _streamingMessageId = null;
    notifyListeners();

    await _storageService.clearChatHistory();
  }

  /// Load chat history from storage (legacy support)
  Future<void> loadChatHistory() async {
    try {
      final savedMessages = await _storageService.loadChatHistory();
      _messages = savedMessages.reversed.toList();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load chat history';
      notifyListeners();
    }
  }

  /// Save chat history to SQLite database
  Future<void> _saveChatHistory() async {
    try {
      // Save current conversation to SQLite
      await _saveCurrentConversation();

      // Save individual messages to SQLite
      if (_currentConversation != null) {
        for (var message in _messages.reversed) {
          await _databaseService.insertMessage(_currentConversation!.id, message);
        }
      }
    } catch (e) {
      debugPrint('Failed to save chat history: $e');
    }
  }

  /// Save a single message to SQLite (for real-time saving)
  Future<void> _saveMessageToDatabase(ChatMessage message, {bool isVoice = false}) async {
    if (_currentConversation == null) {
      _currentConversation = _createNewConversation();
      await _databaseService.insertConversation(_currentConversation!);
      _conversations.insert(0, _currentConversation!);
    }
    await _databaseService.insertMessage(_currentConversation!.id, message, isVoice: isVoice);
  }

  /// Delete a specific message
  void deleteMessage(String messageId) {
    _messages.removeWhere((msg) => msg.id == messageId);
    notifyListeners();
    _saveChatHistory();
  }

  /// Clear error message
  void clearError() {
    _error = '';
    notifyListeners();
  }

  /// Stop streaming (cancel current request)
  void stopStreaming() {
    _isStreaming = false;
    _streamingMessageId = null;
    notifyListeners();
  }

  // ========== CONVERSATION MANAGEMENT ==========

  /// Load all conversations from SQLite database
  Future<void> _loadConversations() async {
    try {
      // Load from SQLite database
      _conversations = await _databaseService.getAllConversations();

      // Load current conversation ID from preferences
      final currentId = await _storageService.loadCurrentConversationId();

      if (currentId != null) {
        _currentConversation = _conversations.firstWhere(
          (c) => c.id == currentId,
          orElse: () => _conversations.isNotEmpty ? _conversations.first : _createNewConversation(),
        );
      } else if (_conversations.isNotEmpty) {
        _currentConversation = _conversations.first;
      }

      // Load messages from current conversation
      if (_currentConversation != null) {
        _messages = _currentConversation!.messages.reversed.toList();
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Failed to load conversations: $e');
      _error = 'Failed to load conversations';
      notifyListeners();
    }
  }

  /// Create a new conversation
  Conversation _createNewConversation() {
    return Conversation(
      title: 'New conversation',
    );
  }

  /// Start a new conversation
  Future<void> startNewConversation() async {
    // Save current conversation first
    await _saveCurrentConversation();

    // Create new conversation
    _currentConversation = _createNewConversation();
    _messages = [];
    _error = '';
    _isStreaming = false;
    _streamingContent = '';
    _streamingMessageId = null;

    notifyListeners();
  }

  /// Switch to an existing conversation
  Future<void> switchToConversation(String conversationId) async {
    // Save current conversation first
    await _saveCurrentConversation();

    // Find and load the target conversation
    final targetConversation = _conversations.firstWhere(
      (c) => c.id == conversationId,
      orElse: () => _createNewConversation(),
    );

    _currentConversation = targetConversation;
    _messages = targetConversation.messages.reversed.toList();
    _error = '';
    _isStreaming = false;
    _streamingContent = '';
    _streamingMessageId = null;

    // Save current conversation ID
    await _storageService.saveCurrentConversationId(conversationId);

    notifyListeners();
  }

  /// Save current conversation (public method for external calls)
  Future<void> saveCurrentConversation() async {
    await _saveCurrentConversation();
  }

  /// Save current conversation to SQLite database
  Future<void> _saveCurrentConversation() async {
    if (_currentConversation == null && _messages.isEmpty) return;

    // Create or update conversation
    if (_currentConversation == null) {
      _currentConversation = _createNewConversation();
    }

    // Update conversation with current messages
    final title = _messages.isNotEmpty
        ? Conversation.generateTitle(_messages.last.content)
        : 'New conversation';

    _currentConversation = _currentConversation!.copyWith(
      title: title,
      updatedAt: DateTime.now(),
      messages: _messages.reversed.toList(),
    );

    // Check if conversation exists in database
    final existingIndex = _conversations.indexWhere(
      (c) => c.id == _currentConversation!.id,
    );

    if (existingIndex != -1) {
      // Update existing conversation in database
      await _databaseService.updateConversation(_currentConversation!);
      _conversations[existingIndex] = _currentConversation!;
    } else if (_messages.isNotEmpty) {
      // Insert new conversation in database
      await _databaseService.insertConversation(_currentConversation!);
      _conversations.insert(0, _currentConversation!);
    }

    // Sort by updatedAt descending
    _conversations.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    // Save current conversation ID to preferences
    await _storageService.saveCurrentConversationId(_currentConversation!.id);
  }

  /// Delete a conversation from SQLite database
  Future<void> deleteConversation(String conversationId) async {
    // Delete from SQLite database
    await _databaseService.deleteConversation(conversationId);
    _conversations.removeWhere((c) => c.id == conversationId);

    // If deleting current conversation, switch to another or create new
    if (_currentConversation?.id == conversationId) {
      if (_conversations.isNotEmpty) {
        await switchToConversation(_conversations.first.id);
      } else {
        await startNewConversation();
      }
    }

    notifyListeners();
  }

  /// Clear all conversations from SQLite database
  Future<void> clearAllConversations() async {
    // Delete all from SQLite database
    await _databaseService.deleteAllConversations();

    _conversations.clear();
    _currentConversation = null;
    _messages.clear();
    _error = '';

    await _storageService.clearChatHistory();

    notifyListeners();
  }

  @override
  void dispose() {
    _aiService.dispose();
    _messages.clear();
    super.dispose();
  }
}
