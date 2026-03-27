import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class OpenRouterService {
  final String _apiKey = ApiConfig.openRouterApiKey;
  final String _baseUrl = ApiConfig.openRouterBaseUrl;

  Future<String> getChatCompletion(List<Map<String, String>> messages, {String? model}) async {
    final url = Uri.parse('$_baseUrl/chat/completions');
    
    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://github.com/antigravity-ai', // Optional for OpenRouter
          'X-Title': 'PathwayIQ Advisor', // Optional for OpenRouter
        },
        body: jsonEncode({
          'model': model ?? ApiConfig.defaultModel,
          'messages': messages,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] as String;
      } else {
        throw Exception('Failed to get completion: ${response.body}');
      }
    } catch (e) {
      throw Exception('OpenRouter Error: $e');
    }
  }
}
