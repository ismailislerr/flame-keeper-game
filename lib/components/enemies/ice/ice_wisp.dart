import 'dart:ui';
import 'package:flame/components.dart';
import '../../../utils/sprite_painter.dart';
import '../enemy.dart';

class IceWisp extends Enemy {
  IceWisp({required Vector2 position})
      : super(
          health: 20,
          speed: 60,
          damage: 7,
          attackCooldown: 1.5,
          aiType: EnemyAI.ranged,
          seedDrop: 3,
          expDrop: 10,
          position: position,
          size: Vector2.all(22),
        );

  @override
  void render(Canvas canvas) {
    if (isHitFlashing) {
      canvas.saveLayer(null, Paint()..colorFilter = ColorFilter.mode(Color(0xFFFF0000), BlendMode.modulate));
    }
    SpritePainter.drawIceWisp(canvas, size, animTime);
    if (isHitFlashing) canvas.restore();
    renderHealthBar(canvas);
  }
}
