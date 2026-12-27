import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_optimization/features/notes/domain/entities/note.dart';
import 'package:week11_performance_optimization/features/notes/domain/usecases/search_notes.dart';

void main() {
  final notes = [
    Note(title: 'Belanja Mingguan', updatedAt: DateTime(2026, 9, 18)),
    Note(title: 'Catatan kuliah', updatedAt: DateTime(2026, 9, 19)),
  ];
  const searchNotes = SearchNotes();

  test('query kosong atau spasi mengembalikan semua Notes', () {
    expect(searchNotes(notes, ''), notes);
    expect(searchNotes(notes, '   '), notes);
  });

  test('pencarian judul tidak membedakan huruf besar dan kecil', () {
    expect(searchNotes(notes, '  BELANJA '), [notes.first]);
  });

  test('pencarian tidak mencocokkan isi catatan', () {
    final note = Note(
      title: 'Catatan kuliah',
      body: 'Belanja Mingguan',
      updatedAt: DateTime(2026, 9, 20),
    );

    expect(searchNotes([note], 'belanja'), isEmpty);
  });

  test('query tanpa kecocokan mengembalikan daftar kosong', () {
    expect(searchNotes(notes, 'tidak ditemukan'), isEmpty);
  });
}
