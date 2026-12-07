import 'dart:ui';

import 'package:flutter/animation.dart';
import 'package:freecodecamp/camp/models/campsite_model.dart';
import 'package:freecodecamp/camp/ui/widgets/campsite_painting.dart';

// The design's CSS animations at one moment in time. Timing functions apply
// per keyframe segment, as in CSS.
class CampFrame implements CampMotion {
  const CampFrame(this.seconds);

  final double seconds;

  static const _flowSeconds = .72;
  static const _flowDistance = -9.0;
  static const _rippleSeconds = 1.05;
  static const _bubbleSeconds = 1.4;
  static const _flameSeconds = .65;
  static const _sparkSeconds = 1.65;
  static const _moteSeconds = 2.8;
  static const _moteRise = -55.0;

  double _progress(double period, double delay) {
    final p = ((seconds - delay) / period) % 1;
    return p < 0 ? p + 1 : p;
  }

  // keyframes: [offset, value] pairs in ascending offset.
  static double _at(List<List<double>> keyframes, double t, Curve curve) {
    for (var i = 1; i < keyframes.length; i++) {
      final (a, b) = (keyframes[i - 1], keyframes[i]);
      if (t <= b[0]) {
        final local = (t - a[0]) / (b[0] - a[0]);
        return lerpDouble(a[1], b[1], curve.transform(local))!;
      }
    }
    return keyframes.last[1];
  }

  @override
  double apply(Canvas canvas, CampAnimation animation) {
    switch (animation.kind) {
      case CampAnimationKind.flame:
        final t = _progress(_flameSeconds, animation.delay);
        final sx = _at(
          const [
            [0, .97],
            [.5, 1.09],
            [1, .97],
          ],
          t,
          Curves.easeInOut,
        );
        final sy = _at(
          const [
            [0, 1],
            [.5, .87],
            [1, 1],
          ],
          t,
          Curves.easeInOut,
        );
        _scaleAbout(canvas, animation.origin ?? Offset.zero, sx, sy);
        return 1;
      case CampAnimationKind.ripple:
        final t = _progress(_rippleSeconds, animation.delay);
        final s = _at(
          const [
            [0, .82],
            [.5, 1.18],
            [1, .82],
          ],
          t,
          Curves.easeInOut,
        );
        _scaleAbout(canvas, animation.origin ?? Offset.zero, s, s);
        return _at(
          const [
            [0, .72],
            [.5, 1],
            [1, .72],
          ],
          t,
          Curves.easeInOut,
        );
      case CampAnimationKind.springBubble:
        final t = _progress(_bubbleSeconds, animation.delay);
        canvas.translate(0, -5 * Curves.easeOut.transform(t));
        return _at(
          const [
            [0, 0],
            [.25, .9],
            [1, 0],
          ],
          t,
          Curves.easeOut,
        );
      case CampAnimationKind.spark:
        final t = _progress(_sparkSeconds, animation.delay);
        canvas.translate(4 * t, -23 * t);
        return _at(
          const [
            [0, 0],
            [.2, 1],
            [1, 0],
          ],
          t,
          Curves.linear,
        );
      case CampAnimationKind.ghostMote:
        final t = _progress(_moteSeconds, animation.delay);
        canvas.translate(0, _moteRise * t);
        return _at(
          const [
            [0, 0],
            [.5, 1],
            [1, 0],
          ],
          t,
          Curves.linear,
        );
      case CampAnimationKind.flow:
        return 1;
    }
  }

  @override
  double dashOffset(CampAnimation animation, double restOffset) =>
      restOffset + _flowDistance * _progress(_flowSeconds, animation.delay);

  static void _scaleAbout(Canvas canvas, Offset origin, double sx, double sy) {
    canvas
      ..translate(origin.dx, origin.dy)
      ..scale(sx, sy)
      ..translate(-origin.dx, -origin.dy);
  }
}
