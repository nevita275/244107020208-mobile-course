import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/app_providers.dart';
import '../../data/ai_chat_store.dart';
import '../../data/gemini_chat_repository.dart';
import '../../data/secure_api_key_store.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/ai_chat_repository.dart';

const maxAiInputLength = 1000;

final secureApiKeyStoreProvider = Provider<SecureApiKeyStore>(
  (ref) => SecureApiKeyStore(),
);

final aiChatStoreProvider = Provider<AiChatStore>((ref) => AiChatStore());

final aiChatRepositoryProvider = Provider<AiChatRepository>(
  (ref) => GeminiChatRepository(
    apiKeyStore: ref.watch(secureApiKeyStoreProvider),
    chatStore: ref.watch(aiChatStoreProvider),
  ),
);

final aiChatProvider = NotifierProvider<AiChatNotifier, AiChatState>(
  AiChatNotifier.new,
);

class AiChatState {
  const AiChatState({
    this.messages = const [],
    this.isStreaming = false,
    this.errorMessage,
  });

  final List<ChatMessage> messages;
  final bool isStreaming;
  final String? errorMessage;
}

class AiChatNotifier extends Notifier<AiChatState> {
  List<ChatMessage>? _lastConversation;

  @override
  AiChatState build() => const AiChatState();

  Future<void> sendMessage(
    String input, {
    List<String> noteTitles = const [],
  }) async {
    final text = input.trim();
    if (text.isEmpty || state.isStreaming) return;
    if (text.length > maxAiInputLength) {
      state = AiChatState(
        messages: state.messages,
        errorMessage: 'Pesan maksimal $maxAiInputLength karakter.',
      );
      return;
    }

    final userMessage = ChatMessage(role: ChatRole.user, text: text);
    final conversation = List<ChatMessage>.unmodifiable([
      ...state.messages,
      userMessage,
    ]);
    _lastConversation = conversation;
    await _streamConversation(conversation, noteTitles);
  }

  Future<void> retryLastMessage({List<String> noteTitles = const []}) async {
    final conversation = _lastConversation;
    if (conversation == null || state.isStreaming) return;
    await _streamConversation(conversation, noteTitles);
  }

  Future<void> _streamConversation(
    List<ChatMessage> conversation,
    List<String> noteTitles,
  ) async {
    state = AiChatState(
      messages: [
        ...conversation,
        const ChatMessage(role: ChatRole.assistant, text: ''),
      ],
      isStreaming: true,
    );

    var answer = '';
    try {
      final latestUserPromptOverride = noteTitles.isEmpty
          ? null
          : 'Judul catatan yang dibagikan atas izin pengguna '
                '(isi catatan tidak disertakan):\n'
                '${noteTitles.map((title) => '- $title').join('\n')}\n\n'
                'Pesan pengguna: ${conversation.last.text}';
      await for (final chunk
          in ref
              .read(aiChatRepositoryProvider)
              .streamReply(
                conversation,
                latestUserPromptOverride: latestUserPromptOverride,
                forceOffline: ref.read(forceOfflineProvider),
              )) {
        answer += chunk;
        final messages = [...state.messages];
        messages[messages.length - 1] = ChatMessage(
          role: ChatRole.assistant,
          text: answer,
        );
        state = AiChatState(messages: messages, isStreaming: true);
      }
      if (answer.trim().isEmpty) {
        throw const FormatException('Gemini mengirim jawaban kosong.');
      }
      state = AiChatState(messages: state.messages);
    } on AiChatRequestException catch (error) {
      _setFailure(error.message);
    } on MissingGeminiApiKeyException {
      _setFailure('Tambahkan API key Gemini di Pengaturan untuk mulai chat.');
    } on Exception {
      _setFailure('Terjadi kendala saat menyiapkan chat. Silakan coba lagi.');
    }
  }

  void _setFailure(String message) {
    state = AiChatState(
      messages: _messagesWithoutEmptyAssistant(),
      errorMessage: message,
    );
  }

  List<ChatMessage> _messagesWithoutEmptyAssistant() {
    final messages = [...state.messages];
    if (messages.isNotEmpty &&
        messages.last.role == ChatRole.assistant &&
        messages.last.text.isEmpty) {
      messages.removeLast();
    }
    return messages;
  }
}
