import 'dart:math';

class ScreenShake {
  double _duration = 0;
  double _intensity = 0;
  double _timer = 0;
  final Random _rng = Random();

  double offsetX = 0;
  double offsetY = 0;

  void trigger(double duration, double intensity) {
    _duration = duration;
    _intensity = intensity;
    _timer = 0;
  }

  void update(double dt) {
    if (_timer < _duration) {
      _timer += dt;
      final progress = 1 - _timer / _duration;
      offsetX = (_rng.nextDouble() * 2 - 1) * _intensity * progress;
      offsetY = (_rng.nextDouble() * 2 - 1) * _intensity * progress;
    } else {
      offsetX = 0;
      offsetY = 0;
    }
  }

  bool get isActive => _timer < _duration;
}

class HitFlash {
  double _timer = 0;
  static const double duration = 0.08;

  void trigger() {
    _timer = duration;
  }

  void update(double dt) {
    if (_timer > 0) _timer -= dt;
  }

  bool get isActive => _timer > 0;
}
