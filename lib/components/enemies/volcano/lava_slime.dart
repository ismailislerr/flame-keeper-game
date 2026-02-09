import 'dart:ui';
import 'package:flame/components.dart';
import '../../../utils/sprite_painter.dart';
import '../enemy.dart';

class LavaSlime extends Enemy {
  LavaSlime({required Vector2 position})
      : super(
          health: 45,
          speed: 35,
          damage: 12,
          attackCooldown: 1.2,
          aiType: EnemyAI.chase,
          seedDrop: 4,
          expDrop: 14,
          position: position,
          size: Vector2.all(24),
        );

  @override
  void render(Canvas canvas) {
    if (isHitFlashing) {
      canvas.saveLayer(null, Paint()..colorFilter = ColorFilter.mode(Color(0xFFFF0000), BlendMode.modulate));
    }
    SpritePainter.drawLavaSlime(canvas, size, animTime);
    if (isHitFlashing) canvas.restore();
    renderHealthBar(canvas);
  }
}
