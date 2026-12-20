import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:sifonet/modules/admin/core/class/crud.dart';
import 'package:sifonet/linkapi.dart';

class AiDecisionData {
  final Crud crud;
  static const String _defaultOllamaBaseUrl = 'http://192.168.1.186:11434';

  static String _normalizeOllamaBaseUrl(String url) {
    var value = url.trim();
    if (value.isEmpty) return _defaultOllamaBaseUrl;

    value = value.replaceFirst(RegExp(r'^https?\s+'), 'http://');

    final ipPortMatch = RegExp(
      r'^(https?://)?((?:\d{1,3}\.){3}\d{1,3})\.(\d+)$',
    ).firstMatch(value);
    if (ipPortMatch != null) {
      final scheme = ipPortMatch.group(1) ?? 'http://';
      final host = ipPortMatch.group(2)!;
      final port = ipPortMatch.group(3)!;
      return '$scheme$host:$port';
    }

    if (!value.contains('://') &&
        (RegExp(r'^((?:\d{1,3}\.){3}\d{1,3})(:\d+)?$').hasMatch(value) ||
            RegExp(r'^[a-zA-Z0-9.-]+:\d+$').hasMatch(value))) {
      return 'http://$value';
    }

    return value;
  }

  static String _buildPrompt(String input, String languageCode) {
    final languageInstruction = switch (languageCode) {
      'ar' => 'أجب باللغة العربية فقط.',
      'en' => 'Respond in English only.',
      _ => 'Réponds uniquement en français.',
    };

    return [
      'You are a decision assistant.',
      languageInstruction,
      'Respond in one short sentence, without greetings or long explanations.',
      'If a decision is requested, provide the final decision directly.',
      'Context: $input',
    ].join('\n');
  }

  AiDecisionData(this.crud);

  Future<dynamic> callDecision(String input, {String? ollamaBaseUrl}) async {
    final selectedOllamaBaseUrl = _normalizeOllamaBaseUrl(
      ollamaBaseUrl ?? _defaultOllamaBaseUrl,
    );
    final languageCode = Get.locale?.languageCode ?? 'fr';

    if (kDebugMode) {
      try {
        final response = await http
            .post(
              Uri.parse('$selectedOllamaBaseUrl/api/generate'),
              headers: const {'Content-Type': 'application/json'},
              body: jsonEncode({
                'model': 'phi3:mini',
                'prompt': _buildPrompt(input, languageCode),
                'stream': false,
              }),
            )
            .timeout(const Duration(seconds: 30));

        if (response.statusCode == 200) {
          final body = jsonDecode(response.body);
          if (body is Map) {
            return {
              'status': 'success',
              'result': body['response']?.toString() ?? '',
              'model': body['model']?.toString() ?? 'phi3:mini',
              'ollama_base_url': selectedOllamaBaseUrl,
            };
          }
        }

        return {
          'status': 'error',
          'message': 'Ollama local a renvoyé une erreur',
          'http_code': response.statusCode,
          'body': response.body,
          'ollama_base_url': selectedOllamaBaseUrl,
        };
      } catch (e) {
        return {
          'status': 'error',
          'message': 'Impossible de joindre Ollama local',
          'error': e.toString(),
          'ollama_base_url': selectedOllamaBaseUrl,
        };
      }
    }

    final response = await crud.postData(AppLink.aiDecision, {
      'input': input,
      'ollama_base_url': selectedOllamaBaseUrl,
      'language': languageCode,
    });
    return response.fold((l) => l, (r) => r);
  }

  Future<Map<String, dynamic>> testOllamaConnection({
    String? ollamaBaseUrl,
  }) async {
    final selectedOllamaBaseUrl = _normalizeOllamaBaseUrl(
      ollamaBaseUrl ?? _defaultOllamaBaseUrl,
    );

    try {
      final response = await http
          .post(
            Uri.parse('$selectedOllamaBaseUrl/api/generate'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'model': 'phi3:mini',
              'prompt': 'Réponds uniquement par OK.',
              'stream': false,
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        return {
          'status': 'success',
          'message': 'Ollama répond correctement',
          'response': body is Map
              ? body['response']?.toString() ?? ''
              : response.body,
          'http_code': response.statusCode,
          'ollama_base_url': selectedOllamaBaseUrl,
        };
      }

      return {
        'status': 'error',
        'message': 'Ollama a répondu avec une erreur',
        'http_code': response.statusCode,
        'body': response.body,
        'ollama_base_url': selectedOllamaBaseUrl,
      };
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Impossible de joindre Ollama',
        'error': e.toString(),
        'ollama_base_url': selectedOllamaBaseUrl,
      };
    }
  }

  Future<dynamic> getInsights({
    required String period,
    bool useOllama = false,
    String? ollamaBaseUrl,
    bool forceSample = false,
  }) async {
    final Map<String, String> payload = {'period': period};
    payload['language'] = Get.locale?.languageCode ?? 'fr';
    // Always include explicit use_ollama flag to avoid it being omitted by intermediaries
    payload['use_ollama'] = useOllama ? '1' : '0';
    if (forceSample) payload['force_sample'] = '1';
    // Send Ollama URL only for IA calls to avoid ambiguity in server fallback requests.
    if (useOllama && ollamaBaseUrl != null && ollamaBaseUrl.trim().isNotEmpty) {
      payload['ollama_base_url'] = _normalizeOllamaBaseUrl(ollamaBaseUrl);
    }

    var response = await crud.postData(AppLink.analyticsInsights, payload);
    return response.fold((l) => l, (r) => r);
  }
}
