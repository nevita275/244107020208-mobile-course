import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week12_testing_qa/data/prefs.dart';
import 'package:week12_testing_qa/features/ai_chat/data/secure_api_key_store.dart';
import 'package:week12_testing_qa/features/ai_chat/presentation/providers/ai_chat_providers.dart';
import 'package:week12_testing_qa/pages/settings_page.dart';
import 'package:week12_testing_qa/providers/app_providers.dart';

class _FakePrefsRepository extends PrefsRepository {
  bool darkMode = false;
  String? lastOpened = '2026-10-01T12:00:00.000';

  @override
  Future<bool> getDarkMode() async => darkMode;

  @override
  Future<void> setDarkMode(bool value) async {
    darkMode = value;
  }

  @override
  Future<String?> getLastOpened() async => lastOpened;

  @override
  Future<void> markOpenedNow() async {}
}

class _FakeSecureApiKeyStore extends SecureApiKeyStore {
  _FakeSecureApiKeyStore();

  @override
  Future<String?> readApiKey() async => null;

  @override
  Future<bool> hasApiKey() async => false;

  @override
  Future<void> saveApiKey(String value) async {}

  @override
  Future<void> deleteApiKey() async {}
}

void main() {
  testWidgets('pengaturan menampilkan switch offline dan dapat diubah', (
    tester,
  ) async {
    final prefs = _FakePrefsRepository();
    final container = ProviderContainer(
      overrides: [
        prefsRepositoryProvider.overrideWithValue(prefs),
        secureApiKeyStoreProvider.overrideWithValue(_FakeSecureApiKeyStore()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Mode gelap'), findsOneWidget);
    expect(find.text('Simulasi offline'), findsOneWidget);
    expect(find.text('Gemini API key'), findsOneWidget);
    expect(container.read(forceOfflineProvider), isFalse);

    await tester.tap(find.widgetWithText(SwitchListTile, 'Simulasi offline'));
    await tester.pump();

    expect(container.read(forceOfflineProvider), isTrue);
  });

  testWidgets('input API key kosong menampilkan pesan validasi', (
    tester,
  ) async {
    final prefs = _FakePrefsRepository();
    final container = ProviderContainer(
      overrides: [
        prefsRepositoryProvider.overrideWithValue(prefs),
        secureApiKeyStoreProvider.overrideWithValue(_FakeSecureApiKeyStore()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Simpan'));
    await tester.pump();

    expect(find.text('Isi API key sebelum menyimpan.'), findsOneWidget);
  });
}
