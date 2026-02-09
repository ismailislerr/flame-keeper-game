import 'dart:ui';
import 'package:flame/components.dart';
import '../../../utils/sprite_painter.dart';
import '../enemy.dart';

class DarkKnight extends Enemy {
  DarkKnight({required Vector2 position})
      : super(
          health: 150,
          speed: 40,
          damage: 25,
          attackCooldown: 1.8,
          aiType: EnemyAI.chase,
          seedDrop: 10,
          expDrop: 35,
          position: position,
          size: Vector2.all(30),
        );

  @override
  void render(Canvas canvas) {
    if (isHitFlashing) {
      canvas.saveLayer(null, Paint()..colorFilter = ColorFilter.mode(Color(0xFFFF0000), BlendMode.modulate));
    }
    SpritePainter.drawDarkKnight(canvas, size, animTime);
    if (isHitFlashing) canvas.restore();
    renderHealthBar(canvas);
  }
}
