import 'dart:ui';
import 'package:flame/components.dart';
import '../../game/constants.dart';
import '../../utils/math_utils.dart';
import '../../utils/sprite_painter.dart';
import '../player/ignis.dart';
import 'boss.dart';

class MagmaTitan extends Boss {
  double _slamTimer = 0;

  MagmaTitan({required Vector2 position})
      : super(
          health: GameConstants.magmaTitanHealth,
          damage: 25,
          speed: 20,
          bossName: 'Magma Titan',
          seedDrop: 100,
          expDrop: 200,
          position: position,
          size: Vector2(72, 80),
        );

  @override
  void bossAI(double dt, Ignis player, double dist) {
    _slamTimer -= dt;

    // Always slowly chase
    final dir = MathUtils.directionTo(position, player.position);
    position += dir * (speed + phase * 8) * dt;

    // Melee attack
    if (dist < 50) attack(player);

    // Ground slam
    if (_slamTimer <= 0) {
      _slamTimer = 3.0 - phase * 0.5;
      game.spawnGroundSlam(position.clone());
      game.triggerScreenShake(0.4, 6);
    }

    // Phase 2: lava projectiles
    if (phase >= 2 && (_slamTimer * 10).toInt() % 20 == 0) {
      for (int i = 0; i < 4 + phase * 2; i++) {
        final projDir = MathUtils.randomDirection();
        game.spawnEnemyProjectile(position.clone(), projDir, damage * 0.5);
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (isHitFlashing) {
      canvas.saveLayer(null, Paint()..colorFilter = ColorFilter.mode(Color(0xFFFF0000), BlendMode.modulate));
    }
    SpritePainter.drawMagmaTitan(canvas, size, animTime);
    if (isHitFlashing) canvas.restore();
    renderBossHealthBar(canvas);
  }
}
