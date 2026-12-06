import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freecodecamp/camp/models/campsite_model.dart';
import 'package:freecodecamp/camp/ui/camp/camp_viewmodel.dart';
import 'package:freecodecamp/camp/ui/widgets/campsite_painting.dart';
import 'package:freecodecamp/widgets/error_retry.dart';

// Smallest stretch of world the camera shows, so a camp of a few columns
// isn't blown up to fill the scene.
const _minimumView = Size(300, 234);
const _padding = 1.08;

class CampsiteScene extends ConsumerStatefulWidget {
  const CampsiteScene({super.key});

  @override
  ConsumerState<CampsiteScene> createState() => _CampsiteSceneState();
}

class _CampsiteSceneState extends ConsumerState<CampsiteScene> {
  CampScene? _scene;
  List<CampLayerPainting> _paintings = const [];

  List<CampLayerPainting> _paintingsFor(CampScene scene) {
    if (!identical(scene, _scene)) {
      _disposePaintings();
      _scene = scene;
      _paintings = [
        for (final layer in scene.layers) CampLayerPainting(scene.world, layer),
      ];
    }
    return _paintings;
  }

  void _disposePaintings() {
    for (final painting in _paintings) {
      painting.dispose();
    }
    _paintings = const [];
  }

  @override
  void dispose() {
    _disposePaintings();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scene = ref.watch(campSceneProvider);
    return switch (scene) {
      AsyncData(:final value) => Semantics(
        image: true,
        label: 'Your camp',
        excludeSemantics: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final camera = CampCamera.fit(value.bounds, constraints.biggest);
            final paintings = _paintingsFor(value);
            return Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: CustomPaint(painter: _StarsPainter(value.world)),
                ),
                for (final painting in paintings)
                  RepaintBoundary(
                    child: CustomPaint(
                      isComplex: painting.layer is CampStaticLayer,
                      painter: _LayerPainter(painting, camera),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      AsyncError() => Center(
        child: ErrorRetry(
          message: 'Could not draw your camp.',
          onRetry: () => ref.invalidate(campWorldProvider),
        ),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

@immutable
class CampCamera {
  const CampCamera(this.scale, this.offset);

  // Centers the bounds in the view, scaled to fit, never closer than the
  // minimum view.
  factory CampCamera.fit(Rect bounds, Size size) {
    if (size.isEmpty || bounds.isEmpty) return const CampCamera(1, Offset.zero);
    final width = math.max(bounds.width * _padding, _minimumView.width);
    final height = math.max(bounds.height * _padding, _minimumView.height);
    final scale = math.min(size.width / width, size.height / height);
    return CampCamera(scale, size.center(Offset.zero) - bounds.center * scale);
  }

  final double scale;
  final Offset offset;

  void apply(Canvas canvas) => canvas
    ..translate(offset.dx, offset.dy)
    ..scale(scale);

  @override
  bool operator ==(Object other) =>
      other is CampCamera && other.scale == scale && other.offset == offset;

  @override
  int get hashCode => Object.hash(scale, offset);
}

class _LayerPainter extends CustomPainter {
  _LayerPainter(this.painting, this.camera);

  final CampLayerPainting painting;
  final CampCamera camera;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    camera.apply(canvas);
    painting.paint(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LayerPainter old) =>
      !identical(old.painting, painting) || old.camera != camera;
}

// Stars sit in the sky behind the camp, independent of the camera, so they
// stay put as the camp grows.
class _StarsPainter extends CustomPainter {
  _StarsPainter(this.world);

  final CampWorld world;

  @override
  void paint(Canvas canvas, Size size) {
    final box = world.starBox;
    final scale = math.max(size.width / box.width, size.height / box.height);
    final center = size.center(Offset.zero);
    final paint = Paint();
    for (final star in world.stars) {
      // Positions follow the sky; radii stay in logical pixels so stars
      // don't shrink to nothing.
      canvas.drawCircle(
        center + (star.center - box.center) * scale,
        star.radius,
        paint..color = star.color,
      );
    }
  }

  @override
  bool shouldRepaint(_StarsPainter old) => !identical(old.world, world);
}
