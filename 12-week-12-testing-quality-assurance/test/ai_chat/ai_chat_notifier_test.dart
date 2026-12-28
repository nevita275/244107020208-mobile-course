import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week12_testing_qa/features/ai_chat/data/gemini_chat_repository.dart';
import 'package:week12_testing_qa/features/ai_chat/presentation/providers/ai_chat_providers.dart';

import 'support/ai_chat_test_fakes.dart';

void main() {
  group('AiChatNotifier', () {
    test('mengabaikan pesan hanya spasi tanpa memanggil repository', () async {
      final repository = FakeAiChatRepository();
      final container = ProviderContainer(
        overrides: [aiChatRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      await container.read(aiChatProvider.notifier).sendMessage('   ');

      expect(container.read(aiChatProvider).messages, isEmpty);
      expect(repository.callCount, 0);
    });

    test('menolak pesan melebihi batas karakter', () async {
      final repository = FakeAiChatRepository();
      final container = ProviderContainer(
        overrides: [aiChatRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      await container
          .read(aiChatProvider.notifier)
          .sendMessage('a' * (maxAiInputLength + 1));

      expect(
        container.read(aiChatProvider).errorMessage,
        'Pesan maksimal $maxAiInputLength karakter.',
      );
      expect(repository.callCount, 0);
    });

    test(
      'menyimpan pesan kegagalan repository dan menghapus placeholder',
      () async {
        final repository = FakeAiChatRepository(
          failure: const AiChatRequestException('Server palsu gagal.'),
        );
        final container = ProviderContainer(
          overrides: [aiChatRepositoryProvider.overrideWithValue(repository)],
        );
        addTearDown(container.dispose);

        await container.read(aiChatProvider.notifier).sendMessage('Bantu saya');

        final state = container.read(aiChatProvider);
        expect(state.errorMessage, 'Server palsu gagal.');
        expect(state.isStreaming, isFalse);
        expect(state.messages.any((message) => message.text.isEmpty), isFalse);
        expect(repository.callCount, 1);
      },
    );

    test('stream sukses menghasilkan satu pesan chat', () async {
      final repository = FakeAiChatRepository();
      final container = ProviderContainer(
        overrides: [aiChatRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      await container.read(aiChatProvider.notifier).sendMessage('Bantu saya');

      final state = container.read(aiChatProvider);
      expect(state.errorMessage, isNull);
      expect(state.isStreaming, isFalse);
      expect(state.messages, hasLength(2));
      expect(state.messages.last.text, 'Jawaban palsu.');
      expect(repository.callCount, 1);
    });
  });
}
