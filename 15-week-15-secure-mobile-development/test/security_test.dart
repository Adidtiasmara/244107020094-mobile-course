import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:week7_clean_notes/core/failures.dart';
import 'package:week7_clean_notes/features/ai_chat/data/repositories/gemini_chat_repository.dart';
import 'package:week7_clean_notes/features/ai_chat/domain/entities/chat_message.dart';
import 'package:week7_clean_notes/features/ai_chat/domain/repositories/api_key_store.dart';
import 'package:week7_clean_notes/features/notes/data/repositories/note_repository_impl.dart';
import 'package:week7_clean_notes/infra/network.dart';
import 'package:week7_clean_notes/infra/safe_log.dart';

const fakeKey = 'FAKE_KEY_FOR_TEST';

class FakeApiKeyStore implements ApiKeyStore {
  FakeApiKeyStore([this.value]);

  String? value;

  @override
  Future<void> save(String key) async => value = key;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> clear() async => value = null;
}

void main() {
  group('SEC-001 API key Gemini', () {
    late List<http.BaseRequest> requests;

    GeminiChatRepository repository(
      ApiKeyStore store, {
      int status = 200,
      String body = 'data: {"candidates":[]}\n',
    }) {
      requests = [];
      return GeminiChatRepository(
        keyStore: store,
        client: MockClient.streaming((request, _) async {
          requests.add(request);
          return http.StreamedResponse(Stream.value(utf8.encode(body)), status);
        }),
      );
    }

    Future<List<String>> ask(GeminiChatRepository repository) => repository
        .streamAnswer(history: [const ChatMessage.user('Halo')])
        .toList();

    test('dikirim lewat header, tidak pernah lewat URL', () async {
      await ask(repository(FakeApiKeyStore(fakeKey)));

      final request = requests.single;
      expect(request.url.scheme, 'https');
      expect(request.url.toString(), isNot(contains(fakeKey)));
      expect(request.url.queryParameters.keys, ['alt']);
      expect(request.headers['x-goog-api-key'], fakeKey);
      expect(request.followRedirects, isFalse);
    });

    test('setelah dihapus tidak ada permintaan yang dikirim', () async {
      final store = FakeApiKeyStore();
      final chat = repository(store);
      await chat.saveApiKey('  $fakeKey  ');
      expect(store.value, fakeKey);
      expect(await chat.hasApiKey(), isTrue);

      await chat.deleteApiKey();

      expect(await chat.hasApiKey(), isFalse);
      await expectLater(ask(chat), throwsA(isA<ValidationFailure>()));
      expect(requests, isEmpty);
    });

    const internalDetail = 'detail internal server';
    for (final (status, reason, expected) in [
      (400, 'API_KEY_INVALID', 'API key ditolak'),
      (400, 'INVALID_ARGUMENT', 'Layanan AI gagal (400)'),
      (401, '', 'API key ditolak'),
      (403, '', 'API key ditolak'),
      (429, '', 'Kuota layanan AI habis'),
      (500, '', 'Layanan AI gagal (500)'),
    ]) {
      test('respons $status $reason tidak membocorkan pesan server', () async {
        final chat = repository(
          FakeApiKeyStore(fakeKey),
          status: status,
          body: '{"error":{"message":"$internalDetail","reason":"$reason"}}',
        );
        await expectLater(
          ask(chat),
          throwsA(
            isA<NetworkFailure>().having(
              (failure) => failure.message,
              'message',
              allOf(startsWith(expected), isNot(contains(internalDetail))),
            ),
          ),
        );
      });
    }
  });

  group('SEC-002 pesan error penyimpanan', () {
    test('tidak memuat SQL atau isi catatan', () async {
      const noteText = 'isi catatan pribadi';
      final repository = NoteRepositoryImpl(
        openDb: () => throw StateError(
          "DatabaseException(disk full) sql 'INSERT INTO notes' args [$noteText]",
        ),
      );

      final messages = [
        (await repository.fetchNotes()).failure,
        (await repository.getNote(1)).failure,
        (await repository.addNote(title: noteText)).failure,
        (await repository.deleteNote(1)).failure,
        (await repository.countDirty()).failure,
        (await repository.markAllSynced()).failure,
      ].map((failure) => failure!.message);

      for (final message in messages) {
        expect(message, startsWith('Gagal '));
        expect(message, isNot(contains(noteText)));
        expect(message, isNot(contains('DatabaseException')));
      }
    });
  });

  group('SEC-003 komunikasi jaringan', () {
    test('HTTP ditolak pada build release', () {
      for (final url in [
        'http://api.example.com',
        'http://127.0.0.1:8085',
        'ftp://example.com',
        'https://',
        'example.com',
        '',
      ]) {
        expect(
          () => requireSecureBaseUrl(url, allowLocalHttp: false),
          throwsArgumentError,
          reason: url,
        );
      }
      expect(
        requireSecureBaseUrl('https://api.example.com', allowLocalHttp: false),
        'https://api.example.com',
      );
    });

    test('HTTP pada build debug hanya untuk komputer pengembang', () {
      expect(
        requireSecureBaseUrl('http://10.0.2.2:8085', allowLocalHttp: true),
        'http://10.0.2.2:8085',
      );
      expect(
        () => requireSecureBaseUrl(
          'http://127.0.0.1.example.com',
          allowLocalHttp: true,
        ),
        throwsArgumentError,
      );
    });

    test('sertifikat self-signed ditolak', () async {
      final dir = await Directory.systemTemp.createTemp('week15_tls');
      addTearDown(() => dir.delete(recursive: true));
      final cert = '${dir.path}/cert.pem';
      final key = '${dir.path}/key.pem';
      final ProcessResult openssl;
      try {
        openssl = await Process.run('openssl', [
          ...'req -x509 -newkey rsa:2048 -nodes -days 1'.split(' '),
          ...['-keyout', key, '-out', cert],
          ...['-subj', '/CN=localhost'],
          ...['-addext', 'subjectAltName=DNS:localhost'],
        ]);
      } on ProcessException {
        markTestSkipped('openssl tidak tersedia');
        return;
      }
      expect(openssl.exitCode, 0, reason: '${openssl.stderr}');

      final server = await HttpServer.bindSecure(
        InternetAddress.loopbackIPv4,
        0,
        SecurityContext()
          ..useCertificateChain(cert)
          ..usePrivateKey(key),
      );
      addTearDown(() => server.close(force: true));
      var received = 0;
      server.listen((request) {
        received++;
        request.response.close();
      }, onError: (_) {});

      final dio = createDio(baseUrl: 'https://localhost:${server.port}');
      await expectLater(
        dio.get<void>('/posts'),
        throwsA(
          isA<DioException>().having(
            (error) => error.error,
            'error',
            isA<HandshakeException>(),
          ),
        ),
      );
      expect(received, 0);
    });

    test('log HTTP tidak memuat query, header, atau body', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) {
        request.response
          ..statusCode = 401
          ..close();
      });

      final lines = <String>[];
      final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:${server.port}'))
        ..interceptors.add(RedactedLogInterceptor(lines.add));
      await expectLater(
        dio.post<void>(
          '/posts',
          queryParameters: {'token': fakeKey},
          data: {'body': fakeKey},
          options: Options(headers: {'Authorization': fakeKey}),
        ),
        throwsA(isA<DioException>()),
      );

      expect(lines, ['POST 127.0.0.1/posts 401']);
    });
  });

  test('SEC-004 dan SEC-005 konfigurasi Android tetap ketat', () {
    const main = 'android/app/src/main';
    final manifest = File('$main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:allowBackup="false"'));
    expect(manifest, contains('android:usesCleartextTraffic="false"'));
    for (final (attribute, name) in [
      ('dataExtractionRules', 'data_extraction_rules'),
      ('networkSecurityConfig', 'network_security_config'),
    ]) {
      expect(manifest, contains('android:$attribute="@xml/$name"'));
      expect(File('$main/res/xml/$name.xml').existsSync(), isTrue);
    }
  });
}
