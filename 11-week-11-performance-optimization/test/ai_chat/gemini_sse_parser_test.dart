import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_optimization/features/ai_chat/data/gemini_sse_parser.dart';

void main() {
  test('parses text events split across network chunks', () async {
    final firstEvent = utf8.encode(
      ': keep-alive\r\n'
      'event: message\r\n'
      'data: ${jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': 'Halo 🌟 '},
              ],
            },
          },
        ],
      })}\r\n\r\n',
    );
    final secondEvent = utf8.encode(
      'data: ${jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': 'dunia.'},
              ],
            },
          },
        ],
      })}\r\n\r\ndata: [DONE]\r\n\r\n',
    );
    final chunks = [
      firstEvent.sublist(0, 37),
      firstEvent.sublist(37, firstEvent.length - 3),
      firstEvent.sublist(firstEvent.length - 3),
      secondEvent.sublist(0, 18),
      secondEvent.sublist(18),
    ];

    final parts = await const GeminiSseParser()
        .parse(Stream<List<int>>.fromIterable(chunks))
        .toList();

    expect(parts, ['Halo 🌟 ', 'dunia.']);
  });
}
