import 'dart:ui';
import 'package:flame/components.dart';
import '../../../utils/sprite_painter.dart';
import '../enemy.dart';

class RockGuardian extends Enemy {
  RockGuardian({required Vector2 position})
      : super(
          health: 120,
          speed: 20,
          damage: 22,
          attackCooldown: 2.5,
          aiType: EnemyAI.patrol,
          seedDrop: 8,
          expDrop: 28,
          position: position,
          size: Vector2.all(32),
        );

  @override
  void render(Canvas canvas) {
    if (isHitFlashing) {
      canvas.saveLayer(null, Paint()..colorFilter = ColorFilter.mode(Color(0xFFFF0000), BlendMode.modulate));
    }
    SpritePainter.drawRockGuardian(canvas, size, animTime);
    if (isHitFlashing) canvas.restore();
    renderHealthBar(canvas);
  }
}
