import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class OpenRouterService {
  final String _apiKey = ApiConfig.openRouterApiKey;
  final String _baseUrl = ApiConfig.openRouterBaseUrl;

  Future<String> getChatCompletion(List<Map<String, String>> messages, {String? model}) async {
    final url = Uri.parse('$_baseUrl/chat/completions');
    
    // Probabilistic A/B testing logic
    final selectedModel = model ?? 
        ((DateTime.now().millisecond / 1000.0) < ApiConfig.experimentalTrafficRatio 
          ? ApiConfig.modelExperimental 
          : ApiConfig.modelStable);
    
    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://github.com/antigravity-ai',
          'X-Title': 'PathwayIQ Advisor',
        },
        body: jsonEncode({
          'model': selectedModel,
          'messages': messages,
          'stream': false,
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

  Future<Map<String, dynamic>> getJsonCompletion(List<Map<String, String>> messages, {String? model}) async {
    final url = Uri.parse('$_baseUrl/chat/completions');
    
    final selectedModel = model ?? 
        ((DateTime.now().millisecond / 1000.0) < ApiConfig.experimentalTrafficRatio 
          ? ApiConfig.modelExperimental 
          : ApiConfig.modelStable);
    
    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://github.com/antigravity-ai',
          'X-Title': 'PathwayIQ Advisor',
        },
        body: jsonEncode({
          'model': selectedModel,
          'messages': messages,
          'stream': false,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'] as String;
        return _cleanAndDecodeJson(content);
      } else {
        throw Exception('Failed to get JSON completion: ${response.body}');
      }
    } catch (e) {
      throw Exception('OpenRouter JSON Error: $e');
    }
  }

  Map<String, dynamic> _cleanAndDecodeJson(String content) {
    try {
      // 1. Remove markdown code blocks if present
      String cleaned = content.replaceAll(RegExp(r'```json\n?'), '').replaceAll('```', '').trim();
      
      // 2. Find the first '{' and last '}' to strip any leading/trailing AI chatter
      final firstBrace = cleaned.indexOf('{');
      final lastBrace = cleaned.lastIndexOf('}');
      
      if (firstBrace != -1 && lastBrace != -1) {
        cleaned = cleaned.substring(firstBrace, lastBrace + 1);
      }

      return jsonDecode(cleaned) as Map<String, dynamic>;
    } catch (e) {
      // 3. Last resort fallback or throw structured error
      throw FormatException('Malformed AI JSON response: $e');
    }
  }

  Stream<String> streamChatCompletion(List<Map<String, String>> messages, {String? model}) async* {
    final url = Uri.parse('$_baseUrl/chat/completions');
    final client = http.Client();

     final selectedModel = model ?? 
        ((DateTime.now().millisecond / 1000.0) < ApiConfig.experimentalTrafficRatio 
          ? ApiConfig.modelExperimental 
          : ApiConfig.modelStable);

    // Sanitize messages to avoid unexpected 400 errors
    final sanitizedMessages = messages.map((m) => {
      'role': m['role']!,
      'content': m['content']!,
    }).toList();

    try {
      final request = http.Request('POST', url);
      request.headers.addAll({
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
        'HTTP-Referer': 'https://pathway-iq.stackblitz.io/', // Required for free models
        'X-Title': 'AI Career Guide Mobile',
        'Accept': 'text/event-stream',
      });
      
      request.body = jsonEncode({
        'model': selectedModel,
        'messages': sanitizedMessages,
        'stream': true,
        'temperature': 0.7,
      });

      final response = await client.send(request);
      
      if (response.statusCode != 200) {
        final errorBody = await response.stream.bytesToString();
        throw Exception('Failed to start stream: ${response.statusCode} - $errorBody');
      }

      await for (final line in response.stream.transform(utf8.decoder).transform(const LineSplitter())) {
        if (line.trim().isEmpty) continue;
        if (line.trim() == 'data: [DONE]') break;
        
        if (line.startsWith('data: ')) {
          try {
            final data = jsonDecode(line.substring(6));
            if (data['choices'] != null && data['choices'].isNotEmpty) {
              final content = data['choices'][0]['delta']['content'] as String?;
              if (content != null) yield content;
            }
          } catch (e) {
            // Ignore malformed SSE lines
          }
        }
      }
    } catch (e) {
      throw Exception('Streaming Error: $e');
    } finally {
      client.close();
    }
  }
}
