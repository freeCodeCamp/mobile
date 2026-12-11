import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Green comes only from FccDesignColors tokens; the primary colour is neutral.
void main() {
  final usesPrimary = RegExp(r'\b(colorScheme|colors)\s*\.\s*primary\b');
  final greenLiteral = RegExp(
    r'0x[fF]{2}(79D96F|7FE075|163418|006400)\b',
    caseSensitive: false,
  );

  test('no screen uses the primary colour or a raw green', () {
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      final path = file.path;
      if (file is! File ||
          !path.endsWith('.dart') ||
          path.endsWith('.g.dart') ||
          path.endsWith('.freezed.dart') ||
          path.endsWith('fcc_theme.dart')) {
        continue;
      }
      final source = file.readAsStringSync();
      for (final pattern in [usesPrimary, greenLiteral]) {
        for (final match in pattern.allMatches(source)) {
          final line = '\n'.allMatches(source.substring(0, match.start)).length;
          offenders.add('$path:${line + 1}: ${match.group(0)}');
        }
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'Use a semantic FccDesignColors token (nav, heroAccent, current, '
          'progress, success, selection) instead.',
    );
  });
}
