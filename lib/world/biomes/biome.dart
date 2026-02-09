import 'package:flame/components.dart';
import '../../game/constants.dart';
import '../../utils/math_utils.dart';
import '../../components/enemies/enemy.dart';
import '../../components/enemies/forest/shadow_slime.dart';
import '../../components/enemies/forest/dark_vine.dart';
import '../../components/enemies/forest/shadow_wolf.dart';
import '../../components/enemies/forest/corrupted_treant.dart';
import '../../components/enemies/ice/ice_wisp.dart';
import '../../components/enemies/ice/frost_golem.dart';
import '../../components/enemies/ice/snow_bat.dart';
import '../../components/enemies/volcano/lava_slime.dart';
import '../../components/enemies/volcano/fire_imp.dart';
import '../../components/enemies/volcano/rock_guardian.dart';
import '../../components/enemies/dark/shadow_phantom.dart';
import '../../components/enemies/dark/dark_knight.dart';
import '../../components/enemies/dark/void_mage.dart';
import '../../components/bosses/boss.dart';
import '../../components/bosses/treant_lord.dart';
import '../../components/bosses/frost_dragon.dart';
import '../../components/bosses/magma_titan.dart';
import '../../components/bosses/shadow_lord_nyx.dart';

class BiomeFactory {
  static Enemy spawnEnemy(BiomeType biome, Vector2 position) {
    switch (biome) {
      case BiomeType.forest:
        return _spawnForestEnemy(position);
      case BiomeType.ice:
        return _spawnIceEnemy(position);
      case BiomeType.volcano:
        return _spawnVolcanoEnemy(position);
      case BiomeType.dark:
        return _spawnDarkEnemy(position);
      case BiomeType.village:
        return ShadowSlime(position: position); // shouldn't happen
    }
  }

  static Enemy _spawnForestEnemy(Vector2 position) {
    final roll = MathUtils.randomRange(0, 1);
    if (roll < 0.35) return ShadowSlime(position: position);
    if (roll < 0.55) return DarkVine(position: position);
    if (roll < 0.80) return ShadowWolf(position: position);
    return CorruptedTreant(position: position);
  }

  static Enemy _spawnIceEnemy(Vector2 position) {
    final roll = MathUtils.randomRange(0, 1);
    if (roll < 0.35) return IceWisp(position: position);
    if (roll < 0.65) return SnowBat(position: position);
    return FrostGolem(position: position);
  }

  static Enemy _spawnVolcanoEnemy(Vector2 position) {
    final roll = MathUtils.randomRange(0, 1);
    if (roll < 0.35) return LavaSlime(position: position);
    if (roll < 0.65) return FireImp(position: position);
    return RockGuardian(position: position);
  }

  static Enemy _spawnDarkEnemy(Vector2 position) {
    final roll = MathUtils.randomRange(0, 1);
    if (roll < 0.35) return ShadowPhantom(position: position);
    if (roll < 0.65) return DarkKnight(position: position);
    return VoidMage(position: position);
  }

  static Boss spawnBoss(BiomeType biome, Vector2 position) {
    switch (biome) {
      case BiomeType.forest:
        return TreantLord(position: position);
      case BiomeType.ice:
        return FrostDragon(position: position);
      case BiomeType.volcano:
        return MagmaTitan(position: position);
      case BiomeType.dark:
        return ShadowLordNyx(position: position);
      case BiomeType.village:
        return TreantLord(position: position);
    }
  }
}
