import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freecodecamp/camp/models/campsite_model.dart';
import 'package:freecodecamp/camp/repositories/campsite_repository.dart';
import 'package:freecodecamp/camp/services/campsite_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late CampsiteService service;
  late CampWorld world;

  setUpAll(() async {
    service = CampsiteService(CampsiteRepository(rootBundle));
    world = await service.loadWorld();
  });

  Iterable<CampDraw> draws(CampScene scene) =>
      scene.layers.expand((l) => l.draws);
  Iterable<CampColumnDraw> columns(CampScene scene) =>
      draws(scene).whereType<CampColumnDraw>();
  List<CampItemKind> items(CampScene scene) => [
    for (final d in draws(scene).whereType<CampItemDraw>()) d.item.kind,
  ];
  Set<(int, int)> positions(CampScene scene) => {
    for (final d in columns(scene)) (d.column.x, d.column.y),
  };

  test('a new learner sees only the tent on its four columns', () {
    final scene = service.select(world, blocks: 0, streak: 0);
    expect(positions(scene), {(0, -4), (0, -3), (1, -4), (1, -3)});
    expect(items(scene), [CampItemKind.placement]);
    expect(scene.animated, isFalse);
  });

  test('the first block reveals the column in front of the tent', () {
    final scene = service.select(world, blocks: 1, streak: 0);
    expect(positions(scene).difference({(0, -4), (0, -3), (1, -4), (1, -3)}), {
      (1, -2),
    });
    expect(items(scene), [CampItemKind.placement]);
  });

  test('the second block reveals the fire on its own column', () {
    final scene = service.select(world, blocks: 2, streak: 0);
    expect(positions(scene), contains((1, -1)));
    expect(columns(scene), hasLength(6));
    final fire = draws(scene)
        .whereType<CampItemDraw>()
        .map((d) => d.item)
        .singleWhere((i) => i.animated);
    expect(fire.anchor, const Offset(28, -42.2));
    expect(scene.animated, isTrue);
  });

  test(
    'side faces hidden by an equal or taller front neighbor are skipped',
    () {
      final scene = service.select(world, blocks: 2, streak: 0);
      CampColumnDraw at(int x, int y) =>
          columns(scene).singleWhere((d) => d.column.x == x && d.column.y == y);
      // (1, -1) stands in front of (1, -2) on its +y side.
      expect(at(1, -2).left, isFalse);
      expect(at(1, -2).right, isTrue);
      expect(at(1, -1).left, isTrue);
      expect(at(0, -4).left, isFalse);
      expect(at(0, -4).right, isFalse);
    },
  );

  test('plants follow the streak but never move the framing', () {
    const blocks = 40;
    final bare = service.select(world, blocks: blocks, streak: 0);
    final grown = service.select(world, blocks: blocks, streak: 60);
    expect(items(bare), isNot(contains(CampItemKind.vegetation)));
    expect(items(grown), contains(CampItemKind.vegetation));
    expect(grown.bounds, bare.bounds);
  });

  test('the full world keeps every draw once, in painter order', () {
    final scene = service.select(
      world,
      blocks: world.maximumBlocks,
      streak: 60,
    );
    expect(columns(scene), hasLength(3000));
    final staticOrder = [
      for (final layer in scene.layers)
        if (layer is CampStaticLayer)
          for (final d in layer.draws) d.drawOrder,
    ];
    expect(staticOrder, orderedEquals([...staticOrder]..sort()));
    final animated = world.items.where((i) => i.animated).length;
    expect(
      scene.layers.whereType<CampAnimatedLayer>().expand((l) => l.draws).length,
      animated,
    );
    final hidden =
        columns(scene).where((d) => !d.left).length +
        columns(scene).where((d) => !d.right).length;
    expect(hidden, greaterThan(4000));
  });
}
