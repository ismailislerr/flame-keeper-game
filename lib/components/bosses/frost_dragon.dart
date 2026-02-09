import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../../game/constants.dart';
import '../../utils/math_utils.dart';
import '../../utils/sprite_painter.dart';
import '../player/ignis.dart';
import 'boss.dart';

class FrostDragon extends Boss {
  double _breathTimer = 0;
  double _flyTimer = 0;
  bool _isFlying = false;

  FrostDragon({required Vector2 position})
      : super(
          health: GameConstants.frostDragonHealth,
          damage: 20,
          speed: 45,
          bossName: 'Frost Dragon',
          seedDrop: 75,
          expDrop: 150,
          position: position,
          size: Vector2(72, 56),
        );

  @override
  void bossAI(double dt, Ignis player, double dist) {
    _breathTimer -= dt;
    _flyTimer -= dt;

    if (_isFlying) {
      // Circle around player
      final angle = animTime * 2;
      final targetX = player.position.x + cos(angle) * 120;
      final targetY = player.position.y + sin(angle) * 120;
      final dir = MathUtils.directionTo(position, Vector2(targetX, targetY));
      position += dir * speed * 1.5 * dt;

      if (_flyTimer <= 0) _isFlying = false;

      // Shoot while flying
      if (_breathTimer <= 0) {
        _breathTimer = 0.5;
        final attackDir = MathUtils.directionTo(position, player.position);
        game.spawnEnemyProjectile(position.clone(), attackDir, damage * 0.6);
      }
    } else {
      // Ground phase
      if (dist > 80) {
        final dir = MathUtils.directionTo(position, player.position);
        position += dir * speed * dt;
      }

      if (dist < 60) attack(player);

      // Ice breath
      if (_breathTimer <= 0 && dist < 200) {
        _breathTimer = 2.0 - phase * 0.3;
        final dir = MathUtils.directionTo(position, player.position);
        for (int i = -1; i <= 1; i++) {
          final spread = dir.clone()..rotate(i * 0.2);
          game.spawnEnemyProjectile(position.clone(), spread, damage * 0.4);
        }
      }

      // Start flying in phase 1+
      if (phase >= 1 && _flyTimer <= 0) {
        _flyTimer = 5.0;
        _isFlying = true;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (isHitFlashing) {
      canvas.saveLayer(null, Paint()..colorFilter = ColorFilter.mode(Color(0xFFFF0000), BlendMode.modulate));
    }
    SpritePainter.drawFrostDragon(canvas, size, animTime);
    if (isHitFlashing) canvas.restore();
    renderBossHealthBar(canvas);
  }
}
