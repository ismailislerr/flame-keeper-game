import 'package:flame/components.dart';
import '../game/constants.dart';
import '../game/flame_keeper_game.dart';
import '../utils/math_utils.dart';
import '../components/enemies/enemy.dart';
import '../components/bosses/boss.dart';

class CombatSystem {
  static void processPunch(FlameKeeperGame game, int comboHit) {
    final player = game.player;
    final damage = _calculatePunchDamage(game, comboHit);
    final range = GameConstants.punchRange;

    // Find enemies in range
    final targets = game.gameWorld.children.whereType<Enemy>().where((enemy) {
      return MathUtils.distanceBetween(player.position, enemy.position) < range;
    });

    for (final enemy in targets) {
      enemy.takeDamage(damage);
      game.spawnDamageNumber(enemy.position, damage);

      // Knockback
      final dir = MathUtils.directionTo(player.position, enemy.position);
      enemy.position += dir * (5 + comboHit * 3);
    }

    // Also check bosses
    final bosses = game.gameWorld.children.whereType<Boss>().where((boss) {
      return MathUtils.distanceBetween(player.position, boss.position) < range;
    });

    for (final boss in bosses) {
      boss.takeDamage(damage);
      game.spawnDamageNumber(boss.position, damage);
    }
  }

  static double _calculatePunchDamage(FlameKeeperGame game, int comboHit) {
    final baseDamage = GameConstants.punchDamage;
    final bonusDamage = game.gameState.bonusDamage + game.gameState.runeBonusDamage;
    final comboMultiplier = 1.0 + (comboHit - 1) * 0.3; // 1.0, 1.3, 1.6
    return (baseDamage + bonusDamage) * comboMultiplier;
  }
}
