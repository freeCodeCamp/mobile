import 'dart:ui';

import 'package:flutter/foundation.dart';

// Plain immutable classes rather than Freezed: the world holds thousands of
// records, and Freezed's deep equality would compare them all on every
// provider update. Identity equality is what the scene needs.

enum CampItemKind {
  vegetation,
  placement,
  waterfall,
  splash,
  bridge,
  cave,
  spring,
}

enum CampAnimationKind { flow, ripple, springBubble, flame, spark, ghostMote }

@immutable
final class CampAnimation {
  const CampAnimation(
    this.kind, {
    this.delay = 0,
    this.origin,
    this.seconds,
    this.distance = 0,
  });
  final CampAnimationKind kind;
  // Seconds, as in CSS animation-delay; negative starts mid-cycle.
  final double delay;
  final Offset? origin;
  // Period and travel for kinds whose instances differ, like ghost motes.
  final double? seconds;
  final double distance;
}

@immutable
sealed class CampNode {
  const CampNode({this.transform, this.opacity = 1, this.animation});
  // translate x, translate y, scale x, scale y
  final Float32List? transform;
  final double opacity;
  final CampAnimation? animation;
}

final class CampGroup extends CampNode {
  const CampGroup(
    this.children, {
    super.transform,
    super.opacity,
    super.animation,
  });
  final List<CampNode> children;
}

enum CampShapeKind { polygon, lines, ellipse }

final class CampShape extends CampNode {
  const CampShape({
    required this.kind,
    required this.points,
    this.subpaths = const [],
    this.fill,
    this.stroke,
    this.strokeWidth = 1,
    this.cap = StrokeCap.butt,
    this.dash,
    this.dashOffset = 0,
    super.transform,
    super.opacity,
    super.animation,
  });
  final CampShapeKind kind;
  // polygon: x, y pairs; ellipse: cx, cy, rx, ry.
  final Float32List points;
  // lines: each subpath is x, y pairs.
  final List<({bool closed, Float32List points})> subpaths;
  final Color? fill;
  final Color? stroke;
  final double strokeWidth;
  final StrokeCap cap;
  final Float32List? dash;
  final double dashOffset;
}

@immutable
final class CampColumn {
  const CampColumn({
    required this.x,
    required this.y,
    required this.height,
    required this.top,
    required this.side,
    required this.drawOrder,
    required this.unlock,
    this.details = const [],
  });
  final int x;
  final int y;
  final int height;
  final Color top;
  final int side;
  final int drawOrder;
  // Blocks needed to reveal this column; 0 is free.
  final int unlock;
  final List<CampNode> details;

  static const halfWidth = 14.0;
  static const halfHeight = 7.0;
  static const elevationStep = 8.2;
  // Side faces end this far below the top origin, in base-relative units.
  static const baseDepth = 48.0;

  double get rise => height * elevationStep;

  Offset get topOrigin =>
      Offset(halfWidth * (x - y), halfHeight * (x + y) - rise);

  Rect get bounds {
    final o = topOrigin;
    return Rect.fromLTRB(
      o.dx - halfWidth,
      o.dy,
      o.dx + halfWidth,
      o.dy + rise + baseDepth,
    );
  }
}

@immutable
final class CampItem {
  const CampItem({
    required this.kind,
    required this.drawOrder,
    required this.unlock,
    required this.bounds,
    required this.nodes,
    required this.animated,
    this.anchor = Offset.zero,
    this.scale = 1,
    this.minimumStreak,
  });
  final CampItemKind kind;
  final int drawOrder;
  final int unlock;
  final Rect bounds;
  // Drawn after translating to anchor and scaling.
  final List<CampNode> nodes;
  final Offset anchor;
  final double scale;
  final bool animated;
  // Only plants have one; they grow with the learner's streak.
  final int? minimumStreak;
}

@immutable
final class CampStar {
  const CampStar(this.center, this.radius, this.color);
  final Offset center;
  final double radius;
  final Color color;
}

@immutable
final class CampWorld {
  const CampWorld({
    required this.challengesPerBlock,
    required this.columns,
    required this.items,
    required this.leftSides,
    required this.rightSides,
    required this.starBox,
    required this.stars,
  });
  final int challengesPerBlock;
  // Both sorted by draw order.
  final List<CampColumn> columns;
  final List<CampItem> items;
  // Side colors per material index.
  final List<Color> leftSides;
  final List<Color> rightSides;
  final Rect starBox;
  final List<CampStar> stars;

  int get maximumBlocks =>
      columns.fold(0, (m, c) => c.unlock > m ? c.unlock : m);
}

sealed class CampDraw {
  const CampDraw();
  int get drawOrder;
  Rect get bounds;
  bool get animated;
}

final class CampColumnDraw extends CampDraw {
  const CampColumnDraw(this.column, {required this.left, required this.right});
  final CampColumn column;
  // Whether each side face can be seen; hidden faces are skipped.
  final bool left;
  final bool right;
  @override
  int get drawOrder => column.drawOrder;
  @override
  Rect get bounds => column.bounds;
  @override
  bool get animated => false;
}

final class CampItemDraw extends CampDraw {
  const CampItemDraw(this.item);
  final CampItem item;
  @override
  int get drawOrder => item.drawOrder;
  @override
  Rect get bounds => item.bounds;
  @override
  bool get animated => item.animated;
}

// Marks the column the next block reveals, in that column's draw slot so the
// camp in front of it still covers it.
final class CampGhostDraw extends CampDraw {
  const CampGhostDraw(this.column, {required this.left, required this.right});
  final CampColumn column;
  // Side faces, culled like the column's own.
  final bool left;
  final bool right;

  // The ghost is the design's unlock marker, drawn in its own units around
  // the column's top center and scaled to the column.
  static const scaleX = CampColumn.halfWidth / 63;
  static const scaleY = CampColumn.halfHeight / 31;

  Offset get center =>
      column.topOrigin + const Offset(0, CampColumn.halfHeight);

  @override
  int get drawOrder => column.drawOrder;
  // The column, plus the glow and motes above it.
  @override
  Rect get bounds => column.bounds.expandToInclude(
    Rect.fromLTRB(
      center.dx - 80 * scaleX,
      center.dy - 300 * scaleY,
      center.dx + 80 * scaleX,
      center.dy,
    ),
  );
  @override
  bool get animated => true;
}

@immutable
sealed class CampLayer {
  const CampLayer(this.draws);
  final List<CampDraw> draws;
}

// Drawn once and cached until the scene changes.
final class CampStaticLayer extends CampLayer {
  const CampStaticLayer(super.draws);
}

// Repainted every animation frame.
final class CampAnimatedLayer extends CampLayer {
  const CampAnimatedLayer(super.draws);
}

@immutable
final class CampScene {
  const CampScene({
    required this.world,
    required this.layers,
    required this.bounds,
  });
  final CampWorld world;
  final List<CampLayer> layers;
  // Everything the current progress reveals, whatever the streak, so the
  // framing doesn't move when plants appear.
  final Rect bounds;

  bool get animated => layers.any((l) => l is CampAnimatedLayer);
}
