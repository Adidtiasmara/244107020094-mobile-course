import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/failures.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/ai_chat_repository.dart';
import '../../domain/repositories/api_key_store.dart';

/// Gemini REST implementation with server-sent-event streaming.
///
/// The API key is read only from [ApiKeyStore] and sent as a header. It is never
/// placed in the URL, because URLs end up in logs, proxies, and error messages.
class GeminiChatRepository implements AiChatRepository {
  GeminiChatRepository({
    required http.Client client,
    required ApiKeyStore keyStore,
    this.model = 'gemini-3.5-flash-lite',
  }) : _client = client,
       _keyStore = keyStore;

  static const _baseUrl = 'https://generativelanguage.googleapis.com/v1beta';

  final http.Client _client;
  final ApiKeyStore _keyStore;
  final String model;

  @override
  Future<void> saveApiKey(String key) async {
    final value = key.trim();
    if (value.isEmpty) {
      throw const ValidationFailure('API key tidak boleh kosong.');
    }
    await _keyStore.save(value);
  }

  @override
  Future<bool> hasApiKey() async {
    final key = await _keyStore.read();
    return key != null && key.isNotEmpty;
  }

  @override
  Future<void> deleteApiKey() => _keyStore.clear();

  @override
  Stream<String> streamAnswer({required List<ChatMessage> history}) async* {
    final apiKey = await _keyStore.read();
    if (apiKey == null || apiKey.isEmpty) {
      throw const ValidationFailure(
        'API key belum diatur. Tekan ikon kunci untuk menambahkannya.',
      );
    }

    final request = http.Request(
      'POST',
      Uri.parse('$_baseUrl/models/$model:streamGenerateContent?alt=sse'),
    );
    // Header kustom ikut disalin saat redirect, jadi redirect ditolak agar key
    // tidak terkirim ke host lain.
    request.followRedirects = false;
    request.headers['Content-Type'] = 'application/json';
    request.headers['x-goog-api-key'] = apiKey;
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
      throw NetworkFailure(_describeError(response.statusCode, body));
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

  /// Pesan server tidak diteruskan ke UI karena dapat memuat detail internal.
  /// Gemini menjawab 400 dengan alasan `API_KEY_INVALID` untuk key yang salah.
  String _describeError(int statusCode, String body) {
    if (statusCode == 401 ||
        statusCode == 403 ||
        (statusCode == 400 && body.contains('API_KEY_INVALID'))) {
      return 'API key ditolak layanan AI. Ganti atau hapus key lewat ikon kunci.';
    }
    if (statusCode == 429) {
      return 'Kuota layanan AI habis. Coba lagi nanti.';
    }
    return 'Layanan AI gagal ($statusCode). Coba lagi nanti.';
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
