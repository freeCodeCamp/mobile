import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freecodecamp/auth/models/user_model.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/learn/models/challenge_file_model.dart';
import 'package:freecodecamp/learn/models/challenge_model.dart';
import 'package:freecodecamp/learn/services/test_runner_service.dart';
import 'package:freecodecamp/learn/ui/editor_challenge/editor_challenge_view.dart';
import 'package:freecodecamp/learn/ui/editor_challenge/editor_challenge_viewmodel.dart';
import 'package:freecodecamp/services/auth_service.dart';
import 'package:phone_ide/highlighting/textmate_highlighter_registry.dart';
import 'package:phone_ide/phone_ide.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _challenge = Challenge(
  id: 'editor-history',
  block: 'test-block',
  superBlock: 'test-course',
  title: 'Step 1',
  dashedName: 'editor-history',
  challengeType: 27,
  challengeFiles: [
    ChallengeFile(ext: Ext.py, name: 'main', contents: '', fileKey: 'mainpy'),
  ],
);

class _TestAuth extends AuthNotifier {
  @override
  Future<FccUserModel?> build() async => null;
}

class _TestEditor extends EditorChallengeNotifier {
  @override
  EditorChallengeState build(Challenge challenge) =>
      EditorChallengeState(file: challenge.challengeFiles.first);

  @override
  Future<void> codeChanged(ChallengeFile file, String text) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => TextMateHighlighterRegistry.instance.initialize());
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final language in [Ext.py, Ext.js]) {
    final challenge = _challenge.copyWith(
      challengeType: language == Ext.py ? 27 : 28,
      challengeFiles: [
        _challenge.challengeFiles.single.copyWith(ext: language),
      ],
    );
    final worker = workerTypeOf(challenge.challengeType);
    testWidgets('${language.name} toolbar and keyboard share undo and redo', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authProvider.overrideWith(_TestAuth.new),
            editorChallengeProvider(challenge).overrideWith(_TestEditor.new),
            learnTestRunnerServiceProvider(
              worker,
            ).overrideWith((ref) async => LearnTestRunnerService(worker)),
          ],
          child: MaterialApp(
            theme: FccTheme.theme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(viewInsets: const EdgeInsets.only(bottom: 100)),
              child: child!,
            ),
            home: EditorChallengeView(challenge: challenge),
          ),
        ),
      );
      final field = find.byType(TextField);
      for (var frame = 0; frame < 100; frame++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump();
        if (field.evaluate().isNotEmpty) break;
      }
      expect(field, findsOneWidget);
      final editor = tester.widget<Editor>(find.byType(Editor));
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await editor.onTextChange.close();
        await editor.textfieldData.close();
        await editor.editableRegion.close();
      });
      await tester.showKeyboard(field);
      await tester.pump(const Duration(seconds: 1));
      await tester.enterText(field, 'value');
      await tester.pump(const Duration(seconds: 1));
      final controller = tester.widget<TextField>(field).controller!;

      await tester.tap(find.byTooltip('Undo'));
      await tester.pump();
      expect(controller.text, '');

      await _historyShortcut(tester, redo: true);
      expect(controller.text, 'value');

      await _historyShortcut(tester);
      expect(controller.text, '');

      await tester.tap(find.byTooltip('Redo'));
      await tester.pump();
      expect(controller.text, 'value');
    });
  }
}

Future<void> _historyShortcut(WidgetTester tester, {bool redo = false}) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  if (redo) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
  if (redo) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pump();
}
