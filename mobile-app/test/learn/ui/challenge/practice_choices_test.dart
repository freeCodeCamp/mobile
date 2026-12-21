import 'dart:async';
import 'dart:ui' as ui;

import 'package:audio_service/audio_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freecodecamp/auth/models/user_model.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/learn/controllers/scene_controller.dart';
import 'package:freecodecamp/learn/models/challenge_model.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/models/scene_assets_model.dart';
import 'package:freecodecamp/learn/services/success_sound_service.dart';
import 'package:freecodecamp/learn/ui/challenge/challenge_viewmodel.dart';
import 'package:freecodecamp/learn/ui/challenge/english_view.dart';
import 'package:freecodecamp/learn/ui/challenge/english_viewmodel.dart';
import 'package:freecodecamp/learn/ui/challenge/lesson_view.dart';
import 'package:freecodecamp/learn/ui/challenge/lesson_viewmodel.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/answer_feedback.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/parsed_html.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/questions.dart';
import 'package:freecodecamp/learn/ui/widgets/celebration_confetti.dart';
import 'package:freecodecamp/learn/ui/widgets/scene/scene_view.dart';
import 'package:freecodecamp/services/audio_service.dart';
import 'package:freecodecamp/services/auth_service.dart';
import 'package:go_router/go_router.dart' hide Block;

const _challenge = Challenge(
  id: 'practice',
  block: 'introductions',
  superBlock: 'a2-english-for-developers',
  title: 'Introduce yourself',
  dashedName: 'introduce-yourself',
  challengeType: 19,
  explanation: 'A greeting begins a conversation.',
  questions: [
    Question(
      text: 'Which word is a greeting?',
      answers: [
        Answer(answer: 'Hello'),
        Answer(
          answer: 'Goodbye',
          feedback: 'Goodbye ends a conversation instead of starting one.',
        ),
      ],
      solution: 1,
    ),
  ],
);
const _block = Block(
  superBlock: 'a2-english-for-developers',
  dashedName: 'introductions',
  name: 'Introductions',
  layout: BlockLayout.challengeDialogue,
  label: BlockLabel.practice,
  description: [],
  challenges: [
    ChallengeOrder(id: 'practice', title: 'Introduce yourself'),
    ChallengeOrder(id: 'next', title: 'Meet your teammates'),
  ],
);
const _assets = SceneAssets(
  backgrounds: 'https://example.test/backgrounds',
  characterAssets: {},
);
final _multipleQuestions = _challenge.copyWith(
  questions: [
    ..._challenge.questions,
    const Question(
      text: 'How do you finish a conversation?',
      answers: [
        Answer(answer: 'Hello', feedback: 'Hello starts a conversation.'),
        Answer(answer: 'Goodbye'),
      ],
      solution: 2,
    ),
  ],
);

final _typedChallenge = _challenge.copyWith(
  challengeType: 22,
  description: '<p>Say hello when meeting a new colleague.</p>',
  instructions: '<p>Complete the greeting with the word you heard.</p>',
  questions: [],
  fillInTheBlank: const FillInTheBlank(
    sentence: 'Say BLANK.',
    blanks: [Blank(answer: 'hello')],
  ),
);

class _SceneAudio extends BaseAudioHandler implements AudioPlayerHandler {
  final positions = StreamController<Duration>.broadcast();
  String? activeClip;
  int loads = 0;
  int plays = 0;
  int stops = 0;

  @override
  String? get curriculumClipId => activeClip;

  @override
  Stream<Duration> get positionStream => positions.stream;

  @override
  Duration get duration => const Duration(seconds: 4);

  @override
  Future<bool> loadCurriculumAudio(
    Uri source, {
    required String clipId,
    required String title,
    Duration start = Duration.zero,
    Duration? end,
  }) async {
    loads++;
    activeClip = clipId;
    return true;
  }

  @override
  Future<void> play() async {
    plays++;
    playbackState.add(
      PlaybackState(playing: true, processingState: AudioProcessingState.ready),
    );
  }

  @override
  Future<void> stop() async {
    stops++;
    activeClip = null;
    playbackState.add(PlaybackState());
  }

