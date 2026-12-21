import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'success_sound_service.g.dart';

@riverpod
SuccessSoundService successSoundService(Ref ref) {
  final service = SuccessSoundService();
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
}

class SuccessSoundService {
  SuccessSoundService({AudioPlayer? player})
    : _player =
          player ??
          AudioPlayer(
            // A short effect must not take focus from the lesson or resume later.
            handleAudioSessionActivation: false,
            handleInterruptions: false,
            androidApplyAudioAttributes: false,
          ) {
    _ready = _prepare();
  }

  final AudioPlayer _player;
  late final Future<void> _ready;
  bool _loaded = false;
  bool _playing = false;
  bool _disposed = false;

  Future<void> _prepare() async {
    try {
      await _player.setAsset('assets/learn/success.wav');
      _loaded = !_disposed;
    } catch (_) {
      // Sound is optional; loading failure must not block answer feedback.
    }
  }

  Future<void> play() async {
    if (_disposed || _playing) return;
    _playing = true;
    try {
      await _ready;
      if (_disposed || !_loaded) return;
      // Completed players still report playing; pause before rewinding.
      await _player.pause();
      if (_disposed) return;
      await _player.seek(Duration.zero);
      if (_disposed) return;
      await _player.play();
    } catch (_) {
      // A dismissed popup or unavailable output must leave feedback usable.
    } finally {
      _playing = false;
    }
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    try {
      await _player.dispose();
    } catch (_) {
      // Disposal may race with an interrupted platform load or playback.
    }
  }
}
