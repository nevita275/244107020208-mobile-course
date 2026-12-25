import '../entities/chat_message.dart';

abstract interface class AiChatRepository {
  Stream<String> streamReply(
    List<ChatMessage> conversation, {
    String? latestUserPromptOverride,
    bool forceOffline = false,
  });
}
