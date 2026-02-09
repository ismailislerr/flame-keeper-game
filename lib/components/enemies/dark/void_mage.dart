import 'dart:ui';
import 'package:flame/components.dart';
import '../../../utils/sprite_painter.dart';
import '../enemy.dart';

class VoidMage extends Enemy {
  VoidMage({required Vector2 position})
      : super(
          health: 70,
          speed: 35,
          damage: 20,
          attackCooldown: 2.0,
          aiType: EnemyAI.ranged,
          seedDrop: 8,
          expDrop: 30,
          position: position,
          size: Vector2.all(26),
        );

  @override
  void render(Canvas canvas) {
    if (isHitFlashing) {
      canvas.saveLayer(null, Paint()..colorFilter = ColorFilter.mode(Color(0xFFFF0000), BlendMode.modulate));
    }
    SpritePainter.drawVoidMage(canvas, size, animTime);
    if (isHitFlashing) canvas.restore();
    renderHealthBar(canvas);
  }
}
