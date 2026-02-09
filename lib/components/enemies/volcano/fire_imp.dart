import 'dart:ui';
import 'package:flame/components.dart';
import '../../../utils/sprite_painter.dart';
import '../enemy.dart';

class FireImp extends Enemy {
  FireImp({required Vector2 position})
      : super(
          health: 35,
          speed: 70,
          damage: 10,
          attackCooldown: 1.0,
          aiType: EnemyAI.ranged,
          seedDrop: 4,
          expDrop: 12,
          position: position,
          size: Vector2.all(24),
        );

  @override
  void render(Canvas canvas) {
    if (isHitFlashing) {
      canvas.saveLayer(null, Paint()..colorFilter = ColorFilter.mode(Color(0xFFFF0000), BlendMode.modulate));
    }
    SpritePainter.drawFireImp(canvas, size, animTime);
    if (isHitFlashing) canvas.restore();
    renderHealthBar(canvas);
  }
}
