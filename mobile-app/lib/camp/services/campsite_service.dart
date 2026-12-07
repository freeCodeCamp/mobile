import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui';

import 'package:freecodecamp/camp/models/campsite_model.dart';
import 'package:freecodecamp/camp/repositories/campsite_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'campsite_service.g.dart';

@Riverpod(keepAlive: true)
CampsiteService campsiteService(Ref ref) =>
    CampsiteService(ref.watch(campsiteRepositoryProvider));

class CampsiteService {
  CampsiteService(this._repository);

  final CampsiteRepository _repository;

  Future<CampWorld> loadWorld() async {
    final text = await _repository.load();
    return Isolate.run(
      () => parseWorld(jsonDecode(text) as Map<String, dynamic>),
    );
  }

  CampScene select(
    CampWorld world, {
    required int blocks,
    required int streak,
  }) {
    final revealed = <(int, int), int>{
      for (final c in world.columns)
        if (c.unlock <= blocks) (c.x, c.y): c.height,
    };
    bool covered(int x, int y, int height) {
      final front = revealed[(x, y)];
      return front != null && front >= height;
    }

    var bounds = Rect.zero;
    void include(Rect r) =>
        bounds = bounds == Rect.zero ? r : bounds.expandToInclude(r);

    final draws = <CampDraw>[];
    // The column after the revealed ones shows as a ghost, if any is left.
    final columns = world.columns.where((c) => c.unlock <= blocks + 1).iterator;
    final items = world.items.where((i) => i.unlock <= blocks).iterator;
    var hasColumn = columns.moveNext();
    var hasItem = items.moveNext();
    while (hasColumn || hasItem) {
      if (hasColumn &&
          (!hasItem || columns.current.drawOrder < items.current.drawOrder)) {
        final c = columns.current;
        if (c.unlock > blocks) {
          final ghost = CampGhostDraw(
            c,
            left: !covered(c.x, c.y + 1, c.height),
            right: !covered(c.x + 1, c.y, c.height),
          );
          include(ghost.bounds);
          draws.add(ghost);
          hasColumn = columns.moveNext();
          continue;
        }
        include(c.bounds);
        // All columns share a base, so a neighbor in front that is at least
        // as tall hides that whole side face.
        draws.add(
          CampColumnDraw(
            c,
            left: !covered(c.x, c.y + 1, c.height),
            right: !covered(c.x + 1, c.y, c.height),
          ),
        );
        hasColumn = columns.moveNext();
      } else {
        final i = items.current;
        include(i.bounds);
        if (i.minimumStreak == null || streak >= i.minimumStreak!) {
          draws.add(CampItemDraw(i));
        }
        hasItem = items.moveNext();
      }
    }
    return CampScene(world: world, layers: _layers(draws), bounds: bounds);
  }

  // Splits the draws into cached static layers and animated layers, keeping
  // the painter's order. An animated item that nothing later overlaps moves to
  // one final layer, so it doesn't split the static drawing around it.
  List<CampLayer> _layers(List<CampDraw> draws) {
    final overlay = <CampDraw>[];
    final inPlace = <CampDraw>[];
    for (final (index, draw) in draws.indexed) {
      if (draw.animated) {
        final hidden = draws
            .skip(index + 1)
            .any((later) => later.bounds.overlaps(draw.bounds));
        (hidden ? inPlace : overlay).add(draw);
      }
    }
    final layers = <CampLayer>[];
    var run = <CampDraw>[];
    bool? animatedRun;
    void flush() {
      if (run.isEmpty) return;
      layers.add(animatedRun! ? CampAnimatedLayer(run) : CampStaticLayer(run));
      run = [];
    }

    for (final draw in draws) {
      if (overlay.contains(draw)) continue;
      final animated = inPlace.contains(draw);
      if (animatedRun != animated) {
        flush();
        animatedRun = animated;
      }
      run.add(draw);
    }
    flush();
    if (overlay.isNotEmpty) layers.add(CampAnimatedLayer(overlay));
    return layers;
  }

  static CampWorld parseWorld(Map<String, dynamic> json) {
    final tops = [for (final c in json['tops'] as List) _color(c as String)!];
    final sides = [
      for (final pair in json['sides'] as List)
        [for (final c in pair as List) _color(c as String)!],
    ];
    final details = [
      for (final d in json['details'] as List) _nodes(d as List),
    ];
    final assets = {
      for (final e in (json['assets'] as Map<String, dynamic>).entries)
        e.key: _nodes(e.value as List),
    };
    final geometries = [
      for (final g in json['geometries'] as List) _nodes(g as List),
    ];
    final stars = json['stars'] as Map<String, dynamic>;
    final box = _floats(stars['box'] as List);
    return CampWorld(
      challengesPerBlock: json['challengesPerBlock'] as int,
      columns: [
        for (final r in json['columns'] as List)
          CampColumn(
            x: (r as List)[0] as int,
            y: r[1] as int,
            height: r[2] as int,
            top: tops[r[3] as int],
            side: r[4] as int,
            drawOrder: r[5] as int,
            unlock: r[6] as int,
            details: r.length > 7 ? details[r[7] as int] : const [],
          ),
      ],
      items: [
        for (final r in json['items'] as List)
          _item(r as Map<String, dynamic>, assets, geometries),
      ],
      leftSides: [for (final s in sides) s[0]],
      rightSides: [for (final s in sides) s[1]],
      starBox: Rect.fromLTWH(box[0], box[1], box[2], box[3]),
      stars: [
        for (final s in stars['list'] as List)
          CampStar(
            Offset(_double((s as List)[0]), _double(s[1])),
            _double(s[2]),
            (_color(s[4] as String?) ?? const Color(0xFFFFFFFF)).withValues(
              alpha: _double(s[3]),
            ),
          ),
      ],
    );
  }

