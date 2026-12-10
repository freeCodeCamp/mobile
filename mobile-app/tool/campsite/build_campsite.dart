// Converts the Campsite V56 Flutter export into the compact asset the app
// bundles (assets/camp/campsite.json).
//
//   dart run tool/campsite/build_campsite.dart <path to campsite_flutter_v56>
//
// The export is the designer's source of truth; this script only reshapes it:
// - columns become compact rows, since their projection follows from x, y and
//   height, and both side faces always share one material;
// - the reveal order starts from the tent's four columns, then the column
//   beside the tent's door, then the fire's column in front of that, then
//   grows outward;
// - every record gets the block count that reveals it, so the app never has
//   to resolve dependencies or sort at runtime.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

const _tentId = 'feature-695-tent';
const _fireId = 'feature-696-fire';
const _tentScale = .8;
const _halfWidth = 14.0;
const _halfHeight = 7.0;
const _elevation = 8.2;

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('usage: build_campsite.dart <campsite_flutter_v56 dir>');
    exit(64);
  }
  final source = Directory(args.single);
  dynamic read(String name) =>
      jsonDecode(File('${source.path}/$name').readAsStringSync());

  final records = <Map<String, dynamic>>[
    for (final file
        in Directory(
            '${source.path}/chunks',
          ).listSync().whereType<File>().toList()
          ..sort((a, b) => a.path.compareTo(b.path)))
      for (final r in jsonDecode(file.readAsStringSync()) as List)
        r as Map<String, dynamic>,
  ];
  final materials = read('materials.json') as Map<String, dynamic>;
  final assets = read('assets.json') as Map<String, dynamic>;
  final background = read('background.json') as List;
  final world = read('world.json') as Map<String, dynamic>;

  final columns = {
    for (final r in records.where((r) => r['kind'] == 'column'))
      r['columnId'] as int: r,
  };
  final at = {
    for (final c in columns.values) (c['x'] as int, c['y'] as int): c,
  };
  final byId = {for (final r in records) r['id'] as String: r};

  final rank = _revealOrder(columns, at, byId);

  // The fire stands on one column: the one revealed second, in front of the
  // first block.
  final fire = byId[_fireId]!;
  final fireColumn = rank.entries.firstWhere((e) => e.value == 2).key;
  final fx = columns[fireColumn]!['x'] as int;
  final fy = columns[fireColumn]!['y'] as int;
  final fz = columns[fireColumn]!['height'] as int;
  final oldAnchor = (fire['anchor'] as List).cast<num>();
  final newAnchor = _project(fx + .5, fy + .5, fz.toDouble());
  final shift = (newAnchor.$1 - oldAnchor[0], newAnchor.$2 - oldAnchor[1]);
  fire
    ..['requires'] = [fireColumn]
    ..['anchor'] = [newAnchor.$1, newAnchor.$2]
    ..['bounds'] = [
      for (final (i, b) in (fire['bounds'] as List).cast<num>().indexed)
        b + (i.isEven ? shift.$1 : shift.$2),
    ];

  // The tent is shrunk about its anchor, the middle of its plot, so more
  // grass shows around it.
  final tentRecord = byId[_tentId]!;
  final tentAnchor = (tentRecord['anchor'] as List).cast<num>();
  tentRecord
    ..['scale'] = (tentRecord['scale'] as num) * _tentScale
    ..['bounds'] = [
      for (final (i, b) in (tentRecord['bounds'] as List).cast<num>().indexed)
        tentAnchor[i % 2] + (b - tentAnchor[i % 2]) * _tentScale,
    ];

  final materialNames = (materials['sideColors'] as Map).keys.toList();
  final topColors = <String>[];
  final details = <Object>[];
  final columnRows = <List<Object>>[];
  for (final c
      in columns.values.toList()..sort(
        (a, b) => (a['drawOrder'] as int).compareTo(b['drawOrder'] as int),
      )) {
    if (c['leftMaterial'] != c['rightMaterial']) {
      throw StateError('column ${c['columnId']} has two side materials');
    }
    final top = c['topColor'] as String;
    if (!topColors.contains(top)) topColors.add(top);
    final surface = (c['surfaceDetails'] as List?) ?? const [];
    columnRows.add([
      c['x'] as int,
      c['y'] as int,
      c['height'] as int,
      topColors.indexOf(top),
      materialNames.indexOf(c['leftMaterial']),
      c['drawOrder'] as int,
      rank[c['columnId']]!,
      if (surface.isNotEmpty) details.length,
    ]);
    if (surface.isNotEmpty) details.add([for (final n in surface) _node(n)]);
  }

  final geometries = <Object>[];
  final items = <Map<String, Object?>>[];
  for (final r
      in records.where((r) => r['kind'] != 'column').toList()..sort(
        (a, b) => (a['drawOrder'] as int).compareTo(b['drawOrder'] as int),
      )) {
    final requires = (r['requires'] as List).cast<int>();
    final geometry = r['geometry'];
    final asset = r['assetId'] as String?;
    items.add({
      'k': r['kind'],
      'o': r['drawOrder'],
      'u': requires.map((id) => rank[id]!).reduce(math.max),
      'b': [for (final v in (r['bounds'] as List).cast<num>()) _round(v)],
      if (asset != null) ...{
        'a': asset,
        'p': [for (final v in (r['anchor'] as List).cast<num>()) _round(v)],
        's': r['scale'],
      },
      if (geometry != null) 'g': geometries.length,
      if (r['suggestedMinimumStreak'] != null) 'm': r['suggestedMinimumStreak'],
    });
    if (geometry != null) {
      geometries.add(
        geometry is List
            ? [for (final n in geometry) _node(n)]
            : [_node(geometry)],
      );
    }
  }

  final viewBox = (world['viewBox'] as List).cast<num>();
  final out = {
    'version': 1,
    'source':
        'campsite v${world['terrainVersion']} schema ${world['schemaVersion']}',
    // Challenges per block live in the app (camp_viewmodel.dart); every
    // record already carries the block count that reveals it.
    'tops': topColors,
    'sides': [
      for (final m in materialNames)
        (materials['sideColors'] as Map)[m] as List,
    ],
    'columns': columnRows,
    'details': details,
    'items': items,
    'geometries': geometries,
    'assets': {
      for (final e in assets.entries)
        if (items.any((i) => i['a'] == e.key))
          e.key: [
            for (final n in (e.value as Map)['geometry'] as List) _node(n),
          ],
    },
    'stars': {
      'box': [for (final v in viewBox) _round(v)],
      'list': [
        for (final n in background)
          if ((n as Map)['tag'] == 'circle')
            [
              for (final k in ['cx', 'cy', 'r', 'opacity'])
                _round(num.parse((n['attrs'] as Map)[k] as String? ?? '1')),
              (n['attrs'] as Map)['fill'],
            ],
      ],
    },
  };
  final target = File('assets/camp/campsite.json')
    ..createSync(recursive: true)
    ..writeAsStringSync(jsonEncode(out));
  stdout.writeln(
    'wrote ${target.path}: ${columnRows.length} columns, ${items.length} items, '
    '${target.lengthSync()} bytes',
  );
}

