import 'dart:ui';
import 'package:flame/components.dart';
import '../../../game/constants.dart';
import '../../../utils/sprite_painter.dart';
import '../enemy.dart';

class DarkVine extends Enemy {
  DarkVine({required Vector2 position})
      : super(
          health: 25,
          speed: 0,
          damage: 8,
          attackCooldown: 2.0,
          aiType: EnemyAI.stationary,
          seedDrop: 2,
          expDrop: 6,
          position: position,
          size: Vector2.all(28),
        );

  @override
  void render(Canvas canvas) {
    if (isHitFlashing) {
      canvas.saveLayer(null, Paint()..colorFilter = ColorFilter.mode(Color(0xFFFF0000), BlendMode.modulate));
    }
    SpritePainter.drawDarkVine(canvas, size, animTime);
    if (isHitFlashing) canvas.restore();
    renderHealthBar(canvas);
  }
}