  static CampItem _item(
    Map<String, dynamic> r,
    Map<String, List<CampNode>> assets,
    List<List<CampNode>> geometries,
  ) {
    final asset = r['a'] as String?;
    final nodes = asset != null ? assets[asset]! : geometries[r['g'] as int];
    final b = _floats(r['b'] as List);
    final anchor = r['p'] as List?;
    return CampItem(
      kind: switch (r['k'] as String) {
        'vegetation' => CampItemKind.vegetation,
        'placement' => CampItemKind.placement,
        'waterfall' => CampItemKind.waterfall,
        'splash' => CampItemKind.splash,
        'bridge' => CampItemKind.bridge,
        'cave' => CampItemKind.cave,
        'spring' => CampItemKind.spring,
        final kind => throw FormatException('Unknown campsite item $kind'),
      },
      drawOrder: r['o'] as int,
      unlock: r['u'] as int,
      bounds: Rect.fromLTRB(b[0], b[1], b[2], b[3]),
      nodes: nodes,
      animated: nodes.any(_animated),
      anchor: anchor == null
          ? Offset.zero
          : Offset(_double(anchor[0]), _double(anchor[1])),
      scale: r['s'] == null ? 1 : _double(r['s']),
      minimumStreak: r['m'] as int?,
    );
  }

  static bool _animated(CampNode n) =>
      n.animation != null || (n is CampGroup && n.children.any(_animated));

  static List<CampNode> _nodes(List<dynamic> raw) => [
    for (final n in raw) _node(n as Map<String, dynamic>),
  ];

  static CampNode _node(Map<String, dynamic> n) {
    final transform = n['tr'] == null ? null : _floats(n['tr'] as List);
    final opacity = n['o'] == null ? 1.0 : _double(n['o']);
    final an = n['an'] as Map<String, dynamic>?;
    final animation = an == null
        ? null
        : CampAnimation(
            switch (an['n'] as String) {
              'flow' => CampAnimationKind.flow,
              'ripple' => CampAnimationKind.ripple,
              'spring-bubble' => CampAnimationKind.springBubble,
              'flame' => CampAnimationKind.flame,
              'spark' => CampAnimationKind.spark,
              final kind => throw FormatException('Unknown animation $kind'),
            },
            delay: an['dl'] == null ? 0 : _double(an['dl']),
            origin: an['or'] == null
                ? null
                : Offset(_double((an['or'] as List)[0]), _double(an['or'][1])),
          );
    if (n['t'] == 'g') {
      return CampGroup(
        _nodes(n['ch'] as List),
        transform: transform,
        opacity: opacity,
        animation: animation,
      );
    }
    return CampShape(
      kind: switch (n['t'] as String) {
        'p' => CampShapeKind.polygon,
        'sp' => CampShapeKind.lines,
        'e' => CampShapeKind.ellipse,
        final kind => throw FormatException('Unknown shape $kind'),
      },
      points: _floats(n['pt'] as List? ?? n['e'] as List? ?? const []),
      subpaths: [
        for (final s in n['sp'] as List? ?? const [])
          (closed: (s as List)[0] == 1, points: _floats(s.sublist(1))),
      ],
      fill: _color(n['f'] as String?),
      stroke: _color(n['s'] as String?),
      strokeWidth: n['w'] == null ? 1 : _double(n['w']),
      cap: switch (n['c']) {
        'round' => StrokeCap.round,
        'square' => StrokeCap.square,
        _ => StrokeCap.butt,
      },
      dash: n['d'] == null ? null : _floats(n['d'] as List),
      dashOffset: n['do'] == null ? 0 : _double(n['do']),
      transform: transform,
      opacity: opacity,
      animation: animation,
    );
  }

  static double _double(Object? v) => (v as num).toDouble();

  static Float32List _floats(List<dynamic> v) =>
      Float32List.fromList([for (final n in v) _double(n)]);

  static Color? _color(String? hex) {
    if (hex == null || hex == 'none') return null;
    var h = hex.substring(1);
    if (h.length == 3) h = h.split('').map((c) => '$c$c').join();
    return Color(0xFF000000 | int.parse(h, radix: 16));
  }
}
