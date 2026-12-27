import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failures.dart';
import '../../../../providers/app_providers.dart';
import '../../../ai_chat/presentation/pages/ai_chat_page.dart';
import '../../../posts/presentation/pages/posts_page.dart';
import '../../../../pages/settings_page.dart';
import '../../domain/entities/note.dart';
import '../../domain/usecases/search_notes.dart';
import '../providers/notes_providers.dart';

// Halaman daftar catatan lokal, tetap dapat digunakan tanpa jaringan.
class NotesPage extends ConsumerStatefulWidget {
  const NotesPage({super.key});

  @override
  ConsumerState<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends ConsumerState<NotesPage> {
  late final TextEditingController _searchController;
  Timer? _searchDebounce;
  String _searchQuery = '';
  int _visibleLimit = 50;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final forceOffline = ref.watch(forceOfflineProvider);
    final syncLoading = ref.watch(
      syncControllerProvider.select((state) => state.isLoading),
    );

    return Scaffold(
      appBar: _buildAppBar(context, forceOffline, syncLoading),
      body: _buildNotesBody(context),
      floatingActionButton: _buildAddNoteButton(context),
    );
  }

  AppBar _buildAppBar(
    BuildContext context,
    bool forceOffline,
    bool syncLoading,
  ) {
    return AppBar(
      title: const Text('Catatan'),
      actions: [
        if (forceOffline)
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: Center(child: Chip(label: Text('Offline'))),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: const Center(child: _DirtyBadge()),
        ),
        _buildSyncAction(context, syncLoading),
        IconButton(
          tooltip: 'Asisten Catatan',
          icon: const Icon(Icons.auto_awesome_outlined),
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const AiChatPage())),
        ),
        IconButton(
          tooltip: 'Posts',
          icon: const Icon(Icons.article_outlined),
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => const PostsPage())),
        ),
        IconButton(
          tooltip: 'Pengaturan',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const SettingsPage())),
        ),
      ],
    );
  }

  Widget _buildSyncAction(BuildContext context, bool syncLoading) {
    return IconButton(
      tooltip: 'Sinkronkan',
      onPressed: syncLoading ? null : () => _syncNotes(context),
      icon: syncLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.sync),
    );
  }

  Future<void> _syncNotes(BuildContext context) async {
    final offline = ref.read(forceOfflineProvider);
    try {
      final count = await ref.read(syncControllerProvider.notifier).sync();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$count catatan tersinkron')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is Failure
                ? error.message
                : offline
                ? 'Sedang offline, sinkronisasi ditunda'
                : 'Sinkronisasi gagal',
          ),
        ),
      );
    }
  }

  Widget _buildNotesBody(BuildContext context) {
    final notes = ref.watch(notesProvider);
    return notes.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              error is Failure ? error.message : 'Catatan tidak dapat dimuat.',
            ),
            TextButton(
              onPressed: () => ref.invalidate(notesProvider),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
      data: (items) => _buildNotesData(context, items),
    );
  }

  Widget _buildNotesData(BuildContext context, List<Note> items) {
    final filteredItems = const SearchNotes().call(items, _searchQuery);
    return Column(
      children: [
        _buildSearchField(),
        Expanded(
          child: items.isEmpty
              ? const Center(child: Text('Belum ada catatan'))
              : filteredItems.isEmpty
              ? const Center(child: Text('Tidak ada catatan yang cocok'))
              : _buildNotesList(context, filteredItems),
        ),
      ],
    );
  }

  Widget _buildNotesList(BuildContext context, List<Note> notes) {
    final visibleCount = notes.length < _visibleLimit
        ? notes.length
        : _visibleLimit;
    final hasMore = visibleCount < notes.length;
    return ListView.builder(
      itemCount: visibleCount + (hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == visibleCount) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    _visibleLimit += 50;
                  });
                },
                child: const Text('Muat 50 catatan lagi'),
              ),
            ),
          );
        }
        return _buildNoteTile(context, notes[index]);
      },
    );
  }

  Widget _buildNoteTile(BuildContext context, Note note) {
    return _NoteTile(
      note: note,
      onEdit: () {
        _editNote(context, note);
      },
      onDelete: note.id == null
          ? null
          : () {
              _deleteNote(context, note.id!);
            },
    );
  }

  Future<void> _editNote(BuildContext context, Note note) async {
    final draft = await showDialog<_NoteDraft>(
      context: context,
      builder: (_) => _NoteDialog(
        initialTitle: note.title,
        initialBody: note.body,
        isEditing: true,
      ),
    );
    if (draft == null || note.id == null || !context.mounted) return;

    try {
      await ref
          .read(notesProvider.notifier)
          .updateNote(
            Note(
              id: note.id,
              title: draft.title,
              body: draft.body,
              updatedAt: note.updatedAt,
              dirty: note.dirty,
            ),
          );
    } catch (error) {
      if (!context.mounted) return;
      _showMutationFailure(context, error, 'Catatan tidak dapat diperbarui.');
    }
  }

  Future<void> _deleteNote(BuildContext context, int id) async {
    try {
      await ref.read(notesProvider.notifier).remove(id);
    } catch (error) {
      if (!context.mounted) return;
      _showMutationFailure(context, error, 'Catatan tidak dapat dihapus.');
    }
  }

  Widget _buildAddNoteButton(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _addNote(context),
      icon: const Icon(Icons.add),
      label: const Text('Tambah'),
    );
  }

  Future<void> _addNote(BuildContext context) async {
    final draft = await showDialog<_NoteDraft>(
      context: context,
      builder: (_) => const _NoteDialog(),
    );
    if (draft == null || !context.mounted) return;

    try {
      await ref.read(notesProvider.notifier).add(draft.title, draft.body);
    } catch (error) {
      if (!context.mounted) return;
      _showMutationFailure(context, error, 'Catatan tidak dapat disimpan.');
    }
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: TextField(
        key: const ValueKey('notes-search-field'),
        controller: _searchController,
        decoration: const InputDecoration(
          labelText: 'Cari judul catatan',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(),
        ),
        onChanged: _scheduleSearch,
      ),
    );
  }

  void _scheduleSearch(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() {
        _searchQuery = value;
        _visibleLimit = 50;
      });
    });
  }

  void _showMutationFailure(
    BuildContext context,
    Object error,
    String fallbackMessage,
  ) {
    if (!context.mounted) return;
    final message = error is Failure ? error.message : fallbackMessage;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

// Menampilkan jumlah catatan yang belum tersinkron.
class _DirtyBadge extends ConsumerWidget {
  const _DirtyBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dirtyCount = ref.watch(
      dirtyCountProvider.select(
        (value) => (
          isLoading: value.isLoading,
          hasError: value.hasError,
          count: value.value,
        ),
      ),
    );
    if (dirtyCount.isLoading) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    if (dirtyCount.hasError) {
      return const Tooltip(
        message: 'Jumlah belum tersinkron tidak dapat dimuat',
        child: Icon(Icons.sync_problem_outlined),
      );
    }
    final count = dirtyCount.count ?? 0;
    return Semantics(
      label: '$count catatan belum tersinkron',
      child: Badge(
        label: Text('$count'),
        child: const Icon(Icons.sync_outlined),
      ),
    );
  }
}
// Baris catatan menampilkan isi ringkas dan aksi hapus.
class _NoteTile extends StatelessWidget {
  const _NoteTile({
    required this.note,
    required this.onEdit,
    required this.onDelete,
  });

