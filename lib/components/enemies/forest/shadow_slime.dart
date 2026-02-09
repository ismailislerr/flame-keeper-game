import 'dart:ui';
import 'package:flame/components.dart';
import '../../../game/constants.dart';
import '../../../utils/sprite_painter.dart';
import '../enemy.dart';

class ShadowSlime extends Enemy {
  ShadowSlime({required Vector2 position})
      : super(
          health: GameConstants.slimeHealth,
          speed: GameConstants.slimeSpeed,
          damage: GameConstants.slimeDamage,
          aiType: EnemyAI.chase,
          seedDrop: 2,
          expDrop: 8,
          position: position,
          size: Vector2.all(24),
        );

  @override
  void render(Canvas canvas) {
    if (isHitFlashing) {
      canvas.saveLayer(null, Paint()..colorFilter = ColorFilter.mode(Color(0xFFFF0000), BlendMode.modulate));
    }
    SpritePainter.drawShadowSlime(canvas, size, animTime);
    if (isHitFlashing) canvas.restore();
    renderHealthBar(canvas);
  }
}
