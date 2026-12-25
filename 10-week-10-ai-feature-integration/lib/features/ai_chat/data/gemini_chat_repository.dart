import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

import '../domain/entities/chat_message.dart';
import '../domain/repositories/ai_chat_repository.dart';
import 'ai_chat_store.dart';
import 'gemini_sse_parser.dart';
import 'secure_api_key_store.dart';

const geminiChatModel = 'gemini-3.5-flash-lite';
const geminiSystemInstruction =
    'Anda adalah asisten catatan. Bantu pengguna memahami dan menyusun '
    'catatan. Jawab dalam Bahasa Indonesia secara singkat dan jelas.';

class MissingGeminiApiKeyException implements Exception {
  const MissingGeminiApiKeyException();
}

class AiChatRequestException implements Exception {
  const AiChatRequestException(this.message);

  final String message;
}

class GeminiChatRepository implements AiChatRepository {
  GeminiChatRepository({
    required this.apiKeyStore,
    required this.chatStore,
    Dio? dio,
    this.parser = const GeminiSseParser(),
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: 'https://generativelanguage.googleapis.com',
               connectTimeout: const Duration(seconds: 15),
               receiveTimeout: const Duration(seconds: 60),
             ),
           );

  final SecureApiKeyStore apiKeyStore;
  final AiChatStore chatStore;
  final Dio _dio;
  final GeminiSseParser parser;

  @override
  Stream<String> streamReply(
    List<ChatMessage> conversation, {
    String? latestUserPromptOverride,
    bool forceOffline = false,
  }) async* {
    final contents = conversation.indexed
        .map(
          (entry) => _contentFor(
            entry.$2,
            promptOverride: entry.$1 == conversation.length - 1
                ? latestUserPromptOverride
                : null,
          ),
        )
        .toList();
    final requestData = {
      'systemInstruction': {
        'parts': [
          {'text': geminiSystemInstruction},
        ],
      },
      'generationConfig': {
        'thinkingConfig': {'thinkingLevel': 'MINIMAL'},
        'maxOutputTokens': 512,
      },
      'contents': contents,
    };
    final cacheKey = sha256
        .convert(
          utf8.encode(
            jsonEncode({'model': geminiChatModel, 'request': requestData}),
          ),
        )
        .toString();
    final cachedAnswer = await chatStore.readCachedAnswer(cacheKey);
    if (cachedAnswer != null && cachedAnswer.trim().isNotEmpty) {
      yield cachedAnswer;
      return;
    }

    if (forceOffline) {
      throw const AiChatRequestException(
        'Simulasi offline sedang aktif. Matikan di Pengaturan, lalu coba lagi.',
      );
    }

    final apiKey = await apiKeyStore.readApiKey();
    if (apiKey == null || apiKey.trim().isEmpty) {
      throw const MissingGeminiApiKeyException();
    }
    if (!await chatStore.tryConsumeDailyRequest()) {
      throw const AiChatRequestException(
        'Batas 20 permintaan hari ini sudah tercapai. Coba lagi besok.',
      );
    }

    try {
      final response = await _dio.post<ResponseBody>(
        '/v1beta/models/$geminiChatModel:streamGenerateContent',
        queryParameters: const {'alt': 'sse'},
        data: requestData,
        options: Options(
          headers: {'x-goog-api-key': apiKey},
          responseType: ResponseType.stream,
        ),
      );

      final responseBody = response.data;
      if (responseBody == null) {
        throw const AiChatRequestException(
          'Respons asisten kosong. Silakan coba lagi.',
        );
      }
      final answer = StringBuffer();
      await for (final chunk in parser.parse(responseBody.stream)) {
        answer.write(chunk);
        yield chunk;
      }
      final completeAnswer = answer.toString();
      if (completeAnswer.trim().isEmpty) {
        throw const AiChatRequestException(
          'Asisten mengirim jawaban kosong. Silakan coba lagi.',
        );
      }
      await chatStore.saveCachedAnswer(cacheKey, completeAnswer);
    } on DioException catch (error) {
      throw _friendlyDioException(error);
    }
  }

  Map<String, Object> _contentFor(
    ChatMessage message, {
    String? promptOverride,
  }) {
    return {
      'role': message.role == ChatRole.user ? 'user' : 'model',
      'parts': [
        {'text': promptOverride ?? message.text},
      ],
    };
  }

  AiChatRequestException _friendlyDioException(DioException error) {
    final status = error.response?.statusCode;
    if (status == 401 || status == 403) {
      return const AiChatRequestException(
        'API key Gemini ditolak. Periksa atau perbarui API key di Pengaturan.',
      );
    }
    if (status == 429) {
      return const AiChatRequestException(
        'Gemini sedang membatasi permintaan. Tunggu sebentar, lalu coba lagi.',
      );
    }
    if (status != null && status >= 500) {
      return const AiChatRequestException(
        'Layanan Gemini sedang bermasalah. Silakan coba lagi nanti.',
      );
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return const AiChatRequestException(
        'Koneksi ke Gemini terlalu lama. Periksa jaringan, lalu coba lagi.',
      );
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.unknown) {
      return const AiChatRequestException(
        'Tidak ada koneksi internet. Periksa jaringan, lalu coba lagi.',
      );
    }
    return const AiChatRequestException(
      'Gemini belum dapat menjawab. Silakan coba lagi.',
    );
  }
}
