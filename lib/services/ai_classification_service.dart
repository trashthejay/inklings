import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/database/app_database.dart';

typedef ClassificationResult = ({
  Project project,
  double confidence,
  String reason,
});

class AiClassificationService {
  static const _endpoint = 'https://api.anthropic.com/v1/messages';
  static const _model = 'claude-haiku-4-5-20251001';

  static Future<List<ClassificationResult>> classify({
    required String noteContent,
    required List<Project> projects,
    required String apiKey,
  }) async {
    if (projects.isEmpty) return [];

    final projectList = projects.map((p) {
      final desc = (p.description?.isNotEmpty ?? false) ? ' - ${p.description}' : '';
      return '${p.id}. ${p.emoji} ${p.name} - ${p.category.name}$desc';
    }).join('\n');

    final body = jsonEncode({
      'model': _model,
      'max_tokens': 256,
      'system':
          'You are a note classification assistant. Given a note and a list of projects, return a JSON array of project matches sorted by confidence descending. Each element: {"projectId": int, "confidence": float 0.0-1.0, "reason": string}. Only include projects with confidence >= 0.3. Return ONLY the JSON array, no other text.',
      'messages': [
        {
          'role': 'user',
          'content': 'Note: $noteContent\n\nProjects:\n$projectList',
        }
      ],
    });

    try {
      final response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'x-api-key': apiKey,
              'anthropic-version': '2023-06-01',
              'content-type': 'application/json',
            },
            body: body,
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('API error: ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final content = decoded['content'] as List<dynamic>;
      final text = (content.first as Map<String, dynamic>)['text'] as String;

      final parsed = jsonDecode(text) as List<dynamic>;
      final projectMap = {for (final p in projects) p.id: p};

      return parsed
          .cast<Map<String, dynamic>>()
          .where((m) => projectMap.containsKey(m['projectId'] as int))
          .map((m) => (
                project: projectMap[m['projectId'] as int]!,
                confidence: (m['confidence'] as num).toDouble(),
                reason: m['reason'] as String? ?? '',
              ))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
