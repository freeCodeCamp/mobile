import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freecodecamp/camp/models/campsite_model.dart';
import 'package:freecodecamp/camp/repositories/campsite_repository.dart';
import 'package:freecodecamp/camp/services/campsite_service.dart';
import 'package:freecodecamp/camp/ui/camp/camp_viewmodel.dart';
import 'package:freecodecamp/camp/ui/widgets/campsite_motion.dart';
import 'package:freecodecamp/camp/ui/widgets/campsite_painting.dart';
import 'package:freecodecamp/camp/ui/widgets/campsite_scene.dart';
import 'package:freecodecamp/fcc_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  double opacity(CampFrame frame, CampAnimation animation) {
    final recorder = PictureRecorder();
    final value = frame.apply(Canvas(recorder), animation);
    recorder.endRecording().dispose();
    return value;
  }

  test('sparks fade in, then out, with their own delay', () {
    const spark = CampAnimation(CampAnimationKind.spark);
    const late = CampAnimation(CampAnimationKind.spark, delay: .7);
    expect(opacity(const CampFrame(0), spark), 0);
    expect(opacity(const CampFrame(.33), spark), closeTo(1, .001));
    expect(opacity(const CampFrame(1.65 * .6), spark), closeTo(.5, .001));
    expect(opacity(const CampFrame(.7), late), 0);
  });

  test('ghost motes fade in, hold, then fade out over their own period', () {
    const mote = CampAnimation(
      CampAnimationKind.ghostMote,
      seconds: 2,
      distance: 100,
    );
    const ahead = CampAnimation(
      CampAnimationKind.ghostMote,
      seconds: 2,
      distance: 100,
      delay: -.6,
    );
    expect(opacity(const CampFrame(0), mote), 0);
    expect(opacity(const CampFrame(.3), mote), closeTo(.5, .001));
    expect(opacity(const CampFrame(.8), mote), closeTo(1, .001));
    expect(opacity(const CampFrame(1.52), mote), closeTo(.5, .001));
    expect(opacity(const CampFrame(0), ahead), closeTo(1, .001));
  });

  test('water ripples pulse between their keyframe opacities', () {
    const ripple = CampAnimation(CampAnimationKind.ripple);
    expect(opacity(const CampFrame(0), ripple), closeTo(.72, .001));
    expect(opacity(const CampFrame(1.05 / 2), ripple), closeTo(1, .001));
  });

  test('flow lines move 9 units per 720 ms and loop', () {
    const flow = CampAnimation(CampAnimationKind.flow);
    expect(const CampFrame(0).dashOffset(flow, 0), 0);
    expect(const CampFrame(.36).dashOffset(flow, 0), closeTo(-4.5, .001));
    expect(const CampFrame(.72).dashOffset(flow, 0), closeTo(0, .001));
  });

  test('water flows forward along its line, down a waterfall', () {
    // A waterfall line drawn top to bottom, dashed 4 on, 5 off.
    List<(double, double)> dashesAt(double seconds) {
      final dashes = <(double, double)>[];
      forEachDash(
        const [0, 0, 0, 20],
        const [4, 5],
        CampFrame(
          seconds,
        ).dashOffset(const CampAnimation(CampAnimationKind.flow), 0),
        (a, b) => dashes.add((a.dy, b.dy)),
      );
      return dashes;
    }

    expect(dashesAt(0), [(0, 4), (9, 13), (18, 20)]);
    // 80 ms later the flow has moved 1 unit, so every dash is 1 lower.
    final later = dashesAt(.08);
    expect(later[0].$1, closeTo(1, .001));
    expect(later[0].$2, closeTo(5, .001));
    expect(later[1].$1, closeTo(10, .001));
  });

  group('ticker', () {
    late CampsiteService service;
    late CampWorld world;

    setUpAll(() async {
      service = CampsiteService(CampsiteRepository(rootBundle));
      world = await service.loadWorld();
    });

    Future<void> pump(
      WidgetTester tester, {
      required int blocks,
      bool reduceMotion = false,
      ValueListenable<bool>? paused,
      bool stillOnly = false,
    }) async {
      var scene = service.select(world, blocks: blocks, streak: 0);
      if (stillOnly) {
        scene = CampScene(
          world: world,
          layers: scene.layers.whereType<CampStaticLayer>().toList(),
          bounds: scene.bounds,
        );
      }
      await tester.pumpWidget(
        ProviderScope(
          overrides: [campSceneProvider.overrideWith((ref) async => scene)],
          child: MaterialApp(
            theme: FccTheme.theme,
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reduceMotion),
              child: SizedBox(
                width: 390,
                height: 304,
                child: CampsiteScene(paused: paused),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    testWidgets('stays off while nothing in the camp moves', (tester) async {
      await pump(tester, blocks: 0, stillOnly: true);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('runs for the ghost of the next block', (tester) async {
      await pump(tester, blocks: 0);
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('runs once the fire is revealed', (tester) async {
      await pump(tester, blocks: 2);
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('stops while the camp is covered, and resumes', (tester) async {
      final covered = ValueNotifier(false);
      addTearDown(covered.dispose);
      await pump(tester, blocks: 2, paused: covered);
      expect(tester.binding.hasScheduledFrame, isTrue);
      covered.value = true;
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
      covered.value = false;
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('stays off with reduced motion', (tester) async {
      await pump(tester, blocks: 2, reduceMotion: true);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });
}
