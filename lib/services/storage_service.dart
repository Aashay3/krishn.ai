import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chat_message.dart';
import '../models/conversation.dart';

/// Service for persisting data locally using SharedPreferences
class StorageService {
  static const String _chatHistoryKey = 'chat_history';
  static const String _conversationsKey = 'conversations';
  static const String _currentConversationIdKey = 'current_conversation_id';
  static const String _themeKey = 'theme_mode';
  static const String _volumeKey = 'volume_enabled';

  SharedPreferences? _prefs;

  /// Initialize the storage service
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Ensure prefs is initialized
  Future<SharedPreferences> get prefs async {
    if (_prefs == null) {
      await init();
    }
    return _prefs!;
  }

  // ========== CHAT HISTORY ==========

  /// Save chat messages to local storage
  Future<bool> saveChatHistory(List<ChatMessage> messages) async {
    try {
      final prefsInstance = await prefs;
      final jsonList = messages.map((msg) => msg.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      return await prefsInstance.setString(_chatHistoryKey, jsonString);
    } catch (e) {
      print('Error saving chat history: $e');
      return false;
    }
  }

  /// Load chat messages from local storage
  Future<List<ChatMessage>> loadChatHistory() async {
    try {
      final prefsInstance = await prefs;
      final jsonString = prefsInstance.getString(_chatHistoryKey);

      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }

      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList
          .map((json) => ChatMessage.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error loading chat history: $e');
      return [];
    }
  }

  /// Clear chat history from storage
  Future<bool> clearChatHistory() async {
    try {
      final prefsInstance = await prefs;
      return await prefsInstance.remove(_chatHistoryKey);
    } catch (e) {
      print('Error clearing chat history: $e');
      return false;
    }
  }

  // ========== CONVERSATIONS ==========

  /// Save all conversations to local storage
  Future<bool> saveConversations(List<Conversation> conversations) async {
    try {
      final prefsInstance = await prefs;
      final jsonList = conversations.map((conv) => conv.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      return await prefsInstance.setString(_conversationsKey, jsonString);
    } catch (e) {
      print('Error saving conversations: $e');
      return false;
    }
  }

  /// Load all conversations from local storage
  Future<List<Conversation>> loadConversations() async {
    try {
      final prefsInstance = await prefs;
      final jsonString = prefsInstance.getString(_conversationsKey);

      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }

      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList
          .map((json) => Conversation.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error loading conversations: $e');
      return [];
    }
  }

  /// Save current conversation ID
  Future<bool> saveCurrentConversationId(String? id) async {
    try {
      final prefsInstance = await prefs;
      if (id == null) {
        return await prefsInstance.remove(_currentConversationIdKey);
      }
      return await prefsInstance.setString(_currentConversationIdKey, id);
    } catch (e) {
      print('Error saving current conversation ID: $e');
      return false;
    }
  }

  /// Load current conversation ID
  Future<String?> loadCurrentConversationId() async {
    try {
      final prefsInstance = await prefs;
      return prefsInstance.getString(_currentConversationIdKey);
    } catch (e) {
      print('Error loading current conversation ID: $e');
      return null;
    }
  }

  /// Clear all conversations
  Future<bool> clearConversations() async {
    try {
      final prefsInstance = await prefs;
      await prefsInstance.remove(_conversationsKey);
      await prefsInstance.remove(_currentConversationIdKey);
      return true;
    } catch (e) {
      print('Error clearing conversations: $e');
      return false;
    }
  }

  // ========== THEME ==========

  /// Save theme mode (true for dark, false for light)
  Future<bool> saveThemeMode(bool isDarkMode) async {
    try {
      final prefsInstance = await prefs;
      return await prefsInstance.setBool(_themeKey, isDarkMode);
    } catch (e) {
      print('Error saving theme mode: $e');
      return false;
    }
  }

  /// Load theme mode
  Future<bool> loadThemeMode() async {
    try {
      final prefsInstance = await prefs;
      return prefsInstance.getBool(_themeKey) ?? false;
    } catch (e) {
      print('Error loading theme mode: $e');
      return false;
    }
  }

  // ========== VOLUME ==========

  /// Save volume enabled state
  Future<bool> saveVolumeEnabled(bool enabled) async {
    try {
      final prefsInstance = await prefs;
      return await prefsInstance.setBool(_volumeKey, enabled);
    } catch (e) {
      print('Error saving volume state: $e');
      return false;
    }
  }

  /// Load volume enabled state
  Future<bool> loadVolumeEnabled() async {
    try {
      final prefsInstance = await prefs;
      return prefsInstance.getBool(_volumeKey) ?? true;
    } catch (e) {
      print('Error loading volume state: $e');
      return true;
    }
  }

  // ========== GENERIC KEY-VALUE ==========

  /// Save a string value
  Future<bool> saveString(String key, String value) async {
    try {
      final prefsInstance = await prefs;
      return await prefsInstance.setString(key, value);
    } catch (e) {
      print('Error saving string: $e');
      return false;
    }
  }

  /// Load a string value
  Future<String?> loadString(String key) async {
    try {
      final prefsInstance = await prefs;
      return prefsInstance.getString(key);
    } catch (e) {
      print('Error loading string: $e');
      return null;
    }
  }

  /// Clear all stored data
  Future<bool> clearAll() async {
    try {
      final prefsInstance = await prefs;
      return await prefsInstance.clear();
    } catch (e) {
      print('Error clearing all data: $e');
      return false;
    }
  }
}