  Future<void> dispose() async {
    await positions.close();
    await playbackState.close();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SuccessSound implements SuccessSoundService {
  int plays = 0;

  @override
  Future<void> play() async {
    plays++;
  }

  @override
  Future<void> dispose() async {}
}

class _SignedOut extends AuthNotifier {
  @override
  Future<FccUserModel?> build() async => null;
}

class _Submit extends ChallengeSubmitNotifier {
  final responses = <bool>[];
  Completer<bool>? _pending;
  int _calls = 0;

  @override
  AsyncValue<void> build(String challengeId) => const AsyncData(null);

  @override
  Future<bool> submit(Challenge challenge, {String? solution}) async {
    _calls++;
    state = const AsyncLoading();
    final result =
        await (_pending?.future ??
            Future.value(responses.isEmpty ? true : responses.removeAt(0)));
    if (ref.mounted) {
      state = result
          ? const AsyncData(null)
          : AsyncError(StateError('Save failed'), StackTrace.current);
    }
    return result;
  }
}

class _Navigation extends NavigatorObserver {
  int arrivals = 0;
  int exits = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route.settings.name == 'next') arrivals++;
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route.settings.name == 'practice') exits++;
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute?.settings.name == 'next') arrivals++;
  }
}

typedef _Harness = ({
  ProviderContainer container,
  _Submit submit,
  _Navigation navigation,
  _SuccessSound sound,
});

Future<_Harness> _pump(
  WidgetTester tester, {
  Challenge challenge = _challenge,
  Block block = _block,
  _Submit? submit,
  _SceneAudio? audio,
  bool typed = false,
  bool reducedMotion = false,
  bool accessibleNavigation = false,
  bool fromBlock = false,
}) async {
  if (challenge.scene != null) {
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawColor(Colors.black, ui.BlendMode.src);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(1, 1);
    picture.dispose();
    PaintingBinding.instance.imageCache.putIfAbsent(
      CachedNetworkImageProvider(sceneBackgroundUrl(_assets, 'office')),
      () => OneFrameImageStreamCompleter(Future.value(ImageInfo(image: image))),
    );
  }
  final save = submit ?? _Submit();
  final navigation = _Navigation();
  final sound = _SuccessSound();
  final router = GoRouter(
    initialLocation: fromBlock ? '/' : '/practice',
    observers: [navigation],
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('Block list')),
      ),
      GoRoute(
        name: 'practice',
        path: '/practice',
        builder: (_, _) => typed
            ? EnglishView(challenge: challenge, block: block)
            : LessonView(challenge: challenge, block: block),
      ),
      GoRoute(
        name: 'next',
        path: '/learn/:superBlock/:block/:challengeId',
        builder: (_, _) => const Scaffold(body: Text('Next challenge arrived')),
      ),
    ],
  );
  final container = ProviderContainer(
    overrides: [
      authProvider.overrideWith(_SignedOut.new),
      successSoundServiceProvider.overrideWithValue(sound),
      if (audio != null) audioHandlerProvider.overrideWithValue(audio),
      if (challenge.scene != null)
        sceneAssetsProvider.overrideWith((ref) => Future.value(_assets)),
      challengeSubmitProvider(challenge.id).overrideWith(() => save),
    ],
  );
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    router.dispose();
    container.dispose();
    await audio?.dispose();
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  });
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: FccTheme.theme,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: reducedMotion,
            accessibleNavigation: accessibleNavigation,
          ),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (fromBlock) {
    unawaited(router.push<void>('/practice'));
    await tester.pumpAndSettle();
  }
  return (
    container: container,
    submit: save,
    navigation: navigation,
    sound: sound,
  );
}

Future<void> _openQuestions(WidgetTester tester) async {
  await tester.tap(find.text('Continue to questions'));
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, int index) async {
  final option = find
      .descendant(of: find.byType(Questions), matching: find.byType(InkWell))
      .at(index);
  await tester.ensureVisible(option);
  await tester.tap(option);
  await tester.pump();
}

Finder _successAction(String label) =>
    find.descendant(of: find.byType(Dialog), matching: find.text(label));

bool _hasLiveRegion(WidgetTester tester, Finder child) => tester
    .widgetList<Semantics>(
      find.ancestor(of: child, matching: find.byType(Semantics)),
    )
    .any((widget) => widget.properties.liveRegion == true);

