import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:freecodecamp/camp/models/campsite_model.dart';
import 'package:freecodecamp/camp/ui/widgets/campsite_ghost.dart';
import 'package:freecodecamp/camp/ui/widgets/campsite_terrain.dart';

// Paths are built once per shape and reused for every frame and layer.
final _paths = Expando<Path>('campsite paths');

// One step of a static layer, in painter order: a terrain mesh, a column's
// surface details, or an item.
sealed class _Step {}

final class _MeshStep extends _Step {
  _MeshStep(this.vertices);
  final ui.Vertices vertices;
}

final class _GhostStep extends _Step {
  _GhostStep(this.ghost, this.picture);
  final CampGhostDraw ghost;
  final ui.Picture picture;
}

final class _NodesStep extends _Step {
  _NodesStep(this.nodes, {this.anchor = Offset.zero, this.scale = 1});
  final List<CampNode> nodes;
  final Offset anchor;
  final double scale;
}

// The drawing steps for one layer, built on first paint and kept until the
// scene changes.
class CampLayerPainting {
  CampLayerPainting(this.world, this.layer);

  final CampWorld world;
  final CampLayer layer;
  List<_Step>? _steps;

  List<_Step> get _built => _steps ??= _build();

  List<_Step> _build() {
    final steps = <_Step>[];
    final mesh = CampTerrainMesh(world);
    void flush() {
      if (!mesh.isEmpty) steps.add(_MeshStep(mesh.build()));
    }

    for (final draw in layer.draws) {
      switch (draw) {
        case CampColumnDraw(:final column):
          mesh.add(draw);
          if (column.details.isNotEmpty) {
            flush();
            steps.add(_NodesStep(column.details, anchor: column.topOrigin));
          }
        case CampGhostDraw():
          flush();
          steps.add(_GhostStep(draw, ghostPicture(draw)));
        case CampItemDraw(:final item):
          flush();
          steps.add(
            _NodesStep(item.nodes, anchor: item.anchor, scale: item.scale),
          );
      }
    }
    flush();
    return steps;
  }

  void paint(Canvas canvas, {CampMotion? motion}) {
    for (final step in _built) {
      switch (step) {
        case _MeshStep(:final vertices):
          canvas.drawVertices(vertices, BlendMode.dst, Paint());
        case _GhostStep(:final ghost, :final picture):
          canvas.drawPicture(picture);
          paintGhostMotes(canvas, ghost, motion);
        case _NodesStep(:final nodes, :final anchor, :final scale):
          canvas
            ..save()
            ..translate(anchor.dx, anchor.dy)
            ..scale(scale);
          for (final node in nodes) {
            _paintNode(canvas, node, 1, motion);
          }
          canvas.restore();
      }
    }
  }

  void dispose() {
    for (final step in _steps ?? const <_Step>[]) {
      switch (step) {
        case _MeshStep(:final vertices):
          vertices.dispose();
        case _GhostStep(:final picture):
          picture.dispose();
        case _NodesStep():
      }
    }
    _steps = null;
  }
}

// Applies an animation's state for the current frame. Without one, animated
// nodes draw at rest.
abstract interface class CampMotion {
  // Transforms the canvas for the node and returns its opacity factor.
  double apply(Canvas canvas, CampAnimation animation);

  // Dash offset for flowing water lines.
  double dashOffset(CampAnimation animation, double restOffset);
}

void _paintNode(
  Canvas canvas,
  CampNode node,
  double opacity,
  CampMotion? motion,
) {
  final transform = node.transform;
  final animation = node.animation;
  final saved = transform != null || (animation != null && motion != null);
  if (saved) canvas.save();
  if (transform != null) {
    canvas
      ..translate(transform[0], transform[1])
      ..scale(transform[2], transform[3]);
  }
  var alpha = opacity * node.opacity;
  if (animation != null &&
      motion != null &&
      animation.kind != CampAnimationKind.flow) {
    alpha *= motion.apply(canvas, animation);
  }
  if (alpha > 0) {
    switch (node) {
      case CampGroup(:final children):
        for (final child in children) {
          _paintNode(canvas, child, alpha, motion);
        }
      case CampShape():
        _paintShape(canvas, node, alpha, motion);
    }
  }
  if (saved) canvas.restore();
}

