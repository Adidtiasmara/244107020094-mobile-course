import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../../../core/failures.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/ai_chat_repository.dart';

/// Gemini REST implementation with server-sent-event streaming.
///
/// The API key is read only from secure storage and is never committed to the
/// repository or written to logs.
class GeminiChatRepository implements AiChatRepository {
  GeminiChatRepository({
    required http.Client client,
    required FlutterSecureStorage storage,
    this.model = 'gemini-3.5-flash-lite',
  }) : _client = client,
       _storage = storage;

  static const _apiKeyName = 'ai_api_key';
  static const _baseUrl = 'https://generativelanguage.googleapis.com/v1beta';

  final http.Client _client;
  final FlutterSecureStorage _storage;
  final String model;

  @override
  Future<void> saveApiKey(String key) async {
    final value = key.trim();
    if (value.isEmpty) {
      throw const ValidationFailure('API key tidak boleh kosong.');
    }
    await _storage.write(key: _apiKeyName, value: value);
  }

  @override
  Stream<String> streamAnswer({required List<ChatMessage> history}) async* {
    final apiKey = await _storage.read(key: _apiKeyName);
    if (apiKey == null || apiKey.isEmpty) {
      throw const ValidationFailure(
        'API key belum diatur. Tekan ikon kunci untuk menambahkannya.',
      );
    }

    final request = http.Request(
      'POST',
      Uri.parse(
        '$_baseUrl/models/$model:streamGenerateContent?alt=sse&key=$apiKey',
      ),
    );
    request.headers['Content-Type'] = 'application/json';
    request.body = jsonEncode({
      'systemInstruction': {
        'parts': [
          {
            'text':
                'Kamu adalah Asisten Catatan yang ramah. Jawab dalam Bahasa Indonesia, '
                'maksimal tiga kalimat, jangan mengarang data pribadi, dan katakan '
                'jika informasi tidak tersedia.',
          },
        ],
      },
      'contents': [
        for (final message in history)
          {
            'role': message.role == ChatRole.user ? 'user' : 'model',
            'parts': [
              {'text': message.text},
            ],
          },
      ],
      'generationConfig': {'temperature': 0.2, 'maxOutputTokens': 256},
    });

    final response = await _client.send(request);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = await response.stream.bytesToString();
      throw NetworkFailure(
        'Layanan AI gagal (${response.statusCode}): ${_readApiError(body)}',
      );
    }

    await for (final line
        in response.stream
            .transform(utf8.decoder)
            .transform(const LineSplitter())) {
      if (!line.startsWith('data:')) continue;
      final payload = line.substring(5).trim();
      if (payload.isEmpty || payload == '[DONE]') continue;

      final decoded = jsonDecode(payload);
      if (decoded is! Map<String, dynamic>) continue;
      final text = _extractText(decoded);
      if (text != null && text.isNotEmpty) yield text;
    }
  }

  String _readApiError(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final error = decoded['error'];
        if (error is Map<String, dynamic> && error['message'] is String) {
          return error['message'] as String;
        }
      }
    } catch (_) {
      // Keep a short raw response when the API does not return JSON.
    }
    return body.length > 240 ? '${body.substring(0, 240)}...' : body;
  }

  String? _extractText(Map<String, dynamic> data) {
    final candidates = data['candidates'];
    if (candidates is! List || candidates.isEmpty) return null;
    final candidate = candidates.first;
    if (candidate is! Map<String, dynamic>) return null;
    final content = candidate['content'];
    if (content is! Map<String, dynamic>) return null;
    final parts = content['parts'];
    if (parts is! List) return null;

    final buffer = StringBuffer();
    for (final part in parts) {
      if (part is Map<String, dynamic> && part['text'] is String) {
        buffer.write(part['text']);
      }
    }
    return buffer.isEmpty ? null : buffer.toString();
  }
}
