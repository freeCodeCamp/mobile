import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freecodecamp/learn/services/success_sound_service.dart';
import 'package:just_audio/just_audio.dart';

class _Player implements AudioPlayer {
  final assets = <String>[];
  final calls = <String>[];
  Completer<Duration?>? loading;
  Completer<void>? seeking;
  Completer<void>? playback;
  bool loadFails = false;
  bool playFails = false;
  bool disposeFails = false;

  @override
  Future<Duration?> setAsset(
    String assetPath, {
    String? package,
    bool preload = true,
    Duration? initialPosition,
    dynamic tag,
  }) async {
    assets.add(assetPath);
    if (loadFails) throw StateError('Audio output unavailable');
    if (loading case final pending?) return pending.future;
    return const Duration(milliseconds: 700);
  }

  @override
  Future<void> pause() async => calls.add('pause');

  @override
  Future<void> seek(Duration? position, {int? index}) async {
    expect(position, Duration.zero);
    calls.add('seek');
    await seeking?.future;
  }

  @override
  Future<void> play() async {
    calls.add('play');
    if (playFails) throw StateError('Audio output unavailable');
    await playback?.future;
  }

  @override
  Future<void> dispose() async {
    calls.add('dispose');
    if (disposeFails) throw StateError('Audio output unavailable');
    playback?.complete();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('preloads once and pauses before rewinding for replay', () async {
    final player = _Player();
    final service = SuccessSoundService(player: player);
    addTearDown(service.dispose);

    await service.play();
    await service.play();

    expect(player.assets, ['assets/learn/success.wav']);
    expect(player.calls, ['pause', 'seek', 'play', 'pause', 'seek', 'play']);
  });

  test('coalesces rapid requests while loading and playing', () async {
    final player = _Player()
      ..loading = Completer<Duration?>()
      ..playback = Completer<void>();
    final service = SuccessSoundService(player: player);
    addTearDown(service.dispose);

    final first = service.play();
    await service.play();
    expect(player.calls, isEmpty);
    player.loading!.complete(const Duration(milliseconds: 700));
    await Future<void>.delayed(Duration.zero);
    await service.play();
    expect(player.calls.where((call) => call == 'play'), hasLength(1));

    await service.dispose();
    await first;
  });

  test('does not play after disposal during preload', () async {
    final player = _Player()..loading = Completer<Duration?>();
    final service = SuccessSoundService(player: player);

    final pending = service.play();
    await service.dispose();
    player.loading!.complete(const Duration(milliseconds: 700));
    await pending;
    await service.play();
    await service.dispose();

    expect(player.calls, ['dispose']);
  });

  test('does not play after disposal during rewind', () async {
    final player = _Player()..seeking = Completer<void>();
    final service = SuccessSoundService(player: player);

    final pending = service.play();
    await Future<void>.delayed(Duration.zero);
    expect(player.calls, ['pause', 'seek']);
    await service.dispose();
    player.seeking!.complete();
    await pending;

    expect(player.calls, ['pause', 'seek', 'dispose']);
  });

  test('loading and disposal failures do not escape', () async {
    final player = _Player()
      ..loadFails = true
      ..disposeFails = true;
    final service = SuccessSoundService(player: player);

    await service.play();
    await service.dispose();

    expect(player.calls, ['dispose']);
  });

  test('playback failure allows a later attempt', () async {
    final player = _Player()..playFails = true;
    final service = SuccessSoundService(player: player);
    addTearDown(service.dispose);

    await service.play();
    player.playFails = false;
    await service.play();

    expect(player.calls.where((call) => call == 'play'), hasLength(2));
    expect(player.assets, hasLength(1));
  });
}
