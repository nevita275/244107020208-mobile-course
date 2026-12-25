import 'dart:convert';

class GeminiSseParser {
  const GeminiSseParser();

  Stream<String> parse(Stream<List<int>> responseStream) async* {
    final lines = responseStream
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter());
    await for (final line in lines) {
      if (!line.startsWith('data:')) continue;

      final payload = line.substring('data:'.length).trim();
      if (payload.isEmpty || payload == '[DONE]') continue;

      final decoded = jsonDecode(payload);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Format respons Gemini tidak valid.');
      }

      final candidates = decoded['candidates'];
      if (candidates is! List) continue;
      for (final candidate in candidates) {
        if (candidate is! Map<String, dynamic>) continue;
        final content = candidate['content'];
        if (content is! Map<String, dynamic>) continue;
        final parts = content['parts'];
        if (parts is! List) continue;
        for (final part in parts) {
          if (part is Map<String, dynamic> && part['text'] is String) {
            yield part['text'] as String;
          }
        }
      }
    }
  }
}
