import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_optimization/features/ai_chat/data/ai_chat_store.dart';
import 'package:week11_performance_optimization/features/ai_chat/data/gemini_chat_repository.dart';
import 'package:week11_performance_optimization/features/ai_chat/domain/entities/chat_message.dart';

import 'support/ai_chat_test_fakes.dart';

void main() {
  test('empty API key is rejected before sending a request', () async {
    final adapter = StubHttpClientAdapter((_) => _successResponse());
    final repository = _repository(
      apiKeyStore: FakeSecureApiKeyStore(null),
      chatStore: FakeAiChatStore(),
      adapter: adapter,
    );

    await expectLater(
      repository.streamReply(_conversation).toList(),
      throwsA(isA<MissingGeminiApiKeyException>()),
    );

    expect(adapter.requestCount, 0);
  });

  test(
    'API authorization, rate-limit, and server errors are friendly',
    () async {
      const cases = [
        (401, 'API key Gemini'),
        (403, 'API key Gemini'),
        (429, 'membatasi permintaan'),
        (503, 'Layanan Gemini'),
      ];

      for (final (status, expectedMessage) in cases) {
        final adapter = StubHttpClientAdapter(
          (_) => ResponseBody.fromString(
            '{"error":{}}',
            status,
            headers: const {
              'content-type': ['application/json'],
            },
          ),
        );
        final repository = _repository(
          apiKeyStore: FakeSecureApiKeyStore(String.fromCharCode(120)),
          chatStore: FakeAiChatStore(),
          adapter: adapter,
        );

        await expectLater(
          repository.streamReply(_conversation).toList(),
          throwsA(
            isA<AiChatRequestException>().having(
              (error) => error.message,
              'message',
              contains(expectedMessage),
            ),
          ),
        );
        expect(adapter.requestCount, 1);
      }
    },
  );

  test('request is blocked after the daily quota is used', () async {
    final database = await openAiMemoryDatabase();
    addTearDown(database.close);
    final store = AiChatStore(openDb: () async => database);
    final today = DateTime.now();
    for (var request = 0; request < maxAiRequestsPerDay; request++) {
      expect(await store.tryConsumeDailyRequest(now: today), isTrue);
    }
    final adapter = StubHttpClientAdapter((_) => _successResponse());
    final repository = _repository(
      apiKeyStore: FakeSecureApiKeyStore(String.fromCharCode(120)),
      chatStore: store,
      adapter: adapter,
    );

    await expectLater(
      repository.streamReply(_conversation).toList(),
      throwsA(
        isA<AiChatRequestException>().having(
          (error) => error.message,
          'message',
          contains('Batas 20 permintaan'),
        ),
      ),
    );

    expect(adapter.requestCount, 0);
  });

  test('successful response is cached and reused without an API key', () async {
    final database = await openAiMemoryDatabase();
    addTearDown(database.close);
    final store = AiChatStore(openDb: () async => database);
    final adapter = StubHttpClientAdapter((_) => _successResponse());
    final firstRepository = _repository(
      apiKeyStore: FakeSecureApiKeyStore(String.fromCharCode(120)),
      chatStore: store,
      adapter: adapter,
    );

    final firstAnswer = await firstRepository
        .streamReply(_conversation)
        .toList();
    final keylessStore = FakeSecureApiKeyStore(null);
    final cachedRepository = _repository(
      apiKeyStore: keylessStore,
      chatStore: store,
      adapter: adapter,
    );
    final cachedAnswer = await cachedRepository
        .streamReply(_conversation)
        .toList();

    expect(firstAnswer.join(), 'Balasan dari fake.');
    expect(cachedAnswer.join(), 'Balasan dari fake.');
    expect(adapter.requestCount, 1);
    expect(keylessStore.readCount, 0);

    final request = adapter.lastRequest!;
    expect(
      request.uri.path,
      '/v1beta/models/gemini-3.5-flash-lite:streamGenerateContent',
    );
    expect(request.queryParameters, {'alt': 'sse'});
    expect(request.responseType, ResponseType.stream);
    final requestData = request.data as Map<String, dynamic>;
    expect(requestData['systemInstruction'], isA<Map<String, dynamic>>());
    expect(requestData['generationConfig'], {
      'thinkingConfig': {'thinkingLevel': 'MINIMAL'},
      'maxOutputTokens': 512,
    });
    expect(requestData['contents'], isA<List<dynamic>>());
  });
}

final _conversation = [
  const ChatMessage(role: ChatRole.user, text: 'Buat ringkasan singkat.'),
];

GeminiChatRepository _repository({
  required FakeSecureApiKeyStore apiKeyStore,
  required AiChatStore chatStore,
  required StubHttpClientAdapter adapter,
}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://unit.test'));
  dio.httpClientAdapter = adapter;
  return GeminiChatRepository(
    apiKeyStore: apiKeyStore,
    chatStore: chatStore,
    dio: dio,
  );
}

ResponseBody _successResponse() {
  final payload = jsonEncode({
    'candidates': [
      {
        'content': {
          'parts': [
            {'text': 'Balasan dari fake.'},
          ],
        },
      },
    ],
  });
  return ResponseBody.fromString(
    'data: $payload\n\n',
    200,
    headers: const {
      'content-type': ['text/event-stream'],
    },
  );
}