// Block count that reveals each column. 0 is free; the rest cost one block each.
Map<int, int> _revealOrder(
  Map<int, Map<String, dynamic>> columns,
  Map<(int, int), Map<String, dynamic>> at,
  Map<String, Map<String, dynamic>> byId,
) {
  final tent = (byId[_tentId]!['requires'] as List).cast<int>();
  final rank = {for (final id in tent) id: 0};
  // The tent's door faces +y, so "in front" is the next row in +y, on the
  // column under the door side of the tent.
  final front = tent
      .map((id) => columns[id]!)
      .reduce(
        (a, b) =>
            (b['y'] as int) > (a['y'] as int) ||
                ((b['y'] as int) == (a['y'] as int) &&
                    (b['x'] as int) > (a['x'] as int))
            ? b
            : a,
      );
  // The first block goes beside the tent's door corner, sticking out past the
  // tent so its marker shows against the sky; the fire's block goes in front
  // of the first, clear of the tent.
  final step1 = at[((front['x'] as int) - 1, (front['y'] as int) + 1)]!;
  final step2 = at[(step1['x'] as int, (step1['y'] as int) + 1)]!;
  rank[step1['columnId'] as int] = 1;
  rank[step2['columnId'] as int] = 2;
  var next = 3;

  bool touches(Map<String, dynamic> c) {
    final x = c['x'] as int, y = c['y'] as int;
    return [
      (x + 1, y),
      (x - 1, y),
      (x, y + 1),
      (x, y - 1),
    ].any((p) => at[p] != null && rank.containsKey(at[p]!['columnId']));
  }

  // The original free starter area fills in outward from the fire first.
  final starter = columns.values
      .where((c) => c['unlockIndex'] == 0 && !rank.containsKey(c['columnId']))
      .toList();
  final fx = step2['x'] as int, fy = step2['y'] as int;
  while (starter.isNotEmpty) {
    final ring = starter.where(touches).toList()
      ..sort((a, b) {
        double d(Map<String, dynamic> c) => math.sqrt(
          math.pow((c['x'] as int) - fx, 2) + math.pow((c['y'] as int) - fy, 2),
        );
        final byDistance = d(a).compareTo(d(b));
        return byDistance != 0
            ? byDistance
            : (a['drawOrder'] as int).compareTo(b['drawOrder'] as int);
      });
    if (ring.isEmpty) throw StateError('starter area is not connected');
    rank[ring.first['columnId'] as int] = next++;
    starter.remove(ring.first);
  }

  // Then the export's proposed sequence, which is connected to that area.
  final rest =
      columns.values.where((c) => !rank.containsKey(c['columnId'])).toList()
        ..sort((a, b) {
          final byUnlock = (a['unlockIndex'] as int).compareTo(
            b['unlockIndex'] as int,
          );
          return byUnlock != 0
              ? byUnlock
              : (a['drawOrder'] as int).compareTo(b['drawOrder'] as int);
        });
  for (final c in rest) {
    if (!touches(c)) {
      throw StateError('column ${c['columnId']} would be revealed unconnected');
    }
    rank[c['columnId'] as int] = next++;
  }
  return rank;
}

