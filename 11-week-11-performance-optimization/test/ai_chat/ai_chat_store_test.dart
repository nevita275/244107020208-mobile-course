import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_optimization/features/ai_chat/data/ai_chat_store.dart';

import 'support/ai_chat_test_fakes.dart';

void main() {
  test('daily request limit resets on the next local date', () async {
    final database = await openAiMemoryDatabase();
    addTearDown(database.close);
    final store = AiChatStore(openDb: () async => database);
    final today = DateTime(2026, 12, 25);

    for (var request = 0; request < maxAiRequestsPerDay; request++) {
      expect(await store.tryConsumeDailyRequest(now: today), isTrue);
    }

    expect(await store.tryConsumeDailyRequest(now: today), isFalse);
    expect(
      await store.tryConsumeDailyRequest(
        now: today.add(const Duration(days: 1)),
      ),
      isTrue,
    );
  });
}
