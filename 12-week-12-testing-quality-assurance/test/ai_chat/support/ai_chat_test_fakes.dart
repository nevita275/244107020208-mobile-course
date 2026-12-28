import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:week12_testing_qa/features/ai_chat/data/ai_chat_store.dart';
import 'package:week12_testing_qa/features/ai_chat/data/gemini_chat_repository.dart';
import 'package:week12_testing_qa/features/ai_chat/data/secure_api_key_store.dart';
import 'package:week12_testing_qa/features/ai_chat/domain/entities/chat_message.dart';
import 'package:week12_testing_qa/features/ai_chat/domain/repositories/ai_chat_repository.dart';

class FakeSecureApiKeyStore extends SecureApiKeyStore {
  FakeSecureApiKeyStore(this.value);

  final String? value;
  int readCount = 0;

  @override
  Future<String?> readApiKey() async {
    readCount++;
    return value;
  }
}

class FakeAiChatStore extends AiChatStore {
  FakeAiChatStore({this.cachedAnswer, this.allowRequest = true})
    : super(openDb: _unexpectedDatabase);

  final String? cachedAnswer;
  final bool allowRequest;
  int consumedRequests = 0;
  String? savedAnswer;

  @override
  Future<String?> readCachedAnswer(String cacheKey) async => cachedAnswer;

  @override
  Future<void> saveCachedAnswer(String cacheKey, String answer) async {
    savedAnswer = answer;
  }

  @override
  Future<bool> tryConsumeDailyRequest({DateTime? now}) async {
    consumedRequests++;
    return allowRequest;
  }
}

class StubHttpClientAdapter implements HttpClientAdapter {
  StubHttpClientAdapter(this.responseForRequest);

  final ResponseBody Function(RequestOptions options) responseForRequest;
  int requestCount = 0;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestCount++;
    lastRequest = options;
    return responseForRequest(options);
  }

  @override
  void close({bool force = false}) {}
}

class FakeAiChatRepository implements AiChatRepository {
  FakeAiChatRepository({this.failure});

  final AiChatRequestException? failure;
  String? latestUserPromptOverride;
  bool? forceOffline;
  int callCount = 0;

  @override
  Stream<String> streamReply(
    List<ChatMessage> conversation, {
    String? latestUserPromptOverride,
    bool forceOffline = false,
  }) async* {
    callCount++;
    this.latestUserPromptOverride = latestUserPromptOverride;
    this.forceOffline = forceOffline;
    if (failure != null) throw failure!;
    yield 'Jawaban ';
    yield 'palsu.';
  }
}

Future<Database> openAiMemoryDatabase() async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  return openDatabase(
    inMemoryDatabasePath,
    version: 1,
    onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE ai_chat_cache(
          cache_key TEXT PRIMARY KEY,
          answer TEXT NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE ai_request_usage(
          usage_date TEXT PRIMARY KEY,
          request_count INTEGER NOT NULL
        )
      ''');
    },
  );
}

Future<Database> _unexpectedDatabase() async {
  throw StateError('Unexpected SQLite access in fake store.');
}
