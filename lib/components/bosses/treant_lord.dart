import 'dart:ui';
import 'package:flame/components.dart';
import '../../game/constants.dart';
import '../../utils/math_utils.dart';
import '../../utils/sprite_painter.dart';
import '../player/ignis.dart';
import 'boss.dart';

class TreantLord extends Boss {
  double _summonTimer = 0;

  TreantLord({required Vector2 position})
      : super(
          health: GameConstants.treantLordHealth,
          damage: 15,
          speed: 25,
          bossName: 'Ancient Treant Lord',
          seedDrop: 50,
          expDrop: 100,
          position: position,
          size: Vector2(64, 72),
        );

  @override
  void bossAI(double dt, Ignis player, double dist) {
    // Move towards player slowly
    if (dist > 60) {
      final dir = MathUtils.directionTo(position, player.position);
      position += dir * (speed + phase * 10) * dt;
    }

    if (dist < 70) {
      attack(player);
    }

    // Summon vines periodically in phase 1+
    if (phase >= 1) {
      _summonTimer -= dt;
      if (_summonTimer <= 0) {
        _summonTimer = 4.0 - phase;
        game.spawnEnemyProjectile(
          position + MathUtils.randomDirection() * 40,
          MathUtils.directionTo(position, player.position),
          damage * 0.5,
        );
      }
    }

    // AOE attack in phase 2
    if (phase >= 2 && (_summonTimer * 10).toInt() % 30 == 0) {
      rangedAttack(player);
    }
  }

  @override
  void render(Canvas canvas) {
    if (isHitFlashing) {
      canvas.saveLayer(null, Paint()..colorFilter = ColorFilter.mode(Color(0xFFFF0000), BlendMode.modulate));
    }
    SpritePainter.drawTreantLord(canvas, size, animTime);
    if (isHitFlashing) canvas.restore();
    renderBossHealthBar(canvas);
  }
}
