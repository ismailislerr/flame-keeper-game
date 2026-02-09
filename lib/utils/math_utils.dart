import 'dart:math';
import 'package:flame/components.dart';

class MathUtils {
  static final Random _random = Random();

  static double randomRange(double min, double max) {
    return min + _random.nextDouble() * (max - min);
  }

  static int randomInt(int min, int max) {
    return min + _random.nextInt(max - min);
  }

  static bool chance(double probability) {
    return _random.nextDouble() < probability;
  }

  static Vector2 randomDirection() {
    final angle = _random.nextDouble() * 2 * pi;
    return Vector2(cos(angle), sin(angle));
  }

  static Vector2 directionTo(Vector2 from, Vector2 to) {
    final diff = to - from;
    if (diff.length == 0) return Vector2.zero();
    return diff.normalized();
  }

  static double distanceBetween(Vector2 a, Vector2 b) {
    return (a - b).length;
  }

  static double angleBetween(Vector2 from, Vector2 to) {
    return atan2(to.y - from.y, to.x - from.x);
  }

  static Vector2 lerpVector(Vector2 a, Vector2 b, double t) {
    return a + (b - a) * t;
  }

  static double lerp(double a, double b, double t) {
    return a + (b - a) * t;
  }

  static T randomChoice<T>(List<T> list) {
    return list[_random.nextInt(list.length)];
  }

  static List<T> shuffle<T>(List<T> list) {
    final shuffled = List<T>.from(list);
    shuffled.shuffle(_random);
    return shuffled;
  }
}
