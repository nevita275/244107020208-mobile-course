import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_optimization/core/failures.dart';
import 'package:week11_performance_optimization/features/notes/domain/entities/note.dart';
import 'package:week11_performance_optimization/features/notes/presentation/pages/notes_page.dart';
import 'package:week11_performance_optimization/features/notes/presentation/providers/notes_providers.dart';

import 'support/fake_note_repository.dart';

void main() {
  testWidgets('daftar 500 catatan dibatasi 50 item per halaman widget', (
    tester,
  ) async {
    final items = List.generate(
      500,
      (index) => Note(
        id: index + 1,
        title: 'Catatan Uji ${index + 1}',
        body: 'Isi $index',
        updatedAt: DateTime(2026, 9, 18),
      ),
    );
    await _pumpNotesPage(tester, FakeNoteRepository(items: items));

    expect(find.byType(ListTile).evaluate().length, lessThanOrEqualTo(50));
  });

  testWidgets('pencarian menunggu 250 ms sebelum memfilter', (tester) async {
    final repository = FakeNoteRepository(
      items: [
        Note(
          id: 1,
          title: 'Catatan Uji',
          body: 'Isi',
          updatedAt: DateTime(2026, 9, 18),
        ),
      ],
    );
    await _pumpNotesPage(tester, repository);

    await tester.enterText(
      find.byKey(const ValueKey('notes-search-field')),
      'tidak ditemukan',
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Tidak ada catatan yang cocok'), findsNothing);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada catatan yang cocok'), findsOneWidget);
  });

  testWidgets('daftar Notes kosong menampilkan empty state awal', (
    tester,
  ) async {
    await _pumpNotesPage(tester, FakeNoteRepository());

    expect(find.text('Belum ada catatan'), findsOneWidget);
    expect(find.text('Tidak ada catatan yang cocok'), findsNothing);
  });

  testWidgets('query tanpa hasil menampilkan empty state pencarian', (
    tester,
  ) async {
    final repository = FakeNoteRepository(items: [_existingNote()]);
    await _pumpNotesPage(tester, repository);

    await tester.enterText(
      find.byKey(const ValueKey('notes-search-field')),
      'judul tidak ada',
    );
    await tester.pumpAndSettle();

    expect(find.text('Tidak ada catatan yang cocok'), findsOneWidget);
    expect(find.text('Belum ada catatan'), findsNothing);
    expect(find.text('Catatan tersimpan'), findsNothing);
  });

  testWidgets('query judul case-insensitive hanya menampilkan catatan cocok', (
    tester,
  ) async {
    final repository = FakeNoteRepository(
      items: [
        _existingNote(),
        Note(title: 'Belanja bulanan', updatedAt: DateTime(2026, 9, 20)),
      ],
    );
    await _pumpNotesPage(tester, repository);

    await tester.enterText(
      find.byKey(const ValueKey('notes-search-field')),
      'CATATAN',
    );
    await tester.pumpAndSettle();

    expect(find.text('Catatan tersimpan'), findsOneWidget);
    expect(find.text('Belanja bulanan'), findsNothing);
  });

  testWidgets('perubahan query memperbarui hasil pencarian', (tester) async {
    final repository = FakeNoteRepository(
      items: [
        _existingNote(),
        Note(title: 'Belanja bulanan', updatedAt: DateTime(2026, 9, 20)),
      ],
    );
    await _pumpNotesPage(tester, repository);
    final searchField = find.byKey(const ValueKey('notes-search-field'));

    await tester.enterText(searchField, 'CATATAN');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Catatan tersimpan'), findsOneWidget);
    expect(find.text('Belanja bulanan'), findsNothing);

    await tester.enterText(searchField, 'belanja');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Catatan tersimpan'), findsNothing);
    expect(find.text('Belanja bulanan'), findsOneWidget);

    await tester.enterText(searchField, '');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Catatan tersimpan'), findsOneWidget);
    expect(find.text('Belanja bulanan'), findsOneWidget);
  });

  testWidgets('menambah catatan cocok saat pencarian aktif menampilkannya', (
    tester,
  ) async {
    final repository = FakeNoteRepository();
    await _pumpNotesPage(tester, repository);

    await tester.enterText(
      find.byKey(const ValueKey('notes-search-field')),
      'rencana',
    );
    await tester.pumpAndSettle();
    expect(find.text('Belum ada catatan'), findsOneWidget);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Tambah'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Rencana kerja');
    await tester.tap(find.widgetWithText(FilledButton, 'Tambah'));
    await tester.pumpAndSettle();

    expect(find.text('Rencana kerja'), findsOneWidget);
    expect(find.text('Tidak ada catatan yang cocok'), findsNothing);
    expect(repository.addCalls, 1);
  });

  testWidgets('mengedit catatan keluar dari hasil pencarian aktif', (
    tester,
  ) async {
    final repository = FakeNoteRepository(items: [_existingNote()]);
    await _pumpNotesPage(tester, repository);

    await tester.enterText(
      find.byKey(const ValueKey('notes-search-field')),
      'catatan',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Catatan tersimpan'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Belanja bulanan');
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Catatan tersimpan'), findsNothing);
    expect(find.text('Belanja bulanan'), findsNothing);
    expect(find.text('Tidak ada catatan yang cocok'), findsOneWidget);
    expect(repository.updateCalls, 1);
  });

  testWidgets('menghapus catatan terakhir mengosongkan hasil pencarian aktif', (
    tester,
  ) async {
    final repository = FakeNoteRepository(items: [_existingNote()]);
    await _pumpNotesPage(tester, repository);

    await tester.enterText(
      find.byKey(const ValueKey('notes-search-field')),
      'catatan',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hapus catatan'));
    await tester.pumpAndSettle();

    expect(find.text('Catatan tersimpan'), findsNothing);
    expect(find.text('Belum ada catatan'), findsOneWidget);
    expect(repository.deleteCalls, 1);
  });

  testWidgets('judul kosong ditolak oleh form catatan', (tester) async {
    final repository = FakeNoteRepository();
    final container = await _pumpNotesPage(tester, repository);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Tambah'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Tambah'));
    await tester.pumpAndSettle();

    expect(find.text('Judul wajib diisi'), findsOneWidget);
    expect(container.read(notesProvider).requireValue, isEmpty);
    expect(repository.addCalls, 0);
  });

  testWidgets('judul yang hanya berisi spasi ditolak oleh form catatan', (
    tester,
  ) async {
    final repository = FakeNoteRepository();
    final container = await _pumpNotesPage(tester, repository);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Tambah'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '   ');
    await tester.tap(find.widgetWithText(FilledButton, 'Tambah'));
    await tester.pumpAndSettle();

    expect(find.text('Judul wajib diisi'), findsOneWidget);
    expect(container.read(notesProvider).requireValue, isEmpty);
    expect(repository.addCalls, 0);
  });

  testWidgets(
    'gagal menambah catatan mempertahankan daftar dan menampilkan pesan',
    (tester) async {
      final note = _existingNote();
      const failureMessage = 'Database tidak dapat menyimpan catatan.';
      final repository = FakeNoteRepository(
        items: [note],
        addFailure: const LocalFailure(failureMessage),
      );
      final container = await _pumpNotesPage(tester, repository);

      await tester.tap(find.widgetWithText(FloatingActionButton, 'Tambah'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Catatan baru');
      await tester.tap(find.widgetWithText(FilledButton, 'Tambah'));
      await tester.pumpAndSettle();

      expect(find.text(note.title), findsOneWidget);
      expect(find.text(failureMessage), findsOneWidget);
      expect(container.read(notesProvider).requireValue, [note]);
      expect(repository.addCalls, 1);
    },
  );

  testWidgets(
    'gagal mengubah catatan mempertahankan daftar dan menampilkan pesan',
    (tester) async {
      final note = _existingNote();
      const failureMessage = 'Database tidak dapat memperbarui catatan.';
      final repository = FakeNoteRepository(
        items: [note],
        updateFailure: const LocalFailure(failureMessage),
      );
      final container = await _pumpNotesPage(tester, repository);

      await tester.tap(find.text(note.title));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Judul baru');
      await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
      await tester.pumpAndSettle();

      expect(find.text(note.title), findsOneWidget);
      expect(find.text('Judul baru'), findsNothing);
      expect(find.text(failureMessage), findsOneWidget);
      expect(container.read(notesProvider).requireValue, [note]);
      expect(repository.updateCalls, 1);
    },
  );

  testWidgets(
    'gagal menghapus catatan mempertahankan daftar dan menampilkan pesan',
    (tester) async {
      final note = _existingNote();
      const failureMessage = 'Database tidak dapat menghapus catatan.';
      final repository = FakeNoteRepository(
        items: [note],
        deleteFailure: const LocalFailure(failureMessage),
      );
      final container = await _pumpNotesPage(tester, repository);

      await tester.tap(find.byTooltip('Hapus catatan'));
      await tester.pumpAndSettle();

      expect(find.text(note.title), findsOneWidget);
      expect(find.text(failureMessage), findsOneWidget);
      expect(container.read(notesProvider).requireValue, [note]);
      expect(repository.deleteCalls, 1);
    },
  );

  testWidgets(
    'gagal CRUD tidak mengganti error pemuatan awal dengan daftar kosong',
    (tester) async {
      const fetchFailureMessage = 'Database tidak dapat memuat catatan.';
      const addFailureMessage = 'Database tidak dapat menyimpan catatan.';
      final repository = FakeNoteRepository(
        fetchFailure: const LocalFailure(fetchFailureMessage),
        addFailure: const LocalFailure(addFailureMessage),
      );
      final container = await _pumpNotesPage(tester, repository);

      await tester.tap(find.widgetWithText(FloatingActionButton, 'Tambah'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Catatan baru');
      await tester.tap(find.widgetWithText(FilledButton, 'Tambah'));
      await tester.pumpAndSettle();

      expect(container.read(notesProvider).hasError, isTrue);
      expect(find.text(fetchFailureMessage), findsOneWidget);
      expect(find.text('Belum ada catatan'), findsNothing);
      expect(find.text(addFailureMessage), findsOneWidget);
      expect(repository.addCalls, 1);
    },
  );
}

Future<ProviderContainer> _pumpNotesPage(
  WidgetTester tester,
  FakeNoteRepository repository,
) async {
  final container = ProviderContainer(
    overrides: [noteRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: NotesPage()),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Note _existingNote() => Note(
  id: 1,
  title: 'Catatan tersimpan',
  body: 'Isi sebelumnya',
  updatedAt: DateTime(2026, 9, 18),
);
