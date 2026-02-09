import 'dart:ui';
import 'package:flame/components.dart';
import '../../../utils/sprite_painter.dart';
import '../enemy.dart';

class ShadowPhantom extends Enemy {
  ShadowPhantom({required Vector2 position})
      : super(
          health: 50,
          speed: 55,
          damage: 14,
          attackCooldown: 1.2,
          aiType: EnemyAI.chase,
          seedDrop: 6,
          expDrop: 18,
          position: position,
          size: Vector2.all(26),
        );

  @override
  void render(Canvas canvas) {
    if (isHitFlashing) {
      canvas.saveLayer(null, Paint()..colorFilter = ColorFilter.mode(Color(0xFFFF0000), BlendMode.modulate));
    }
    SpritePainter.drawShadowPhantom(canvas, size, animTime);
    if (isHitFlashing) canvas.restore();
    renderHealthBar(canvas);
  }
}
