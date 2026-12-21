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
import 'package:freecodecamp/learn/ui/challenge/english_view.dart';
import 'package:freecodecamp/learn/ui/challenge/english_viewmodel.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/challenge_layout.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/parsed_html.dart';
import 'package:freecodecamp/learn/ui/scene_fullscreen/scene_fullscreen_view.dart';
import 'package:freecodecamp/learn/ui/widgets/scene/scene_controls.dart';
import 'package:freecodecamp/learn/ui/widgets/scene/scene_view.dart';
import 'package:freecodecamp/services/audio_service.dart';
import 'package:freecodecamp/services/auth_service.dart';
import 'package:go_router/go_router.dart' hide Block;

const _title = 'Introduce yourself';
const _assets = SceneAssets(
  backgrounds: 'https://example.test/backgrounds',
  characterAssets: {},
);
const _scene = Scene(
  setup: SceneSetup(
    background: 'office',
    audio: AudioClip(
      filename: 'introduction.mp3',
      startTime: 0.25,
      startTimestamp: 4.5,
      finishTimestamp: 8.75,
    ),
    characters: [],
  ),
  commands: [],
);
const _challenge = Challenge(
  id: 'english-audio',
  block: 'introductions',
  superBlock: 'english',
  title: _title,
  dashedName: 'introduce-yourself',
  challengeType: 22,
  description: '<p>Use a greeting when you meet a new colleague.</p>',
  instructions: '<p>Complete the greeting you hear in the scene.</p>',
  scene: _scene,
  fillInTheBlank: FillInTheBlank(
    sentence: 'Say BLANK.',
    blanks: [Blank(answer: 'hello')],
  ),
);
const _block = Block(
  superBlock: 'english',
  dashedName: 'introductions',
  name: 'Introductions',
  layout: BlockLayout.challengeDialogue,
  label: BlockLabel.practice,
  description: [],
  challenges: [ChallengeOrder(id: 'english-audio', title: _title)],
);

typedef _Load = ({
  Uri source,
  String clipId,
  String title,
  Duration start,
  Duration? end,
});

class _Audio extends BaseAudioHandler implements AudioPlayerHandler {
  final positions = StreamController<Duration>.broadcast();
  final loads = <_Load>[];
  final seeks = <Duration>[];
  Completer<bool>? pendingLoad;
  bool loadSucceeds = true;
  bool playFails = false;
  String? activeClip;
  int plays = 0;
  int pauses = 0;
  int stops = 0;

  @override
  String? get curriculumClipId => activeClip;

  @override
  Stream<Duration> get positionStream => positions.stream;

  @override
  Duration get duration => const Duration(milliseconds: 4250);

  @override
  Future<bool> loadCurriculumAudio(
    Uri source, {
    required String clipId,
    required String title,
    Duration start = Duration.zero,
    Duration? end,
  }) async {
    loads.add((
      source: source,
      clipId: clipId,
      title: title,
      start: start,
      end: end,
    ));
    activeClip = clipId;
    final loaded = await (pendingLoad?.future ?? Future.value(loadSucceeds));
    if (!loaded) activeClip = null;
    return loaded;
  }

  void emit({bool playing = false, bool completed = false}) {
    playbackState.add(
      PlaybackState(
        playing: playing,
        processingState: completed
            ? AudioProcessingState.completed
            : AudioProcessingState.ready,
      ),
    );
  }

  @override
  Future<void> play() async {
    plays++;
    if (playFails) throw StateError('Playback failed');
    emit(playing: true);
  }

  @override
  Future<void> pause() async {
    pauses++;
    emit();
  }

  @override
  Future<void> seek(Duration position) async {
    seeks.add(position);
    emit();
  }

  @override
  Future<void> stop() async {
    stops++;
    activeClip = null;
    emit();
  }

