import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../data/prefs.dart';
import '../features/ai_chat/presentation/providers/ai_chat_providers.dart';
import '../providers/app_providers.dart';

// Provider repository agar dependensi penyimpanan mudah diganti saat diuji.
final prefsRepositoryProvider = Provider<PrefsRepository>(
  (ref) => PrefsRepository(),
);

final lastOpenedProvider = FutureProvider<String?>((ref) async {
  final repository = ref.watch(prefsRepositoryProvider);
  final previousOpened = await repository.getLastOpened();
  await repository.markOpenedNow();
  return previousOpened;
});

// Provider async mengelola status loading, error, dan nilai tema.
final darkModeProvider = AsyncNotifierProvider<DarkModeNotifier, bool>(
  DarkModeNotifier.new,
);

class DarkModeNotifier extends AsyncNotifier<bool> {
  // Nilai awal dibaca dari preferensi lokal.
  @override
  Future<bool> build() async {
    final repository = ref.watch(prefsRepositoryProvider);
    return repository.getDarkMode();
  }

  // Mengubah state dan menyimpan pilihan baru, sambil menangkap error.
  Future<void> toggle() async {
    final next = !(state.value ?? false);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(prefsRepositoryProvider).setDarkMode(next);
      return next;
    });
  }
}

// Halaman pengaturan merender setiap kemungkinan state provider.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final darkMode = ref.watch(darkModeProvider);
    final forceOffline = ref.watch(forceOfflineProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          darkMode.when(
            loading: () => const ListTile(
              title: Text('Mode gelap'),
              trailing: CircularProgressIndicator(),
            ),
            error: (error, stackTrace) => ListTile(
              title: const Text('Preferensi tidak dapat dimuat.'),
              trailing: TextButton(
                onPressed: () => ref.invalidate(darkModeProvider),
                child: const Text('Coba lagi'),
              ),
            ),
            data: (enabled) => SwitchListTile(
              title: const Text('Mode gelap'),
              value: enabled,
              onChanged: (_) => ref.read(darkModeProvider.notifier).toggle(),
            ),
          ),
          SwitchListTile(
            title: const Text('Simulasi offline'),
            value: forceOffline,
            onChanged: (_) => ref.read(forceOfflineProvider.notifier).toggle(),
          ),
          const _GeminiApiKeySettings(),
          Consumer(
            builder: (context, ref, _) {
              final lastOpened = ref.watch(lastOpenedProvider);
              return lastOpened.when(
                loading: () => const ListTile(
                  title: Text('Terakhir dibuka'),
                  subtitle: Text('Memuat waktu pembukaan sebelumnya...'),
                ),
                error: (error, stackTrace) => const ListTile(
                  title: Text('Terakhir dibuka'),
                  subtitle: Text('Waktu pembukaan sebelumnya tidak tersedia'),
                ),
                data: (value) => ListTile(
                  title: const Text('Terakhir dibuka'),
                  subtitle: Text(
                    value == null
                        ? 'Belum pernah dibuka'
                        : formatStoredDateTime(value) ?? value,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _GeminiApiKeySettings extends ConsumerStatefulWidget {
  const _GeminiApiKeySettings();

  @override
  ConsumerState<_GeminiApiKeySettings> createState() =>
      _GeminiApiKeySettingsState();
}

class _GeminiApiKeySettingsState extends ConsumerState<_GeminiApiKeySettings> {
  late final TextEditingController _controller;
  bool _hasApiKey = false;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _loadStatus();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadStatus() async {
    try {
      final configured = await ref.read(secureApiKeyStoreProvider).hasApiKey();
      if (!mounted) return;
      setState(() {
        _hasApiKey = configured;
        _isLoading = false;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _message = 'Status API key tidak dapat dimuat.';
      });
    }
  }

  Future<void> _saveApiKey() async {
    if (_controller.text.trim().isEmpty) {
      setState(() => _message = 'Isi API key sebelum menyimpan.');
      return;
    }
    setState(() {
      _isSaving = true;
      _message = null;
    });
    try {
      await ref.read(secureApiKeyStoreProvider).saveApiKey(_controller.text);
      _controller.clear();
      if (!mounted) return;
      setState(() {
        _hasApiKey = true;
        _isSaving = false;
        _message = null;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _message = 'API key tidak dapat disimpan. Coba lagi.';
      });
    }
  }

  Future<void> _deleteApiKey() async {
    setState(() {
      _isSaving = true;
      _message = null;
    });
    try {
      await ref.read(secureApiKeyStoreProvider).deleteApiKey();
      if (!mounted) return;
      setState(() {
        _hasApiKey = false;
        _isSaving = false;
        _message = 'API key dihapus.';
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _message = 'API key tidak dapat dihapus. Coba lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Gemini API key',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('gemini-api-key-field'),
              controller: _controller,
              obscureText: true,
              enableSuggestions: false,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Masukkan API key',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            if (_isLoading)
              const LinearProgressIndicator()
            else
              Text(
                _hasApiKey
                    ? 'API key tersimpan aman.'
                    : 'API key belum diatur.',
              ),
            if (_message case final message?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(message),
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(
                  onPressed: _isSaving ? null : _saveApiKey,
                  child: Text(_isSaving ? 'Menyimpan...' : 'Simpan'),
                ),
                if (_hasApiKey)
                  TextButton(
                    onPressed: _isSaving ? null : _deleteApiKey,
                    child: const Text('Hapus API key'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