(double, double) _project(double x, double y, double z) =>
    (_halfWidth * (x - y), _halfHeight * (x + y) - _elevation * z);

num _round(num v) {
  final r = (v * 1000).round() / 1000;
  return r == r.truncateToDouble() ? r.toInt() : r;
}

final _number = RegExp(r'-?(?:\d+\.?\d*|\.\d+)(?:e-?\d+)?');

List<num> _numbers(String s) =>
    _number.allMatches(s).map((m) => num.parse(m.group(0)!)).toList();

// Shapes: polygon (p), straight-line path as subpaths (sp), ellipse (e) and
// group (g). Paint keys: f fill, s stroke, w width, c cap, o opacity,
// d dash array, do dash offset, an animation.
Map<String, Object?> _node(dynamic raw) {
  final n = raw as Map<String, dynamic>;
  final a = (n['attrs'] as Map? ?? const {}).cast<String, String>();
  final out = <String, Object?>{};
  switch (n['tag']) {
    case 'polygon':
      out['t'] = 'p';
      out['pt'] = [for (final v in _numbers(a['points']!)) _round(v)];
    case 'path':
      out['t'] = 'sp';
      out['sp'] = _subpaths(a['d']!);
    case 'ellipse' || 'circle':
      out['t'] = 'e';
      final r = a['r'];
      out['e'] = [
        _round(num.parse(a['cx'] ?? '0')),
        _round(num.parse(a['cy'] ?? '0')),
        _round(num.parse(a['rx'] ?? r!)),
        _round(num.parse(a['ry'] ?? r!)),
      ];
    case 'g':
      out['t'] = 'g';
      out['ch'] = [
        for (final c in n['children'] as List? ?? const []) _node(c),
      ];
    default:
      throw StateError('unsupported tag ${n['tag']}');
  }
  final transform = a['transform'];
  if (transform != null) {
    var t = [0.0, 0.0, 1.0, 1.0];
    for (final m in RegExp(
      r'(translate|scale)\(([^)]*)\)',
    ).allMatches(transform)) {
      final v = _numbers(m.group(2)!).map((e) => e.toDouble()).toList();
      if (m.group(1) == 'translate') {
        t = [
          t[0] + v[0] * t[2],
          t[1] + (v.length > 1 ? v[1] : 0) * t[3],
          t[2],
          t[3],
        ];
      } else {
        t = [t[0], t[1], t[2] * v[0], t[3] * (v.length > 1 ? v[1] : v[0])];
      }
    }
    out['tr'] = [for (final v in t) _round(v)];
  }
  void paint(String key, String attr) {
    final v = a[attr];
    if (v != null) out[key] = v;
  }

  paint('f', 'fill');
  paint('s', 'stroke');
  paint('c', 'stroke-linecap');
  if (a['stroke-width'] != null) {
    out['w'] = _round(num.parse(a['stroke-width']!));
  }
  if (a['opacity'] != null) out['o'] = _round(num.parse(a['opacity']!));
  if (a['stroke-dasharray'] != null) {
    out['d'] = [for (final v in _numbers(a['stroke-dasharray']!)) _round(v)];
    out['do'] = _round(num.parse(a['stroke-dashoffset'] ?? '0'));
  }
  final animation = a['class'];
  if (animation != null) {
    final delay = RegExp(
      r'animation-delay:\s*(-?[\d.]+)s',
    ).firstMatch(a['style'] ?? '');
    final box = _bounds(out);
    out['an'] = {
      'n': animation,
      if (delay != null) 'dl': _round(double.parse(delay.group(1)!)),
      // CSS origins for transform-box: fill-box, in the node's own space.
      if (animation == 'flame')
        'or': [_round((box[0] + box[2]) / 2), _round(box[3])],
      if (animation == 'ripple')
        'or': [_round((box[0] + box[2]) / 2), _round((box[1] + box[3]) / 2)],
    };
  }
  return out;
}