  Future<void> dispose() async {
    await positions.close();
    await playbackState.close();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SuccessSound implements SuccessSoundService {
  @override
  Future<void> play() async {}

  @override
  Future<void> dispose() async {}
}

class _SignedOut extends AuthNotifier {
  @override
  Future<FccUserModel?> build() async => null;
}

Future<GoRouter> _pump(
  WidgetTester tester,
  _Audio audio, {
  bool exerciseScreen = false,
  Challenge challenge = _challenge,
  Future<SceneAssets>? assets,
}) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawColor(Colors.black, ui.BlendMode.src);
  final picture = recorder.endRecording();
  final image = picture.toImageSync(1, 1);
  picture.dispose();
  PaintingBinding.instance.imageCache.putIfAbsent(
    CachedNetworkImageProvider(sceneBackgroundUrl(_assets, 'office')),
    () => OneFrameImageStreamCompleter(Future.value(ImageInfo(image: image))),
  );
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => exerciseScreen
            ? EnglishView(challenge: challenge, block: _block)
            : const Scaffold(
                body: SceneControls(scene: _scene, title: _title),
              ),
      ),
      GoRoute(
        path: '/learn/scene-fullscreen',
        builder: (_, state) {
          final scene = state.extra! as (Scene, String);
          return SceneFullscreenView(scene: scene.$1, title: scene.$2);
        },
      ),
      GoRoute(
        path: '/covered',
        builder: (_, _) => const Scaffold(body: Text('Another page')),
      ),
    ],
  );
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    router.dispose();
    await audio.dispose();
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        audioHandlerProvider.overrideWithValue(audio),
        successSoundServiceProvider.overrideWithValue(_SuccessSound()),
        authProvider.overrideWith(_SignedOut.new),
        sceneAssetsProvider.overrideWith(
          (ref) => assets ?? Future.value(_assets),
        ),
      ],
      child: MaterialApp.router(theme: FccTheme.theme, routerConfig: router),
    ),
  );
  await tester.pump();
  return router;
}

Future<void> _play(WidgetTester tester, [String label = 'Play']) async {
  await tester.tap(find.byTooltip(label));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));
  await tester.pump();
}