  final Note note;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final subtitle = <Widget>[
      if (note.body.isNotEmpty) Text(note.body),
      if (note.dirty)
        const Align(
          alignment: Alignment.centerLeft,
          child: Chip(
            avatar: Icon(Icons.cloud_upload_outlined, size: 16),
            label: Text('Belum sinkron'),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
    ];
    return ListTile(
      onTap: onEdit,
      title: Text(note.title),
      subtitle: subtitle.isEmpty
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: subtitle,
            ),
      trailing: IconButton(
        tooltip: 'Hapus catatan',
        onPressed: onDelete,
        icon: const Icon(Icons.delete_outline),
      ),
    );
  }
}

// Form dialog memiliki lifecycle sendiri untuk mengelola controller teks.
class _NoteDialog extends StatefulWidget {
  const _NoteDialog({
    this.initialTitle = '',
    this.initialBody = '',
    this.isEditing = false,
  });

  final String initialTitle;
  final String initialBody;
  final bool isEditing;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _bodyController = TextEditingController(text: widget.initialBody);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  // Validasi mencegah tombol Tambah menyimpan judul kosong.
  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      _NoteDraft(
        title: _titleController.text.trim(),
        body: _bodyController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isEditing ? 'Edit catatan' : 'Catatan baru'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Judul'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Judul wajib diisi'
                    : null,
              ),
              TextField(
                controller: _bodyController,
                decoration: const InputDecoration(labelText: 'Isi (opsional)'),
                minLines: 1,
                maxLines: 4,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.isEditing ? 'Simpan' : 'Tambah'),
        ),
      ],
    );
  }
}

// Draft hanya membawa data tervalidasi dari dialog ke notifier.
class _NoteDraft {
  const _NoteDraft({required this.title, required this.body});

  final String title;
  final String body;
}
