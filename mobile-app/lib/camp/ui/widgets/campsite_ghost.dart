import 'dart:ui';

import 'package:freecodecamp/camp/models/campsite_model.dart';
import 'package:freecodecamp/camp/ui/widgets/campsite_painting.dart';

// The next block's marker, from magical-ghost-block.svg, in the design's
// units around the column top.
const _teal = Color(0xFF29F4D6);
const _haloTeal = Color(0xFF20F5D4);
const _rim = Color(0xFF62FFE5);
// Deeper than the glow, so the glow and motes show over other blocks.
const _litFill = Color(0xFF0E6B60);
const _shadeFill = Color(0xFF094A42);

const _designFace = 201.0;
const _edgeFade = 170 / _designFace;

Color _alpha(Color c, double a) => c.withValues(alpha: a);

// Everything but the motes, recorded once.
Picture ghostPicture(CampGhostDraw ghost) {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);
  final center = ghost.center;
  canvas
    ..translate(center.dx, center.dy)
    ..scale(CampGhostDraw.scaleX, CampGhostDraw.scaleY);
  _paintHalo(canvas);

  final c = ghost.column;
  final faceEnd = (c.rise + CampColumn.baseDepth - 14) / CampGhostDraw.scaleY;
  Paint face(Color color) => Paint()
    ..shader = Gradient.linear(Offset.zero, Offset(0, faceEnd + 31), [
      _alpha(color, .7),
      _alpha(color, 0),
    ]);
  if (ghost.left) {
    canvas.drawPath(
      Path()..addPolygon([
        const Offset(-63, 0),
        const Offset(0, 31),
        Offset(0, 31 + faceEnd),
        Offset(-63, faceEnd),
      ], true),
      face(_litFill),
    );
  }
  if (ghost.right) {
    canvas.drawPath(
      Path()..addPolygon([
        const Offset(0, 31),
        const Offset(63, 0),
        Offset(63, faceEnd),
        Offset(0, 31 + faceEnd),
      ], true),
      face(_shadeFill),
    );
  }

  final edge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..strokeCap = StrokeCap.round
    ..shader = Gradient.linear(
      Offset.zero,
      Offset(0, (faceEnd + 31) * _edgeFade),
      [_alpha(_teal, .95), _alpha(_teal, .65), _alpha(_teal, 0)],
      [0, .35, 1],
    );
  for (final (x, shown) in [
    (-63.0, ghost.left),
    (0.0, ghost.left || ghost.right),
    (63.0, ghost.right),
  ]) {
    if (!shown) continue;
    final y = x == 0 ? 31.0 : 0.0;
    forEachDash(
      [x, y, x, y + faceEnd],
      const [7, 6],
      0,
      (a, b) => canvas.drawLine(a, b, edge),
    );
  }

  final top = Path()
    ..addPolygon(const [
      Offset(0, -31),
      Offset(63, 0),
      Offset(0, 31),
      Offset(-63, 0),
    ], true);
  canvas
    ..drawPath(
      top,
      Paint()
        ..shader = Gradient.linear(const Offset(0, -31), const Offset(0, 31), [
          _alpha(_litFill, .5),
          _alpha(_litFill, .65),
        ]),
    )
    ..drawPath(
      top,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = _alpha(_teal, .8)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    )
    ..drawPath(
      top,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..color = _rim,
    );
  return recorder.endRecording();
}

// The design's halo, made taller than the motes rise. Its radial gradient is
// stretched 1.5x vertically, as in the SVG.
const _haloTop = -290.0;
const _haloBottom = 29.0;

void _paintHalo(Canvas canvas) {
  const height = _haloBottom - _haloTop;
  const centerY = _haloTop + .82 * height;
  const stretch = .75 * height / 61;
  canvas
    ..save()
    ..translate(0, centerY)
    ..scale(1, stretch)
    ..drawOval(
      Rect.fromCenter(
        center: const Offset(
          0,
          ((_haloTop + _haloBottom) / 2 - centerY) / stretch,
        ),
        width: 122,
        height: height / stretch,
      ),
      Paint()
        ..shader = Gradient.radial(
          Offset.zero,
          61,
          [
            _alpha(_haloTeal, .46),
            _alpha(_haloTeal, .19),
            _alpha(_haloTeal, 0),
          ],
          [0, .42, 1],
        ),
    )
    ..restore();
}

// Rest position, square size and animation.
const _motes = [
  (
    Offset(-22, -1),
    8.0,
    CampAnimation(CampAnimationKind.ghostMote, seconds: 2.8, distance: 136),
  ),
  (
    Offset(18, 3),
    10.0,
    CampAnimation(
      CampAnimationKind.ghostMote,
      seconds: 3.2,
      distance: 172,
      delay: -.8,
    ),
  ),
  (
    Offset(0, -11),
    8.0,
    CampAnimation(
      CampAnimationKind.ghostMote,
      seconds: 3,
      distance: 168,
      delay: -1.6,
    ),
  ),
  (
    Offset(-10, 12),
    6.0,
    CampAnimation(
      CampAnimationKind.ghostMote,
      seconds: 2.7,
      distance: 115,
      delay: -2.2,
    ),
  ),
];

// Hidden at rest, as in the design.
void paintGhostMotes(Canvas canvas, CampGhostDraw ghost, CampMotion? motion) {
  if (motion == null) return;
  final center = ghost.center;
  canvas
    ..save()
    ..translate(center.dx, center.dy)
    ..scale(CampGhostDraw.scaleX, CampGhostDraw.scaleY);
  final halo = Paint();
  final square = Paint();
  for (final (at, size, animation) in _motes) {
    canvas
      ..save()
      ..translate(at.dx, at.dy);
    final opacity = motion.apply(canvas, animation);
    if (opacity > 0) {
      // Halo radius is 1.65x the square, as in the design.
      final radius = size * 1.65;
      canvas
        ..save()
        ..scale(radius)
        ..drawCircle(
          Offset.zero,
          1,
          halo
            ..shader = Gradient.radial(Offset.zero, 1, [
              _alpha(_teal, .62 * opacity),
              _alpha(_teal, 0),
            ]),
        )
        ..restore()
        ..drawRect(
          Rect.fromCenter(center: Offset.zero, width: size, height: size),
          square..color = _alpha(_teal, opacity),
        );
    }
    canvas.restore();
  }
  canvas.restore();
}
