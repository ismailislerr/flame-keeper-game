import 'dart:ui';
import 'package:flame/components.dart';
import '../../../utils/sprite_painter.dart';
import '../enemy.dart';

class CorruptedTreant extends Enemy {
  CorruptedTreant({required Vector2 position})
      : super(
          health: 80,
          speed: 25,
          damage: 15,
          attackCooldown: 1.5,
          aiType: EnemyAI.patrol,
          seedDrop: 6,
          expDrop: 20,
          position: position,
          size: Vector2.all(32),
        );

  @override
  void render(Canvas canvas) {
    if (isHitFlashing) {
      canvas.saveLayer(null, Paint()..colorFilter = ColorFilter.mode(Color(0xFFFF0000), BlendMode.modulate));
    }
    SpritePainter.drawCorruptedTreant(canvas, size, animTime);
    if (isHitFlashing) canvas.restore();
    renderHealthBar(canvas);
  }
}
