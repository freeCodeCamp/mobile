import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:freecodecamp/camp/models/campsite_model.dart';

// Builds terrain columns into one triangle mesh per run, so a run of columns
// costs a single draw call instead of three paths and two gradients each.
//
// Side faces fade to transparent like the design's gradient: solid until 15%
// of the way down (base-relative y 6 to 48), then linear to transparent. Each
// face is split at that stop, and because the gradient is vertical and linear
// on each piece, per-vertex colors reproduce it exactly.
class CampTerrainMesh {
  CampTerrainMesh(this._world);

  final CampWorld _world;
  final _positions = <double>[];
  final _colors = <int>[];

  static const _gradientTop = 6.0;
  static const _gradientSpan = 42.0;
  static const _solidStop = .15;
  static final _split = _gradientTop + _gradientSpan * _solidStop;

  bool get isEmpty => _positions.isEmpty;

  void add(CampColumnDraw draw) {
    final c = draw.column;
    final o = c.topOrigin;
    final base = o.dy + c.rise;
    const w = CampColumn.halfWidth;
    final split = base + _split;
    if (draw.left) {
      _face(
        c.side,
        _world.leftSides,
        top: [o.dx - w, o.dy + 7, o.dx, o.dy + 14],
        bottom: [o.dx - w, base + 41, o.dx, base + 48],
        split: split,
        x0: o.dx - w,
        x1: o.dx,
      );
    }
    if (draw.right) {
      _face(
        c.side,
        _world.rightSides,
        top: [o.dx, o.dy + 14, o.dx + w, o.dy + 7],
        bottom: [o.dx, base + 48, o.dx + w, base + 41],
        split: split,
        x0: o.dx,
        x1: o.dx + w,
      );
    }
    final top = c.top.toARGB32();
    _quad(
      [o.dx, o.dy, o.dx + w, o.dy + 7, o.dx, o.dy + 14, o.dx - w, o.dy + 7],
      [top, top, top, top],
    );
  }

  // top and bottom hold the face's two upper and two lower corners, left to
  // right; the face's vertical edges are at x0 and x1.
  void _face(
    int material,
    List<ui.Color> palette, {
    required List<double> top,
    required List<double> bottom,
    required double split,
    required double x0,
    required double x1,
  }) {
    final base = split - _split;
    final color = palette[material];
    final solid = color.toARGB32();
    int at(double y) {
      final t = ((y - base) - _gradientTop) / _gradientSpan;
      final fade = ((t - _solidStop) / (1 - _solidStop)).clamp(0.0, 1.0);
      return color.withValues(alpha: 1 - fade).toARGB32();
    }

    _quad(
      [top[0], top[1], top[2], top[3], x1, split, x0, split],
      [solid, solid, solid, solid],
    );
    _quad(
      [x0, split, x1, split, bottom[2], bottom[3], bottom[0], bottom[1]],
      [solid, solid, at(bottom[3]), at(bottom[1])],
    );
  }

  // Corners in order around the quad.
  void _quad(List<double> p, List<int> c) {
    _positions.addAll([p[0], p[1], p[2], p[3], p[4], p[5]]);
    _positions.addAll([p[0], p[1], p[4], p[5], p[6], p[7]]);
    _colors.addAll([c[0], c[1], c[2], c[0], c[2], c[3]]);
  }

  ui.Vertices build() {
    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      Float32List.fromList(_positions),
      colors: Int32List.fromList(_colors),
    );
    _positions.clear();
    _colors.clear();
    return vertices;
  }
}