void main() {
  testWidgets(
    'loads the scene clip, pauses, resumes and replays after completion',
    (tester) async {
      final audio = _Audio();
      await _pump(tester, audio);
      expect(audio.loads, isEmpty);

      await _play(tester);
      expect(audio.loads, [
        (
          source: Uri.parse(
            'https://cdn.freecodecamp.org/curriculum/english/animation-assets/sounds/introduction.mp3',
          ),
          clipId: 'introduction.mp3-4.5-8.75',
          title: _title,
          start: const Duration(milliseconds: 4500),
          end: const Duration(milliseconds: 8750),
        ),
      ]);
      expect(audio.plays, 1);
      expect(find.byTooltip('Pause'), findsOneWidget);

      await tester.tap(find.byTooltip('Pause'));
      await tester.pump();
      expect(audio.pauses, 1);
      expect(find.byTooltip('Play'), findsOneWidget);
      await _play(tester);
      expect(audio.plays, 2);
      expect(audio.loads, hasLength(1));
      expect(audio.seeks, isEmpty);

      audio.emit(playing: true, completed: true);
      await tester.pump();
      await tester.pump();
      expect(find.byTooltip('Replay'), findsOneWidget);
      await _play(tester, 'Replay');
      expect(audio.seeks, [Duration.zero]);
      expect(audio.loads, hasLength(1));
      expect(audio.plays, 3);
      expect(find.byTooltip('Pause'), findsOneWidget);
    },
  );

  testWidgets('disables repeated playback requests while loading', (
    tester,
  ) async {
    final audio = _Audio()..pendingLoad = Completer<bool>();
    await _pump(tester, audio);
    await tester.tap(find.byTooltip('Play'));
    await tester.pump();
    expect(find.byTooltip('Loading dialogue'), findsOneWidget);
    expect(audio.plays, 0);
    await tester.tap(find.byTooltip('Loading dialogue'));
    await tester.pump();
    expect(audio.loads, hasLength(1));
    audio.pendingLoad!.complete(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    expect(audio.plays, 1);
    expect(find.byTooltip('Pause'), findsOneWidget);
  });

  testWidgets('shows a load failure and retries the same clip', (tester) async {
    final audio = _Audio()..loadSucceeds = false;
    await _pump(tester, audio);
    await _play(tester);
    expect(audio.plays, 0);
    expect(
      find.textContaining('Could not load this dialogue.'),
      findsOneWidget,
    );
    expect(find.byTooltip('Retry dialogue'), findsOneWidget);

    audio.loadSucceeds = true;
    await _play(tester, 'Retry dialogue');
    expect(audio.loads, hasLength(2));
    expect(audio.loads.last, audio.loads.first);
    expect(audio.plays, 1);
    expect(find.textContaining('Could not load this dialogue.'), findsNothing);
    expect(find.byTooltip('Pause'), findsOneWidget);
  });

  testWidgets('shows playback errors and allows retry without reloading', (
    tester,
  ) async {
    final audio = _Audio()..playFails = true;
    await _pump(tester, audio);
    await _play(tester);
    expect(
      find.textContaining('Could not play this dialogue.'),
      findsOneWidget,
    );
    expect(find.byTooltip('Retry dialogue'), findsOneWidget);
    audio.playFails = false;
    await _play(tester, 'Retry dialogue');
    expect(audio.loads, hasLength(1));
    expect(audio.plays, 2);
    expect(find.byTooltip('Pause'), findsOneWidget);
  });

  testWidgets('stops owned audio and removes position listeners on disposal', (
    tester,
  ) async {
    final audio = _Audio();
    await _pump(tester, audio);
    await _play(tester);
    expect(audio.positions.hasListener, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(audio.stops, 1);
    expect(audio.positions.hasListener, isFalse);
    audio.emit(playing: true);
    audio.positions.add(const Duration(seconds: 1));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'does not pause or stop another source when this scene is inactive',
    (tester) async {
      final audio = _Audio()..activeClip = 'another-scene';
      audio.emit(playing: true);
      await _pump(tester, audio);
      expect(find.byTooltip('Play'), findsOneWidget);
      expect(find.byTooltip('Pause'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(audio.stops, 0);
      expect(audio.pauses, 0);
      expect(audio.activeClip, 'another-scene');
    },
  );

  testWidgets(
    'leaving during a pending load never starts playback afterwards',
    (tester) async {
      final audio = _Audio()..pendingLoad = Completer<bool>();
      await _pump(tester, audio);
      await tester.tap(find.byTooltip('Play'));
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      audio.pendingLoad!.complete(true);
      await tester.pump(const Duration(seconds: 1));
      expect(audio.plays, 0);
      expect(audio.stops, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'autoplays practice once and preserves playback and grading across tabs',
    (tester) async {
      tester.view.physicalSize = const Size(432, 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final audio = _Audio();
      await _pump(tester, audio, exerciseScreen: true);
      final tabs = find.byType(SegmentedButton<bool>);
      final field = find.byType(TextField);
      final description = find.byWidgetPredicate(
        (widget) =>
            widget is ParsedHtml && widget.html == _challenge.description,
      );
      final instructions = find.byWidgetPredicate(
        (widget) =>
            widget is ParsedHtml && widget.html == _challenge.instructions,
      );
      expect(find.byType(SceneView), findsOneWidget);
      expect(tester.widget<SegmentedButton<bool>>(tabs).selected, {true});
      expect(field, findsOneWidget);
      expect(description, findsNothing);
      expect(instructions, findsNothing);
      expect(find.text('Start practice'), findsNothing);
      expect(find.text('Check answer'), findsOneWidget);
      expect(
        tester.getBottomLeft(find.byType(SceneView)).dy,
        lessThanOrEqualTo(tester.getTopLeft(tabs).dy),
      );
      expect(
        tester.getBottomLeft(tabs).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.text('Fill in the blank')).dy),
      );

      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump();
      expect(audio.loads, hasLength(1));
      expect(audio.plays, 1);
      expect(find.byTooltip('Pause'), findsOneWidget);
      await tester.tap(find.text('Explanation'));
      await tester.pumpAndSettle();
      expect(tester.widget<SegmentedButton<bool>>(tabs).selected, {false});
      expect(field, findsNothing);
      expect(description, findsOneWidget);
      expect(instructions, findsOneWidget);
      expect(find.text('Start practice'), findsOneWidget);
      expect(find.text('Check answer'), findsNothing);
      expect(
        tester.getBottomLeft(tabs).dy,
        lessThanOrEqualTo(tester.getTopLeft(description).dy),
      );
      await tester.tap(find.text('Practice'));
      await tester.pumpAndSettle();
      expect(tester.widget<SegmentedButton<bool>>(tabs).selected, {true});
      expect(find.byType(SceneView), findsOneWidget);
      expect(find.byTooltip('Pause'), findsOneWidget);
      expect(description, findsNothing);
      expect(instructions, findsNothing);
      expect(find.text('Start practice'), findsNothing);
      expect(find.text('Fill in the blank'), findsOneWidget);
      final check = find.widgetWithText(FilledButton, 'Check answer');
      expect(tester.widget<FilledButton>(check).onPressed, isNull);
      expect(field.hitTestable(), findsOneWidget);
      await tester.enterText(field, 'hi');
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(tester.element(field));
      final provider = englishChallengeProvider(_challenge);
      expect(container.read(provider).answers, ['hi']);
      expect(container.read(provider).canCheck, isTrue);
      expect(container.read(provider).results, isNull);
      expect(container.read(provider).allCorrect, isFalse);
      await tester.tap(check);
      await tester.pumpAndSettle();
      final graded = container.read(provider);
      expect(graded.results, [false]);
      expect(find.text('Check again'), findsOneWidget);

      await tester.showKeyboard(field);
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.tap(find.text('Explanation'));
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isFalse);
      expect(field, findsNothing);
      expect(description, findsOneWidget);
      expect(instructions, findsOneWidget);
      expect(find.text('Check again'), findsNothing);
      expect(find.byTooltip('Pause'), findsOneWidget);
      expect(container.read(provider), graded.copyWith(exercise: false));
      expect(audio.stops, 0);
      expect(audio.pauses, 0);
      expect(audio.loads, hasLength(1));

      await tester.tap(find.text('Start practice'));
      await tester.pumpAndSettle();
      expect(tester.widget<SegmentedButton<bool>>(tabs).selected, {true});
      expect(tester.widget<TextField>(field).controller!.text, 'hi');
      expect(container.read(provider), graded);
      expect(find.text('Check again'), findsOneWidget);
      expect(find.byTooltip('Pause'), findsOneWidget);
      await tester.tap(find.byTooltip('Pause'));
      await tester.pump();
      expect(audio.loads.single.clipId, _scene.setup.audio.id);
      expect(audio.pauses, 1);
      await tester.tap(find.byTooltip('Fullscreen'));
      await tester.pumpAndSettle();
      expect(find.byType(SceneFullscreenView), findsOneWidget);
      expect(find.byTooltip('Play'), findsOneWidget);
      await tester.tap(find.byTooltip('Exit fullscreen'));
      await tester.pumpAndSettle();
      tester.element(find.byType(SceneView)).markNeedsBuild();
      await tester.pumpAndSettle();
      expect(find.byTooltip('Play'), findsOneWidget);
      expect(audio.loads, hasLength(1));
      expect(audio.plays, 1);
      expect(audio.pauses, 1);
      expect(audio.stops, 0);

      await tester.enterText(field, 'hello');
      await tester.pumpAndSettle();
      expect(container.read(provider).answers, ['hello']);
      expect(container.read(provider).results, isNull);
      expect(container.read(provider).allCorrect, isFalse);
      expect(find.text('Check answer'), findsOneWidget);
      expect(find.text('Next lesson'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a failed autoplay waits for an explicit retry', (tester) async {
    tester.view.physicalSize = const Size(432, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final audio = _Audio()..loadSucceeds = false;
    await _pump(tester, audio, exerciseScreen: true);
    await tester.pumpAndSettle();
    expect(audio.loads, hasLength(1));
    expect(audio.plays, 0);
    expect(find.byTooltip('Retry dialogue'), findsOneWidget);
    expect(
      find.textContaining('Could not load this dialogue.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Explanation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    expect(audio.loads, hasLength(1));
    audio.loadSucceeds = true;
    await tester.tap(find.byTooltip('Retry dialogue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    expect(audio.loads, hasLength(2));
    expect(audio.plays, 1);
    expect(find.byTooltip('Pause'), findsOneWidget);
    expect(find.textContaining('Could not load this dialogue.'), findsNothing);
  });

  testWidgets('leaving during automatic loading prevents late playback', (
    tester,
  ) async {
    final audio = _Audio()..pendingLoad = Completer<bool>();
    await _pump(tester, audio, exerciseScreen: true);
    await tester.pump();
    expect(audio.loads, hasLength(1));
    expect(audio.plays, 0);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    audio.pendingLoad!.complete(true);
    await tester.pump(const Duration(seconds: 1));
    expect(audio.plays, 0);
    expect(audio.stops, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('covering a lesson during automatic loading prevents playback', (
    tester,
  ) async {
    final audio = _Audio()..pendingLoad = Completer<bool>();
    final router = await _pump(tester, audio, exerciseScreen: true);
    await tester.pump();
    expect(audio.loads, hasLength(1));
    unawaited(router.push<void>('/covered'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Another page'), findsOneWidget);
    audio.pendingLoad!.complete(true);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(audio.plays, 0);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Play'), findsOneWidget);
    expect(audio.loads, hasLength(1));
    expect(audio.plays, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('late scene assets do not restart audio paused by the user', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(432, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final assets = Completer<SceneAssets>();
    final audio = _Audio();
    await _pump(tester, audio, exerciseScreen: true, assets: assets.future);
    expect(audio.loads, isEmpty);
    expect(audio.plays, 0);
    await tester.tap(find.byTooltip('Play'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    expect(audio.plays, 1);
    expect(audio.pauses, 1);
    assets.complete(_assets);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Play'), findsOneWidget);
    expect(audio.loads, hasLength(1));
    expect(audio.plays, 1);
    expect(audio.pauses, 1);
  });

  testWidgets('pausing a pending autoplay cancels it and permits manual play', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(432, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final audio = _Audio()..pendingLoad = Completer<bool>();
    await _pump(tester, audio, exerciseScreen: true);
    await tester.pump();
    expect(audio.loads, hasLength(1));
    expect(audio.plays, 0);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SceneView)),
    );
    await container.read(sceneProvider(_scene, _title).notifier).pause();
    await tester.pump();
    audio.pendingLoad!.complete(true);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(audio.plays, 0);
    expect(find.byTooltip('Play'), findsOneWidget);
    await tester.tap(find.byTooltip('Play'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    expect(audio.plays, 1);
    expect(find.byTooltip('Pause'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('disposing an old lesson cannot stop a reused clip in the next', (
    tester,
  ) async {
    final audio = _Audio();
    final container = ProviderContainer(
      overrides: [audioHandlerProvider.overrideWithValue(audio)],
    );
    addTearDown(() async {
      container.dispose();
      await audio.dispose();
    });
    final outgoingProvider = sceneProvider(_scene, 'First lesson');
    final incomingProvider = sceneProvider(_scene, 'Second lesson');
    final outgoing = container.listen(outgoingProvider, (_, _) {});
    final first = container.read(outgoingProvider.notifier);
    unawaited(first.autoplay(canPlay: () => true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    expect(audio.plays, 1);

    final incoming = container.listen(incomingProvider, (_, _) {});
    unawaited(
      container.read(incomingProvider.notifier).autoplay(canPlay: () => true),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    expect(audio.loads.map((load) => load.title), [
      'First lesson',
      'Second lesson',
    ]);
    expect(audio.plays, 2);
    expect(container.read(outgoingProvider).isActive, isFalse);
    expect(container.read(incomingProvider).isActive, isTrue);
    await first.pause();
    expect(audio.pauses, 0);
    outgoing.close();
    await tester.pump(Duration.zero);
    expect(container.exists(outgoingProvider), isFalse);
    expect(audio.stops, 0);
    expect(audio.playbackState.value.playing, isTrue);
    expect(container.read(incomingProvider).isActive, isTrue);
    incoming.close();
    await tester.pump(Duration.zero);
    expect(audio.stops, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps challenges without a scene on one page', (tester) async {
    final challenge = _challenge.copyWith(scene: null);
    await _pump(tester, _Audio(), exerciseScreen: true, challenge: challenge);
    expect(find.byType(SceneView), findsNothing);
    expect(find.byType(SegmentedButton<bool>), findsNothing);
    expect(find.byType(TextField), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ParsedHtml && widget.html == challenge.description,
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ParsedHtml && widget.html == challenge.instructions,
      ),
      findsOneWidget,
    );
    expect(find.text('Start practice'), findsNothing);
    expect(find.text('Check answer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'keeps practice above the keyboard and below pinned tabs on a narrow phone',
    (tester) async {
      tester.view.physicalSize = const Size(320, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      final challenge = _challenge.copyWith(
        description: List.filled(
          6,
          '<p>A greeting helps you introduce yourself to a new colleague. '
          'Listen to the scene and notice how the speakers greet each other.</p>',
        ).join(),
        fillInTheBlank: const FillInTheBlank(
          sentence:
              'Welcome to work.\n'
              'Say BLANK.',
          blanks: [Blank(answer: 'hello')],
        ),
      );
      final audio = _Audio();
      await _pump(tester, audio, exerciseScreen: true, challenge: challenge);
      final tabs = find.byType(SegmentedButton<bool>);
      final tabHeader = find
          .ancestor(of: tabs, matching: find.byType(Material))
          .first;
      final field = find.byType(TextField);
      final heading = find.text('Fill in the blank');
      final check = find.widgetWithText(FilledButton, 'Check answer');
      final sentenceWords = find.descendant(
        of: find.byType(Wrap),
        matching: find.byType(Text),
      );
      final description = find.byWidgetPredicate(
        (widget) =>
            widget is ParsedHtml && widget.html == challenge.description,
      );
      expect(tester.widget<SegmentedButton<bool>>(tabs).selected, {true});
      expect(description, findsNothing);
      expect(field.hitTestable(), findsOneWidget);
      await tester.enterText(field, 'hi');
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(tester.element(field));
      final provider = englishChallengeProvider(challenge);
      expect(container.read(provider).results, isNull);
      expect(container.read(provider).canCheck, isTrue);
      expect(tester.widget<FilledButton>(check).onPressed, isNotNull);

      void expectAnswerVisible(double keyboardHeight, {List<bool>? results}) {
        final currentCheck = find.widgetWithText(
          FilledButton,
          results == null ? 'Check answer' : 'Check again',
        );
        final appBarBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
        final tabsRect = tester.getRect(tabHeader);
        final footerTop = tester.getTopLeft(find.byType(ChallengeFooter)).dy;
        final keyboardTop = 780 - keyboardHeight;
        expect(tabsRect.top, greaterThanOrEqualTo(appBarBottom - 1));
        expect(find.text('Explanation').hitTestable(), findsOneWidget);
        expect(find.text('Practice').hitTestable(), findsOneWidget);
        final answerParts = [heading, field];
        for (var index = 0; index < sentenceWords.evaluate().length; index++) {
          answerParts.add(sentenceWords.at(index));
        }
        expect(sentenceWords.evaluate().length, greaterThan(5));
        for (final part in answerParts) {
          final rect = tester.getRect(part);
          expect(rect.top, greaterThanOrEqualTo(tabsRect.bottom - 1));
          expect(rect.bottom, lessThanOrEqualTo(footerTop + 1));
        }
        expect(
          tester.getBottomLeft(currentCheck).dy,
          lessThanOrEqualTo(keyboardTop),
        );
        expect(
          tester.getBottomLeft(currentCheck).dy,
          greaterThanOrEqualTo(keyboardTop - 20),
        );
        expect(tester.widget<TextField>(field).controller!.text, 'hi');
        expect(container.read(provider).results, results);
        expect(tester.takeException(), isNull);
      }

      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expectAnswerVisible(300);
      tester.view.viewInsets = const FakeViewPadding(bottom: 360);
      await tester.pumpAndSettle();
      expectAnswerVisible(360);

      // When the whole prompt cannot fit, keep the focused blank usable.
      tester.view.viewInsets = const FakeViewPadding(bottom: 480);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(tabHeader).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(find.byType(AppBar)).dy),
      );
      expect(
        tester.getTopLeft(field).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(tabHeader).dy),
      );
      expect(
        tester.getBottomLeft(field).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(ChallengeFooter)).dy),
      );
      expect(tester.getBottomLeft(check).dy, lessThanOrEqualTo(300));
      expect(tester.widget<TextField>(field).controller!.text, 'hi');
      expect(container.read(provider).results, isNull);

      tester.testTextInput.hide();
      tester.view.viewInsets = const FakeViewPadding();
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(field).controller!.text, 'hi');
      expect(container.read(provider).results, isNull);
      await tester.showKeyboard(field);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expectAnswerVisible(300);

      await tester.tap(check);
      await tester.pumpAndSettle();
      expect(container.read(provider).results, [false]);
      expect(container.read(provider).allCorrect, isFalse);
      expect(find.text('Check again'), findsOneWidget);
      expect(tester.widget<TextField>(field).controller!.text, 'hi');
      await tester.showKeyboard(field);
      await tester.pumpAndSettle();
      expectAnswerVisible(300, results: [false]);
      expect(tester.takeException(), isNull);
    },
  );
}
