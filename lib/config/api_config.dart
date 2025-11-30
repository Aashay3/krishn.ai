import 'krishna_prompt.dart';

/// API Configuration for Krishna AI
class ApiConfig {
  ApiConfig._();

  // ========== OPENROUTER CONFIG ==========
  static const String openRouterApiKey =
      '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';
  static const String openRouterBaseUrl = 'https://openrouter.ai/api/v1';
  static const String chatCompletionEndpoint = '/chat/completions';

  // ========== MODEL SELECTION ==========
  // Recommended models (uncomment one to use):
  // static const String model = 'anthropic/claude-3.5-sonnet'; // Best quality
  static const String model = 'anthropic/claude-3-haiku';  // Fast & cheap (ACTIVE)
  // static const String model = 'openai/gpt-4o-mini';        // Alternative cheap
  // static const String model = 'meta-llama/llama-3.1-8b-instruct'; // Cheapest

  // ========== REQUEST CONFIG ==========
  static const int maxTokens = 1024;
  static const double temperature = 0.8;
  static const Duration timeout = Duration(seconds: 60);

  // ========== APP IDENTIFICATION ==========
  static const String appName = 'Krishna AI';
  static const String appUrl = 'https://krishna.ai';

  // ========== KRISHNA SYSTEM PROMPT ==========
  // Edit the prompt in: lib/config/krishna_prompt.dart
  static String getKrishnaSystemPrompt({String? userName}) =>
      KrishnaPrompt.getPrompt(userName: userName);
}
