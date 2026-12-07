import 'dart:ui';

import 'package:freecodecamp/camp/models/campsite_model.dart';
import 'package:freecodecamp/camp/ui/widgets/campsite_painting.dart';

// The unlock marker from the design (static-teal-unlock.svg): a faint dashed
// column with motes rising off it. Coordinates are the design's, centered on
// the column top.
const _teal = Color(0xFF29F4D6);
// The design draws the column body at 60% opacity on a plain dark ground;
// over the camp's cliffs it needs all of it.
const _body = 1.0;
// Line widths in camp units. Scaled with the column, the design's lines
// would be thinner than a pixel.
const _topLine = .9 / CampGhostDraw.scaleX;
const _sideLine = .6 / CampGhostDraw.scaleX;

final _leftSide = Paint()
  ..shader = Gradient.linear(const Offset(0, 0), const Offset(0, 181), [
    _teal.withValues(alpha: .22 * _body),
    _teal.withValues(alpha: 0),
  ]);
final _rightSide = Paint()
  ..shader = Gradient.linear(const Offset(0, 0), const Offset(0, 181), [
    _teal.withValues(alpha: .13 * _body),
    _teal.withValues(alpha: 0),
  ]);
final _topFill = Paint()..color = _teal.withValues(alpha: .08 * _body);
final _topEdge = Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = _topLine
  ..color = _teal.withValues(alpha: _body);
final _sideEdge = Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = _sideLine
  ..color = _teal.withValues(alpha: .5 * _body);

final _left = Path()
  ..addPolygon(const [
    Offset(-63, 0),
    Offset(0, 31),
    Offset(0, 181),
    Offset(-63, 150),
  ], true);
final _right = Path()
  ..addPolygon(const [
    Offset(0, 31),
    Offset(63, 0),
    Offset(63, 150),
    Offset(0, 181),
  ], true);
final _top = Path()
  ..addPolygon(const [
    Offset(0, -31),
    Offset(63, 0),
    Offset(0, 31),
    Offset(-63, 0),
  ], true);
const _topOutline = <double>[0, -31, 63, 0, 0, 31, -63, 0, 0, -31];
const _edges = <List<double>>[
  [-63, 0, -63, 70],
  [0, 31, 0, 101],
  [63, 0, 63, 70],
];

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
    ..scale(CampGhostDraw.scaleX, CampGhostDraw.scaleY)
    ..drawPath(_left, _leftSide)
    ..drawPath(_right, _rightSide)
    ..drawPath(_top, _topFill);
  forEachDash(
    _topOutline,
    const [5, 5],
    0,
    (a, b) => canvas.drawLine(a, b, _topEdge),
  );
  for (final edge in _edges) {
    forEachDash(
      edge,
      const [4, 7],
      0,
      (a, b) => canvas.drawLine(a, b, _sideEdge),
    );
  }
  // At rest the motes are hidden, as in the design before it animates.
  if (motion != null) {
    final paint = Paint();
    for (final (rect, animation) in _motes) {
      canvas.save();
      final opacity = motion.apply(canvas, animation);
      if (opacity > 0) {
        canvas.drawRect(rect, paint..color = _teal.withValues(alpha: opacity));
      }
      canvas.restore();
    }
  }
  canvas.restore();
}
