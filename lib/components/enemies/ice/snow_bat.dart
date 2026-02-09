import 'dart:ui';
import 'package:flame/components.dart';
import '../../../utils/sprite_painter.dart';
import '../enemy.dart';

class SnowBat extends Enemy {
  SnowBat({required Vector2 position})
      : super(
          health: 18,
          speed: 90,
          damage: 5,
          attackCooldown: 0.6,
          aiType: EnemyAI.chase,
          seedDrop: 2,
          expDrop: 7,
          position: position,
          size: Vector2(28, 20),
        );

  @override
  void render(Canvas canvas) {
    if (isHitFlashing) {
      canvas.saveLayer(null, Paint()..colorFilter = ColorFilter.mode(Color(0xFFFF0000), BlendMode.modulate));
    }
    SpritePainter.drawSnowBat(canvas, size, animTime);
    if (isHitFlashing) canvas.restore();
    renderHealthBar(canvas);
  }
}
