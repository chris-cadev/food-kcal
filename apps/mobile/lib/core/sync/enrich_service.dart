import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Enrichment modes: mock (default) -> http api -> LM Studio multimodal.
enum EnrichMode { mock, http, lmStudio }

class EnrichedMacros {
  final int kcal, carbs, fat, protein;
  const EnrichedMacros(this.kcal, this.carbs, this.fat, this.protein);
}

class EnrichService {
  final Duration timeout;
  const EnrichService({this.timeout = const Duration(seconds: 15)});

  static EnrichMode modeFromEnv({String? lmUrl, String? apiUrl}) {
    final lm = (lmUrl ?? dotenv.env['LM_STUDIO_URL'] ?? '').trim();
    final api = (apiUrl ?? '').trim();
    if (lm.isNotEmpty) return EnrichMode.lmStudio;
    if (api.isNotEmpty) return EnrichMode.http;
    return EnrichMode.mock;
  }

  /// Mock fallback: deterministic, offline-first.
  EnrichedMacros mockEnrich(String text) {
    final words = text.trim().split(RegExp(r'\s+')).length.clamp(1, 10);
    return EnrichedMacros(words * 50, words * 5, words * 2, words * 3);
  }

  /// LM Studio multimodal call. Returns null on any failure (caller falls back).
  Future<EnrichedMacros?> enrichViaLm(String text,
      {String? photoPath}) async {
    final base =
        (dotenv.env['LM_STUDIO_URL'] ?? '').replaceAll(RegExp(r'/$'), '');
    if (base.isEmpty) return null;
    final model =
        (dotenv.env['LM_STUDIO_MODEL'] ?? 'local-model').trim();
    try {
      final client = HttpClient()..connectionTimeout = timeout;
      try {
        final req = await client.postUrl(
            Uri.parse('$base/chat/completions'));
        req.headers.contentType = ContentType.json;
        final key = (dotenv.env['LM_STUDIO_KEY'] ?? '').trim();
        if (key.isNotEmpty) {
          req.headers.set('Authorization', 'Bearer $key');
        }
        req.write(jsonEncode({
          'model': model,
          'messages': [
            {
              'role': 'user',
              'content':
                  'Estima kcal y macros (carbs/fat/protein g) de: $text. Responde JSON {"kcal":n,"carbs":n,"fat":n,"protein":n}.'
            }
          ],
          'max_tokens': 120,
        }));
        final resp = await req.close().timeout(timeout);
        final body = await resp.transform(utf8.decoder).join();
        final data = jsonDecode(body) as Map<String, dynamic>;
        final content = (((data['choices'] as List).first
                as Map)['message'] as Map)['content'] as String;
        final m = RegExp(r'\{[^}]+\}').firstMatch(content);
        if (m == null) return null;
        final j = jsonDecode(m.group(0)!) as Map<String, dynamic>;
        return EnrichedMacros(
          (j['kcal'] as num).toInt(),
          (j['carbs'] as num).toInt(),
          (j['fat'] as num).toInt(),
          (j['protein'] as num).toInt(),
        );
      } finally {
        client.close(force: true);
      }
    } catch (_) {
      return null;
    }
  }
}
