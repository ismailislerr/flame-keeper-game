import 'dart:ui';
import 'package:flame/components.dart';
import '../../../game/constants.dart';
import '../../../utils/sprite_painter.dart';
import '../enemy.dart';

class ShadowWolf extends Enemy {
  ShadowWolf({required Vector2 position})
      : super(
          health: GameConstants.wolfHealth,
          speed: GameConstants.wolfSpeed,
          damage: GameConstants.wolfDamage,
          attackCooldown: 0.8,
          aiType: EnemyAI.chase,
          seedDrop: 4,
          expDrop: 15,
          position: position,
          size: Vector2(30, 24),
        );

  @override
  void render(Canvas canvas) {
    if (isHitFlashing) {
      canvas.saveLayer(null, Paint()..colorFilter = ColorFilter.mode(Color(0xFFFF0000), BlendMode.modulate));
    }
    SpritePainter.drawShadowWolf(canvas, size, animTime);
    if (isHitFlashing) canvas.restore();
    renderHealthBar(canvas);
  }
}
