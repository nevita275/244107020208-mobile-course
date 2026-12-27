import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../notes/domain/entities/note.dart';
import '../../../notes/presentation/providers/notes_providers.dart';
import '../../domain/entities/chat_message.dart';
import '../providers/ai_chat_providers.dart';

class AiChatPage extends ConsumerStatefulWidget {
  const AiChatPage({super.key});

  @override
  ConsumerState<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends ConsumerState<AiChatPage> {
  late final TextEditingController _inputController;
  bool _includeNoteTitles = false;

  @override
  void initState() {
    super.initState();
    _inputController = TextEditingController();
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(aiChatProvider);
    final notes = ref.watch(notesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Asisten Catatan')),
      body: Column(
        children: [
          Expanded(child: _buildConversation(chat)),
          SwitchListTile(
            key: const ValueKey('include-note-titles'),
            title: const Text('Sertakan judul catatan'),
            subtitle: Text(
              _includeNoteTitles
                  ? 'Judul catatan saja akan dikirim ke Google Gemini.'
                  : 'Catatan lokal tidak dikirim.',
            ),
            value: _includeNoteTitles,
            onChanged: chat.isStreaming
                ? null
                : (value) => setState(() => _includeNoteTitles = value),
          ),
          if (_includeNoteTitles)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Peringatan privasi: judul catatan di perangkat akan dikirim '
                'ke Google Gemini atas pilihan Anda. Isi catatan tidak ikut.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (chat.errorMessage case final error?)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Column(
                children: [
                  Text(
                    error,
                    key: const ValueKey('ai-chat-error'),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  TextButton(
                    onPressed: chat.isStreaming
                        ? null
                        : () => _retryLastMessage(notes),
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          _buildComposer(chat.isStreaming, notes),
        ],
      ),
    );
  }

  Widget _buildConversation(AiChatState chat) {
    if (chat.messages.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Tanyakan sesuatu tentang cara mencatat atau mengembangkan ide.\n'
            'Catatan lokal Anda tidak dikirim.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: chat.messages.length,
      itemBuilder: (context, index) => _MessageBubble(
        message: chat.messages[index],
        isStreaming: chat.isStreaming && index == chat.messages.length - 1,
      ),
    );
  }

  Widget _buildComposer(bool isStreaming, AsyncValue<List<Note>> notes) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('ai-chat-input'),
                controller: _inputController,
                minLines: 1,
                maxLines: 4,
                maxLength: maxAiInputLength,
                buildCounter: (
                  context, {
                  required currentLength,
                  required isFocused,
                  required maxLength,
                }) => null,
                textInputAction: TextInputAction.send,
                onSubmitted: isStreaming ? null : (_) => _sendMessage(notes),
                decoration: const InputDecoration(
                  hintText: 'Tulis pesan...',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: 'Kirim pesan',
              onPressed: isStreaming ? null : () => _sendMessage(notes),
              icon: isStreaming
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendMessage(AsyncValue<List<Note>> notes) async {
    final text = _inputController.text;
    if (text.trim().isEmpty) return;
    final noteTitles = _selectedNoteTitles(notes);
    if (noteTitles == null) {
      _showNotesUnavailable();
      return;
    }
    FocusScope.of(context).unfocus();
    _inputController.clear();
    await ref
        .read(aiChatProvider.notifier)
        .sendMessage(text, noteTitles: noteTitles);
  }

  Future<void> _retryLastMessage(AsyncValue<List<Note>> notes) async {
    final noteTitles = _selectedNoteTitles(notes);
    if (noteTitles == null) {
      _showNotesUnavailable();
      return;
    }
    await ref
        .read(aiChatProvider.notifier)
        .retryLastMessage(noteTitles: noteTitles);
  }

  List<String>? _selectedNoteTitles(AsyncValue<List<Note>> notes) {
    if (!_includeNoteTitles) return const [];
    return notes.when(
      data: (items) => items.map((note) => note.title).toList(),
      loading: () => null,
      error: (error, stackTrace) => null,
    );
  }

  void _showNotesUnavailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Judul catatan belum tersedia. Matikan opsi berbagi atau coba lagi.',
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.isStreaming});

  final ChatMessage message;
  final bool isStreaming;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == ChatRole.user;
    final colors = Theme.of(context).colorScheme;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUser
              ? colors.primaryContainer
              : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message.text.isEmpty && isStreaming)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Flexible(child: Text(message.text)),
            if (message.text.isNotEmpty && isStreaming) ...[
              const SizedBox(width: 8),
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