void _paintShape(
  Canvas canvas,
  CampShape shape,
  double alpha,
  CampMotion? motion,
) {
  final fill = shape.fill;
  final stroke = shape.stroke;
  if (shape.kind == CampShapeKind.ellipse) {
    final p = shape.points;
    final oval = Rect.fromCenter(
      center: Offset(p[0], p[1]),
      width: p[2] * 2,
      height: p[3] * 2,
    );
    if (fill != null) canvas.drawOval(oval, _fill(fill, alpha));
    if (stroke != null) canvas.drawOval(oval, _stroke(shape, stroke, alpha));
    return;
  }
  final dash = shape.dash;
  if (dash != null && stroke != null) {
    final animation = shape.animation;
    final offset = animation != null && motion != null
        ? motion.dashOffset(animation, shape.dashOffset)
        : shape.dashOffset;
    _paintDashed(canvas, shape, _stroke(shape, stroke, alpha), dash, offset);
    return;
  }
  final path = _paths[shape] ??= _path(shape);
  if (fill != null) canvas.drawPath(path, _fill(fill, alpha));
  if (stroke != null) canvas.drawPath(path, _stroke(shape, stroke, alpha));
}

Path _path(CampShape shape) {
  final path = Path();
  void polyline(List<double> p, {required bool closed}) {
    if (p.length < 4) return;
    path.moveTo(p[0], p[1]);
    for (var i = 2; i + 1 < p.length; i += 2) {
      path.lineTo(p[i], p[i + 1]);
    }
    if (closed) path.close();
  }

  if (shape.kind == CampShapeKind.polygon) {
    polyline(shape.points, closed: true);
  } else {
    for (final s in shape.subpaths) {
      polyline(s.points, closed: s.closed);
    }
  }
  return path;
}

void _paintDashed(
  Canvas canvas,
  CampShape shape,
  Paint paint,
  List<double> dash,
  double offset,
) {
  for (final s in shape.subpaths) {
    forEachDash(s.points, dash, offset, (a, b) => canvas.drawLine(a, b, paint));
  }
}

// The design's dashed lines are all straight segments, so dashes are measured
// directly instead of through path metrics every frame.
void forEachDash(
  List<double> p,
  List<double> dash,
  double offset,
  void Function(Offset start, Offset end) draw,
) {
  final pattern = dash.fold(0.0, (a, b) => a + b);
  if (pattern <= 0) return;
  // As in SVG, the subpath starts `offset` into the dash pattern, so an
  // offset going negative moves the dashes forward along the line.
  var phase = offset % pattern;
  for (var i = 0; i + 3 < p.length; i += 2) {
    final a = Offset(p[i], p[i + 1]);
    final b = Offset(p[i + 2], p[i + 3]);
    final length = (b - a).distance;
    if (length == 0) continue;
    final direction = (b - a) / length;
    var travelled = 0.0;
    while (travelled < length) {
      var index = 0;
      var position = phase;
      while (position >= dash[index]) {
        position -= dash[index];
        index = (index + 1) % dash.length;
      }
      final run = math.min(dash[index] - position, length - travelled);
      if (index.isEven) {
        draw(a + direction * travelled, a + direction * (travelled + run));
      }
      travelled += run;
      phase = (phase + run) % pattern;
    }
  }
}

Paint _fill(Color color, double alpha) =>
    Paint()
      ..color = alpha >= 1 ? color : color.withValues(alpha: color.a * alpha);

Paint _stroke(CampShape shape, Color color, double alpha) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = shape.strokeWidth
  ..strokeCap = shape.cap
  ..color = alpha >= 1 ? color : color.withValues(alpha: color.a * alpha);