void main() {
  testWidgets('wrong choices immediately explain the error and allow retry', (
    tester,
  ) async {
    final harness = await _pump(tester);
    expect(find.byType(Questions), findsOneWidget);
    expect(find.text('Continue to questions'), findsNothing);
    expect(find.text('Check answer'), findsNothing);

    await _choose(tester, 1);
    final questions = tester.widget<Questions>(find.byType(Questions));
    expect(questions.validated, isTrue);
    expect(questions.enabled, isTrue);
    final feedback = tester.widget<AnswerFeedback>(find.byType(AnswerFeedback));
    expect(feedback.correct, isFalse);
    expect(feedback.html, [
      'Goodbye ends a conversation instead of starting one.',
    ]);
    expect(_hasLiveRegion(tester, find.byType(AnswerFeedback)), isTrue);
    expect(find.byType(Dialog), findsNothing);
    expect(harness.sound.plays, 0);
    await tester.pump(const Duration(seconds: 4));
    expect(harness.submit._calls, 0);
    expect(harness.navigation.arrivals, 0);

    await _choose(tester, 0);
    await tester.pumpAndSettle();
    final popup = find.byType(Dialog);
    expect(popup, findsOneWidget);
    expect(_successAction('Correct!'), findsOneWidget);
    expect(
      tester
          .widget<CelebrationConfetti>(find.byType(CelebrationConfetti))
          .active,
      isTrue,
    );
    expect(harness.sound.plays, 1);
    expect(
      tester.getRect(popup),
      Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio),
    );
    await tester.pump(const Duration(seconds: 8));
    expect(popup, findsOneWidget);
    expect(harness.submit._calls, 0);
    expect(harness.navigation.arrivals, 0);
    await tester.tap(_successAction('Review explanation'));
    await tester.pumpAndSettle();
    expect(_successAction('Explanation'), findsOneWidget);
    expect(_successAction('Next lesson').hitTestable(), findsOneWidget);
    expect(harness.sound.plays, 1);
    expect(harness.submit._calls, 0);
  });

  testWidgets(
    'each correct choice waits for Next and only the final one saves',
    (tester) async {
      final harness = await _pump(tester, challenge: _multipleQuestions);
      final provider = lessonChallengeProvider(_multipleQuestions);
      final firstCallback = tester
          .widget<Questions>(find.byType(Questions))
          .onChanged;
      firstCallback(0, 0);
      firstCallback(0, 0);
      firstCallback(0, 1);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(harness.container.read(provider).selected, [0, null]);
      expect(harness.sound.plays, 1);
      expect(_successAction('Next question'), findsOneWidget);
      await tester.pump(const Duration(seconds: 8));
      expect(tester.widget<Questions>(find.byType(Questions)).currentIndex, 0);
      expect(harness.submit._calls, 0);
      final nextQuestion = tester
          .widget<FilledButton>(
            find.ancestor(
              of: _successAction('Next question'),
              matching: find.byType(FilledButton),
            ),
          )
          .onPressed!;
      nextQuestion();
      nextQuestion();
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(tester.widget<Questions>(find.byType(Questions)).currentIndex, 1);
      expect(harness.submit._calls, 0);

      final lastCallback = tester
          .widget<Questions>(find.byType(Questions))
          .onChanged;
      await _choose(tester, 1);
      lastCallback(1, 1);
      await tester.pumpAndSettle();
      expect(_successAction('Next lesson'), findsOneWidget);
      expect(harness.sound.plays, 2);
      await tester.pump(const Duration(seconds: 8));
      expect(harness.submit._calls, 0);
      expect(harness.navigation.arrivals, 0);
      final nextLesson = tester
          .widget<FilledButton>(
            find.ancestor(
              of: _successAction('Next lesson'),
              matching: find.byType(FilledButton),
            ),
          )
          .onPressed!;
      nextLesson();
      nextLesson();
      await tester.pumpAndSettle();
      expect(find.text('Next challenge arrived'), findsOneWidget);
      expect(harness.navigation.arrivals, 1);
      expect(harness.submit._calls, 1);
      await tester.pump(const Duration(seconds: 4));
      expect(harness.navigation.arrivals, 1);
    },
  );

  testWidgets('the last choice task returns to the block only after Next', (
    tester,
  ) async {
    final harness = await _pump(
      tester,
      block: _block.copyWith(challenges: [_block.challenges.first]),
      fromBlock: true,
    );
    await _choose(tester, 0);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(harness.submit._calls, 0);
    expect(harness.navigation.exits, 0);
    await tester.tap(_successAction('Next lesson'));
    await tester.pumpAndSettle();
    expect(find.text('Block list'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(harness.submit._calls, 1);
    expect(harness.navigation.exits, 1);
    expect(harness.navigation.arrivals, 0);
    await tester.pump(const Duration(seconds: 4));
    expect(harness.navigation.exits, 1);
  });

  testWidgets('choice save failures stay in the success page until retry', (
    tester,
  ) async {
    final submit = _Submit()..responses.addAll([false, true]);
    final harness = await _pump(tester, submit: submit);
    await _choose(tester, 0);
    await tester.pumpAndSettle();
    await tester.tap(_successAction('Next lesson'));
    await tester.pumpAndSettle();
    expect(_successAction('Your progress could not be saved.'), findsOneWidget);
    expect(harness.submit._calls, 1);
    expect(harness.sound.plays, 1);
    await tester.pump(const Duration(seconds: 4));
    expect(harness.navigation.arrivals, 0);
    expect(_successAction('Next lesson').hitTestable(), findsOneWidget);
    await tester.tap(_successAction('Next lesson'));
    await tester.pumpAndSettle();
    expect(harness.submit._calls, 2);
    expect(harness.navigation.arrivals, 1);
    expect(harness.sound.plays, 1);
  });

  testWidgets('Back dismisses choice success without saving or advancing', (
    tester,
  ) async {
    final harness = await _pump(tester);
    await _choose(tester, 0);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Continue'), findsOneWidget);
    await tester.pump(const Duration(seconds: 8));
    expect(harness.submit._calls, 0);
    expect(harness.navigation.arrivals, 0);
    expect(harness.sound.plays, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'dismissing choice success during save prevents late navigation',
    (tester) async {
      final result = Completer<bool>();
      final submit = _Submit().._pending = result;
      final harness = await _pump(tester, submit: submit);
      await _choose(tester, 0);
      await tester.pumpAndSettle();
      await tester.tap(_successAction('Next lesson'));
      await tester.pump();
      expect(submit._calls, 1);
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(Dialog), findsNothing);
      result.complete(true);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 4));
      expect(find.byType(Questions), findsOneWidget);
      expect(harness.navigation.arrivals, 0);
      expect(submit._calls, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('reopening solved choice success reuses its pending save', (
    tester,
  ) async {
    final result = Completer<bool>();
    final submit = _Submit().._pending = result;
    final harness = await _pump(tester, submit: submit);
    await _choose(tester, 0);
    await tester.pumpAndSettle();
    await tester.tap(_successAction('Next lesson'));
    await tester.pump();
    expect(submit._calls, 1);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(Dialog), findsOneWidget);
    expect(harness.sound.plays, 1);
    expect(
      find.descendant(
        of: find.byType(CelebrationConfetti),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
    final next = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(FilledButton),
    );
    expect(tester.widget<FilledButton>(next).onPressed, isNull);
    expect(submit._calls, 1);
    result.complete(true);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(harness.navigation.arrivals, 0);
    await tester.tap(_successAction('Next lesson'));
    await tester.pumpAndSettle();
    expect(submit._calls, 1);
    expect(harness.navigation.arrivals, 1);
  });

  testWidgets('disposing the choice screen prevents navigation after save', (
    tester,
  ) async {
    final result = Completer<bool>();
    final submit = _Submit().._pending = result;
    final harness = await _pump(tester, submit: submit);
    await _choose(tester, 0);
    await tester.pumpAndSettle();
    await tester.tap(_successAction('Next lesson'));
    await tester.pump();
    expect(submit._calls, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    result.complete(true);
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(harness.navigation.arrivals, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'reduced motion retains readable choice success without confetti',
    (tester) async {
      final harness = await _pump(tester, reducedMotion: true);
      await _choose(tester, 0);
      await tester.pumpAndSettle();
      expect(_successAction('Correct!'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(CelebrationConfetti),
          matching: find.byType(CustomPaint),
        ),
        findsNothing,
      );
      expect(
        tester
            .widgetList<Semantics>(
              find.ancestor(
                of: _successAction('Correct!'),
                matching: find.byType(Semantics),
              ),
            )
            .any(
              (widget) =>
                  widget.properties.namesRoute == true &&
                  widget.properties.header == true,
            ),
        isTrue,
      );
      expect(harness.submit._calls, 0);
      await tester.tap(_successAction('Next lesson'));
      await tester.pumpAndSettle();
      expect(harness.navigation.arrivals, 1);
    },
  );

  testWidgets(
    'accessible choice success waits indefinitely for explicit Next',
    (tester) async {
      final harness = await _pump(tester, accessibleNavigation: true);
      await _choose(tester, 0);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 30));
      expect(_successAction('Correct!'), findsOneWidget);
      expect(harness.submit._calls, 0);
      expect(harness.navigation.arrivals, 0);
      await tester.tap(_successAction('Next lesson'));
      await tester.pumpAndSettle();
      expect(harness.navigation.arrivals, 1);
    },
  );

  testWidgets('choice practice autoplays once and tabs preserve the scene', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(432, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final challenge = _challenge.copyWith(
      description:
          '<p>A greeting is a friendly way to start a conversation.</p>',
      instructions: '<p>Choose the greeting you heard.</p>',
      scene: const Scene(
        setup: SceneSetup(
          background: 'office',
          audio: AudioClip(filename: 'greeting.mp3', startTime: 0.25),
          characters: [],
        ),
        commands: [],
      ),
    );
    final audio = _SceneAudio();
    final harness = await _pump(tester, challenge: challenge, audio: audio);
    final tabs = find.byType(SegmentedButton<bool>);
    expect(tester.widget<SegmentedButton<bool>>(tabs).selected, {true});
    expect(find.byType(Questions), findsOneWidget);
    final description = find.byWidgetPredicate(
      (widget) => widget is ParsedHtml && widget.html == challenge.description,
    );
    final instructions = find.byWidgetPredicate(
      (widget) => widget is ParsedHtml && widget.html == challenge.instructions,
    );
    expect(description, findsNothing);
    expect(instructions, findsNothing);
    expect(find.byType(SceneView), findsOneWidget);
    final sceneState = tester.state(find.byType(SceneView));
    expect(audio.loads, 1);
    expect(audio.plays, 1);
    expect(find.byTooltip('Pause'), findsOneWidget);
    await _choose(tester, 1);
    await tester.pumpAndSettle();
    expect(
      harness.container.read(lessonChallengeProvider(challenge)).selected,
      [1],
    );
    await tester.tap(find.text('Explanation'));
    await tester.pumpAndSettle();
    expect(find.byType(Questions), findsNothing);
    expect(description, findsOneWidget);
    expect(instructions, findsOneWidget);
    expect(tester.state(find.byType(SceneView)), same(sceneState));
    expect(find.byTooltip('Pause'), findsOneWidget);
    expect(audio.loads, 1);
    expect(audio.plays, 1);
    expect(audio.stops, 0);
    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    final questions = tester.widget<Questions>(find.byType(Questions));
    expect(questions.selected, [1]);
    expect(questions.validated, isTrue);
    expect(tester.state(find.byType(SceneView)), same(sceneState));
    expect(find.byTooltip('Pause'), findsOneWidget);
    expect(audio.loads, 1);
    expect(audio.stops, 0);
    expect(harness.sound.plays, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'typed answers celebrate only after a correct manual check and wait for Next',
    (tester) async {
      final harness = await _pump(
        tester,
        challenge: _typedChallenge,
        typed: true,
      );
      final field = find.byType(TextField);
      final provider = englishChallengeProvider(_typedChallenge);
      final popup = find.byType(Dialog);
      await tester.enterText(field, 'goodbye');
      await tester.pump(const Duration(seconds: 4));
      expect(harness.container.read(provider).results, isNull);
      expect(find.text('Check answer'), findsOneWidget);
      expect(popup, findsNothing);
      expect(harness.sound.plays, 0);
      await tester.tap(find.text('Check answer'));
      await tester.pumpAndSettle();
      expect(harness.container.read(provider).results, [false]);
      expect(harness.sound.plays, 0);
      expect(popup, findsNothing);
      expect(find.byType(CelebrationConfetti), findsNothing);
      expect(
        tester.widget<AnswerFeedback>(find.byType(AnswerFeedback)).correct,
        isFalse,
      );

      await tester.enterText(field, 'hello');
      await tester.pump(const Duration(seconds: 4));
      expect(harness.container.read(provider).results, isNull);
      expect(popup, findsNothing);
      expect(harness.submit._calls, 0);
      expect(harness.sound.plays, 0);
      await tester.tap(find.text('Check answer'));
      await tester.pump();
      expect(harness.container.read(provider).allCorrect, isTrue);
      expect(harness.sound.plays, 1);
      expect(popup, findsOneWidget);
      expect(
        find.descendant(of: popup, matching: find.text('Correct!')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<CelebrationConfetti>(find.byType(CelebrationConfetti))
            .active,
        isTrue,
      );
      expect(
        find.descendant(of: popup, matching: find.text('Next lesson')),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(popup, findsOneWidget);
      final viewport =
          Offset.zero &
          (tester.view.physicalSize / tester.view.devicePixelRatio);
      expect(tester.getRect(popup), viewport);
      expect(tester.getRect(find.byType(CelebrationConfetti)), viewport);
      final next = find.descendant(
        of: popup,
        matching: find.byType(FilledButton),
      );
      expect(next.hitTestable(), findsOneWidget);
      expect(tester.getRect(next).bottom, lessThanOrEqualTo(viewport.bottom));
      expect(tester.getRect(next).bottom, greaterThan(viewport.bottom - 120));
      expect(find.text('Review explanation').hitTestable(), findsOneWidget);
      expect(harness.submit._calls, 0);
      expect(harness.navigation.arrivals, 0);

      final nextBounds = tester.getRect(next);
      final confettiState = tester.state(find.byType(CelebrationConfetti));
      await tester.tap(find.text('Review explanation'));
      await tester.pumpAndSettle();
      expect(popup, findsOneWidget);
      expect(tester.getRect(popup), viewport);
      expect(
        find.descendant(of: popup, matching: find.text('Explanation')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: popup, matching: find.text('Correct!')),
        findsNothing,
      );
      expect(
        find.descendant(of: popup, matching: find.text('You got it right.')),
        findsNothing,
      );
      for (final html in [
        _typedChallenge.description,
        _typedChallenge.instructions,
      ]) {
        expect(
          find.descendant(
            of: popup,
            matching: find.byWidgetPredicate(
              (widget) => widget is ParsedHtml && widget.html == html,
            ),
          ),
          findsOneWidget,
        );
      }
      expect(next.hitTestable(), findsOneWidget);
      expect(tester.getRect(next), nextBounds);
      expect(
        tester.state(find.byType(CelebrationConfetti)),
        same(confettiState),
      );
      expect(harness.container.read(provider).answers, ['hello']);
      expect(harness.container.read(provider).allCorrect, isTrue);
      expect(harness.submit._calls, 0);
      expect(harness.navigation.arrivals, 0);
      expect(harness.sound.plays, 1);

      await tester.tap(find.text('Back to result'));
      await tester.pumpAndSettle();
      expect(popup, findsOneWidget);
      expect(
        find.descendant(of: popup, matching: find.text('Correct!')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: popup, matching: find.text('Explanation')),
        findsNothing,
      );
      expect(tester.getRect(next), nextBounds);
      expect(
        tester.state(find.byType(CelebrationConfetti)),
        same(confettiState),
      );
      expect(harness.submit._calls, 0);
      expect(harness.navigation.arrivals, 0);
      expect(harness.sound.plays, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('typed success saves and advances once after Next lesson', (
    tester,
  ) async {
    final challenge = _typedChallenge.copyWith(description: '');
    final result = Completer<bool>();
    final submit = _Submit().._pending = result;
    final harness = await _pump(
      tester,
      challenge: challenge,
      typed: true,
      submit: submit,
    );
    await tester.enterText(find.byType(TextField), 'hello');
    await tester.pump();
    await tester.tap(find.text('Check answer'));
    await tester.pumpAndSettle();
    final popup = find.byType(Dialog);
    await tester.tap(find.text('Review explanation'));
    await tester.pumpAndSettle();
    expect(popup, findsOneWidget);
    expect(
      find.descendant(
        of: popup,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is ParsedHtml && widget.html == challenge.explanation,
        ),
      ),
      findsOneWidget,
    );
    final next = find.descendant(
      of: popup,
      matching: find.byType(FilledButton),
    );
    expect(harness.submit._calls, 0);
    expect(harness.sound.plays, 1);
    await tester.tap(next);
    await tester.pump();
    expect(popup, findsOneWidget);
    expect(harness.submit._calls, 1);
    expect(harness.navigation.arrivals, 0);
    expect(tester.widget<FilledButton>(next).onPressed, isNull);
    await tester.tap(next);
    await tester.pump();
    expect(harness.submit._calls, 1);

    result.complete(true);
    await tester.pumpAndSettle();
    expect(popup, findsNothing);
    expect(find.text('Next challenge arrived'), findsOneWidget);
    expect(harness.navigation.arrivals, 1);
    expect(harness.submit._calls, 1);
    expect(harness.sound.plays, 1);
    await tester.pump(const Duration(seconds: 4));
    expect(harness.navigation.arrivals, 1);
    expect(harness.submit._calls, 1);
    expect(harness.sound.plays, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('typed success keeps retry visible at the bottom of the page', (
    tester,
  ) async {
    final submit = _Submit()..responses.addAll([false, true]);
    final harness = await _pump(
      tester,
      challenge: _typedChallenge,
      typed: true,
      submit: submit,
    );
    await tester.enterText(find.byType(TextField), 'hello');
    await tester.pump();
    await tester.tap(find.text('Check answer'));
    await tester.pumpAndSettle();
    final popup = find.byType(Dialog);
    final next = find.descendant(
      of: popup,
      matching: find.byType(FilledButton),
    );
    final nextBeforeSave = tester.getRect(next);
    final screenHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(next.hitTestable(), findsOneWidget);
    expect(nextBeforeSave.bottom, lessThanOrEqualTo(screenHeight));
    expect(nextBeforeSave.bottom, greaterThan(screenHeight - 120));
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(popup, findsOneWidget);
    expect(
      find.descendant(
        of: popup,
        matching: find.text('Your progress could not be saved.'),
      ),
      findsOneWidget,
    );
    expect(harness.submit._calls, 1);
    expect(harness.sound.plays, 1);
    await tester.pump(const Duration(seconds: 4));
    expect(harness.navigation.arrivals, 0);

    expect(next.hitTestable(), findsOneWidget);
    expect(tester.getRect(next), nextBeforeSave);
    expect(find.text('Review explanation').hitTestable(), findsOneWidget);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(popup, findsNothing);
    expect(find.text('Next challenge arrived'), findsOneWidget);
    expect(harness.submit._calls, 2);
    expect(harness.sound.plays, 1);
    expect(harness.navigation.arrivals, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'the last typed task leaves the success page and returns to the block',
    (tester) async {
      final harness = await _pump(
        tester,
        challenge: _typedChallenge,
        block: _block.copyWith(challenges: [_block.challenges.first]),
        typed: true,
        fromBlock: true,
      );
      await tester.enterText(find.byType(TextField), 'hello');
      await tester.pump();
      await tester.tap(find.text('Check answer'));
      await tester.pumpAndSettle();
      final popup = find.byType(Dialog);
      expect(popup, findsOneWidget);
      expect(harness.submit._calls, 0);
      expect(harness.navigation.exits, 0);
      await tester.tap(
        find.descendant(of: popup, matching: find.text('Next lesson')),
      );
      await tester.pumpAndSettle();
      expect(popup, findsNothing);
      expect(find.text('Block list'), findsOneWidget);
      expect(harness.submit._calls, 1);
      expect(harness.navigation.exits, 1);
      expect(harness.navigation.arrivals, 0);
      await tester.pump(const Duration(seconds: 4));
      expect(harness.navigation.exits, 1);
      expect(harness.sound.plays, 1);
      expect(tester.takeException(), isNull);
    },
  );

  for (final label in [BlockLabel.quiz, BlockLabel.exam]) {
    testWidgets('$label choices keep manual checking', (tester) async {
      final harness = await _pump(tester, block: _block.copyWith(label: label));
      await _openQuestions(tester);
      await _choose(tester, 0);
      expect(
        tester.widget<Questions>(find.byType(Questions)).validated,
        isFalse,
      );
      expect(find.text('Check answer'), findsOneWidget);
      expect(
        harness.container.read(lessonChallengeProvider(_challenge)).checked,
        [false],
      );
      await tester.pump(const Duration(seconds: 4));
      expect(harness.submit._calls, 0);
      expect(harness.navigation.arrivals, 0);
    });
  }

  testWidgets('theory questions keep manual checking', (tester) async {
    final challenge = _challenge.copyWith(
      challengeType: 11,
      superBlock: 'full-stack-developer',
    );
    final harness = await _pump(
      tester,
      challenge: challenge,
      block: _block.copyWith(superBlock: challenge.superBlock),
    );
    await _openQuestions(tester);
    await _choose(tester, 0);
    expect(tester.widget<Questions>(find.byType(Questions)).validated, isFalse);
    expect(find.text('Check answer'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(harness.submit._calls, 0);
    expect(harness.navigation.arrivals, 0);
  });
}