List<List<num>> _subpaths(String d) {
  final tokens = RegExp(
    r'[A-Za-z]|' + _number.pattern,
  ).allMatches(d).map((m) => m.group(0)!).toList();
  final paths = <List<num>>[];
  var current = <num>[];
  var x = 0.0, y = 0.0, sx = 0.0, sy = 0.0;
  var command = 'M';
  var i = 0;
  double next() => double.parse(tokens[i++]);
  void flush({required bool closed}) {
    if (current.length >= 4) paths.add([closed ? 1 : 0, ...current]);
    current = [];
  }

  while (i < tokens.length) {
    if (RegExp(r'^[A-Za-z]$').hasMatch(tokens[i])) command = tokens[i++];
    switch (command) {
      case 'M' || 'm':
        flush(closed: false);
        final nx = next(), ny = next();
        x = command == 'm' ? x + nx : nx;
        y = command == 'm' ? y + ny : ny;
        sx = x;
        sy = y;
        current.addAll([_round(x), _round(y)]);
        command = command == 'm' ? 'l' : 'L';
      case 'L' || 'l':
        final nx = next(), ny = next();
        x = command == 'l' ? x + nx : nx;
        y = command == 'l' ? y + ny : ny;
        current.addAll([_round(x), _round(y)]);
      case 'H' || 'h':
        final nx = next();
        x = command == 'h' ? x + nx : nx;
        current.addAll([_round(x), _round(y)]);
      case 'V' || 'v':
        final ny = next();
        y = command == 'v' ? y + ny : ny;
        current.addAll([_round(x), _round(y)]);
      case 'Z' || 'z':
        flush(closed: true);
        x = sx;
        y = sy;
      default:
        throw StateError('unsupported path command $command');
    }
  }
  flush(closed: false);
  return paths;
}

// Local bounds [minX, minY, maxX, maxY] of a converted node.
List<double> _bounds(Map<String, Object?> n) {
  var b = [
    double.infinity,
    double.infinity,
    -double.infinity,
    -double.infinity,
  ];
  void add(double x, double y) => b = [
    math.min(b[0], x),
    math.min(b[1], y),
    math.max(b[2], x),
    math.max(b[3], y),
  ];
  switch (n['t']) {
    case 'p':
      final p = (n['pt']! as List).cast<num>();
      for (var i = 0; i + 1 < p.length; i += 2) {
        add(p[i].toDouble(), p[i + 1].toDouble());
      }
    case 'sp':
      for (final s in (n['sp']! as List).cast<List<num>>()) {
        for (var i = 1; i + 1 < s.length; i += 2) {
          add(s[i].toDouble(), s[i + 1].toDouble());
        }
      }
    case 'e':
      final e = (n['e']! as List).cast<num>();
      add((e[0] - e[2]).toDouble(), (e[1] - e[3]).toDouble());
      add((e[0] + e[2]).toDouble(), (e[1] + e[3]).toDouble());
    case 'g':
      for (final c in (n['ch']! as List).cast<Map<String, Object?>>()) {
        final cb = _bounds(c);
        final t = (c['tr'] as List?)?.cast<num>();
        if (t == null) {
          add(cb[0], cb[1]);
          add(cb[2], cb[3]);
        } else {
          add(t[0] + cb[0] * t[2], t[1] + cb[1] * t[3]);
          add(t[0] + cb[2] * t[2], t[1] + cb[3] * t[3]);
        }
      }
  }
  return b;
}
