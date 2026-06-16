import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';

class GeminiService {
  GeminiService._();
  static final GeminiService instance = GeminiService._();

  String? _apiKey;
  String? get apiKey => _apiKey;
  bool get hasApiKey => _apiKey != null && _apiKey!.isNotEmpty;

  void setApiKey(String? key) {
    _apiKey = (key == null || key.trim().isEmpty) ? null : key.trim();
  }

  Future<String?> generateImage(String prompt) async {
    if (!hasApiKey) return null;
    final url = Uri.parse('${AppConfig.geminiImageEndpoint}?key=$_apiKey');
    final body = {
      'instances': [
        {'prompt': prompt},
      ],
      'parameters': {
        'sampleCount': 1,
        'aspectRatio': '1:1',
      },
    };
    try {
      final resp = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );
      if (resp.statusCode != 200) return null;
      final data = json.decode(resp.body) as Map<String, dynamic>;
      final preds = data['predictions'] as List<dynamic>?;
      if (preds == null || preds.isEmpty) return null;
      final b64 = preds.first['bytesBase64Encoded'] as String?;
      if (b64 == null) return null;
      return 'data:image/png;base64,$b64';
    } catch (_) {
      return null;
    }
  }

  Future<String?> refinePrompt(String userPrompt) async {
    if (!hasApiKey) return null;
    final url = Uri.parse('${AppConfig.geminiTextEndpoint}?key=$_apiKey');
    final body = {
      'contents': [
        {
          'parts': [
            {
              'text':
                  'Improve this prompt for an image generation model. '
                  'Return ONLY the improved prompt, no quotes, no commentary. '
                  'Prompt: $userPrompt',
            },
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.7,
        'maxOutputTokens': 200,
      },
    };
    try {
      final resp = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );
      if (resp.statusCode != 200) return null;
      final data = json.decode(resp.body) as Map<String, dynamic>;
      final candidates = data['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) return null;
      final content = candidates.first['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List<dynamic>?;
      if (parts == null || parts.isEmpty) return null;
      return parts.first['text'] as String?;
    } catch (_) {
      return null;
    }
  }
}
