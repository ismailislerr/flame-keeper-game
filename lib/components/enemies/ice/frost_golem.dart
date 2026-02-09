import 'dart:ui';
import 'package:flame/components.dart';
import '../../../utils/sprite_painter.dart';
import '../enemy.dart';

class FrostGolem extends Enemy {
  FrostGolem({required Vector2 position})
      : super(
          health: 100,
          speed: 30,
          damage: 18,
          attackCooldown: 2.0,
          aiType: EnemyAI.chase,
          seedDrop: 6,
          expDrop: 22,
          position: position,
          size: Vector2.all(30),
        );

  @override
  void render(Canvas canvas) {
    if (isHitFlashing) {
      canvas.saveLayer(null, Paint()..colorFilter = ColorFilter.mode(Color(0xFFFF0000), BlendMode.modulate));
    }
    SpritePainter.drawFrostGolem(canvas, size, animTime);
    if (isHitFlashing) canvas.restore();
    renderHealthBar(canvas);
  }
}
