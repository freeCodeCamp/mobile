import 'dart:ui';

import 'package:freecodecamp/camp/models/campsite_model.dart';
import 'package:freecodecamp/camp/ui/widgets/campsite_painting.dart';
import 'package:freecodecamp/camp/ui/widgets/campsite_terrain.dart';

// Marks the column the next block reveals: the same column in teal, lit like
// the camp's blocks (bright top, lighter left side, darker right side) and
// see-through, with a dashed outline on top and motes rising off it, from the
// design's static-teal-unlock.svg. The outline and motes use the design's
// units, centered on the column top.
const _top = Color(0xFF29F4D6);
const _left = Color(0xFF1CC2AA);
const _right = Color(0xFF0E9E8A);
const _opacity = .5;
const _mote = Color(0xFF0A7D6D);
// Line width in camp units. Scaled with the column, the design's line would
// be thinner than a pixel.
const _outlineWidth = .9 / CampGhostDraw.scaleX;

final _outline = Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = _outlineWidth
  ..color = _top;
const _topOutline = <double>[0, -31, 63, 0, 0, 31, -63, 0, 0, -31];

Vertices ghostBody(CampWorld world, CampGhostDraw ghost) =>
    (CampTerrainMesh(world)..addGhost(
          ghost,
          top: _top.withValues(alpha: _opacity),
          left: _left.withValues(alpha: _opacity),
          right: _right.withValues(alpha: _opacity),
        ))
        .build();

// Rising motes: rest rectangle and the animation that lifts and fades it.
final _motes = [
  (
    const Rect.fromLTWH(-22, -1, 8, 8),
    const CampAnimation(CampAnimationKind.ghostMote),
  ),
  (
    const Rect.fromLTWH(18, 3, 10, 10),
    const CampAnimation(CampAnimationKind.ghostMote, delay: -.8),
  ),
  (
    const Rect.fromLTWH(0, -11, 8, 8),
    const CampAnimation(CampAnimationKind.ghostMote, delay: -1.6),
  ),
  (
    const Rect.fromLTWH(-10, 12, 6, 6),
    const CampAnimation(CampAnimationKind.ghostMote, delay: -2.2),
  ),
];

void paintGhost(Canvas canvas, CampGhostDraw ghost, CampMotion? motion) {
  final center = ghost.center;
  canvas
    ..save()
    ..translate(center.dx, center.dy)
    ..scale(CampGhostDraw.scaleX, CampGhostDraw.scaleY);
  forEachDash(
    _topOutline,
    const [5, 5],
    0,
    (a, b) => canvas.drawLine(a, b, _outline),
  );
  // At rest the motes are hidden, as in the design before it animates.
  if (motion != null) {
    final paint = Paint();
    for (final (rect, animation) in _motes) {
      canvas.save();
      final opacity = motion.apply(canvas, animation);
      if (opacity > 0) {
        canvas.drawRect(rect, paint..color = _mote.withValues(alpha: opacity));
      }
      canvas.restore();
    }
  }
  canvas.restore();
}
