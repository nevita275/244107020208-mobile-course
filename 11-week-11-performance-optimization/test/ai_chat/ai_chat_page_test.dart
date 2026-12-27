import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_optimization/features/ai_chat/presentation/pages/ai_chat_page.dart';
import 'package:week11_performance_optimization/features/ai_chat/presentation/providers/ai_chat_providers.dart';
import 'package:week11_performance_optimization/features/notes/domain/entities/note.dart';
import 'package:week11_performance_optimization/features/notes/presentation/providers/notes_providers.dart';

import '../support/fake_note_repository.dart';
import 'support/ai_chat_test_fakes.dart';

void main() {
  testWidgets('chat streams a reply without sharing note titles by default', (
    tester,
  ) async {
    final repository = FakeAiChatRepository();
    final container = ProviderContainer(
      overrides: [
        aiChatRepositoryProvider.overrideWithValue(repository),
        noteRepositoryProvider.overrideWithValue(
          FakeNoteRepository(
            items: [
              Note(
                title: 'Judul catatan contoh',
                body: 'Isi catatan ini tidak dikirim.',
                updatedAt: DateTime(2026, 12, 25),
              ),
            ],
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: AiChatPage()),
      ),
    );
    await tester.pumpAndSettle();

    final titleSwitch = tester.widget<SwitchListTile>(
      find.byKey(const ValueKey('include-note-titles')),
    );
    expect(titleSwitch.value, isFalse);
    expect(find.text('Peringatan privasi:'), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('ai-chat-input')),
      'Bantu saya menata ide.',
    );
    await tester.tap(find.byTooltip('Kirim pesan'));
    await tester.pumpAndSettle();

    expect(find.text('Jawaban palsu.'), findsOneWidget);
    expect(repository.latestUserPromptOverride, isNull);
    expect(repository.forceOffline, isFalse);
  });
}
