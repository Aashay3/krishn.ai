import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/chat_message.dart';

/// Service for interacting with OpenRouter API
class OpenRouterService {
  final http.Client _client = http.Client();

  /// Get a complete response (non-streaming)
  Future<String> getResponse(
    String prompt, {
    List<ChatMessage>? conversationHistory,
    String? userName,
  }) async {
    try {
      final messages = _buildMessages(prompt, conversationHistory, userName: userName);

      final response = await _client
          .post(
            Uri.parse(
              '${ApiConfig.openRouterBaseUrl}${ApiConfig.chatCompletionEndpoint}',
            ),
            headers: _buildHeaders(),
            body: jsonEncode({
              'model': ApiConfig.model,
              'messages': messages,
              'max_tokens': ApiConfig.maxTokens,
              'temperature': ApiConfig.temperature,
              'stream': false,
            }),
          )
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] ?? '';
      } else {
        debugPrint('OpenRouter Error: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to get response: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('OpenRouter Exception: $e');
      rethrow;
    }
  }

  /// Get a streaming response for real-time text display
  Stream<String> getStreamingResponse(
    String prompt, {
    List<ChatMessage>? conversationHistory,
    String? userName,
  }) async* {
    try {
      final messages = _buildMessages(prompt, conversationHistory, userName: userName);

      final request = http.Request(
        'POST',
        Uri.parse(
          '${ApiConfig.openRouterBaseUrl}${ApiConfig.chatCompletionEndpoint}',
        ),
      );

      request.headers.addAll(_buildHeaders());
      request.body = jsonEncode({
        'model': ApiConfig.model,
        'messages': messages,
        'max_tokens': ApiConfig.maxTokens,
        'temperature': ApiConfig.temperature,
        'stream': true,
      });

      final streamedResponse = await _client.send(request).timeout(ApiConfig.timeout);

      if (streamedResponse.statusCode == 200) {
        String buffer = '';

        await for (final chunk in streamedResponse.stream.transform(utf8.decoder)) {
          buffer += chunk;

          // Process complete SSE messages
          while (buffer.contains('\n')) {
            final lineEnd = buffer.indexOf('\n');
            final line = buffer.substring(0, lineEnd).trim();
            buffer = buffer.substring(lineEnd + 1);

            if (line.startsWith('data: ')) {
              final data = line.substring(6);

              if (data == '[DONE]') {
                return;
              }

              try {
                final json = jsonDecode(data);
                final content = json['choices']?[0]?['delta']?['content'];
                if (content != null && content.isNotEmpty) {
                  yield content;
                }
              } catch (e) {
                // Skip malformed JSON chunks
                continue;
              }
            }
          }
        }
      } else {
        final body = await streamedResponse.stream.bytesToString();
        debugPrint('OpenRouter Stream Error: ${streamedResponse.statusCode} - $body');
        throw Exception('Stream failed: ${streamedResponse.statusCode}');
      }
    } catch (e) {
      debugPrint('OpenRouter Stream Exception: $e');
      rethrow;
    }
  }

  /// Build message list for API request
  List<Map<String, String>> _buildMessages(
    String prompt,
    List<ChatMessage>? conversationHistory, {
    String? userName,
  }) {
    final messages = <Map<String, String>>[];

    // Add system prompt with user's name for personalization
    messages.add({
      'role': 'system',
      'content': ApiConfig.getKrishnaSystemPrompt(userName: userName),
    });

    // Add conversation history (last 10 messages for context)
    if (conversationHistory != null && conversationHistory.isNotEmpty) {
      final recentMessages = conversationHistory.length > 10
          ? conversationHistory.sublist(conversationHistory.length - 10)
          : conversationHistory;

      for (final message in recentMessages) {
        messages.add({
          'role': message.isUser ? 'user' : 'assistant',
          'content': message.content,
        });
      }
    }

    // Add current prompt
    messages.add({
      'role': 'user',
      'content': prompt,
    });

    return messages;
  }

  /// Build HTTP headers
  Map<String, String> _buildHeaders() {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${ApiConfig.openRouterApiKey}',
      'HTTP-Referer': ApiConfig.appUrl,
      'X-Title': ApiConfig.appName,
    };
  }

  /// Check if the service is available
  Future<bool> checkAvailability() async {
    try {
      final response = await _client
          .get(
            Uri.parse('${ApiConfig.openRouterBaseUrl}/models'),
            headers: _buildHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('OpenRouter availability check failed: $e');
      return false;
    }
  }

  /// Dispose resources
  void dispose() {
    _client.close();
  }
}
