import '../../game/constants.dart';
import '../../game/game_state.dart';
import '../../utils/math_utils.dart';

class ItemFactory {
  static ItemData generatePotion() {
    if (MathUtils.chance(0.6)) {
      return ItemData(
        name: 'Sağlık İksiri',
        description: 'Sağlığı 30 yeniler',
        type: ItemType.healthPotion,
        rarity: Rarity.common,
        value: 30,
      );
    } else {
      return ItemData(
        name: 'Enerji İksiri',
        description: 'Enerjiyi 25 yeniler',
        type: ItemType.energyPotion,
        rarity: Rarity.common,
        value: 25,
      );
    }
  }

  static RuneData generateRune() {
    final rarity = _rollRarity();
    final type = MathUtils.randomChoice(RuneType.values);
    final value = _runeValue(rarity, type);
    final name = _runeName(type, rarity);
    final desc = _runeDescription(type, value);

    return RuneData(
      name: name,
      description: desc,
      type: type,
      rarity: rarity,
      value: value,
    );
  }

  static ItemData generateRandomItem() {
    if (MathUtils.chance(0.6)) {
      return generatePotion();
    } else {
      final rune = generateRune();
      return ItemData(
        name: rune.name,
        description: rune.description,
        type: ItemType.healthPotion, // placeholder type
        rarity: rune.rarity,
        value: rune.value,
      );
    }
  }

  static Rarity _rollRarity() {
    final roll = MathUtils.randomRange(0, 1);
    if (roll < GameConstants.dropChanceLegendary) return Rarity.legendary;
    if (roll < GameConstants.dropChanceLegendary + GameConstants.dropChanceEpic) return Rarity.epic;
    if (roll < GameConstants.dropChanceLegendary + GameConstants.dropChanceEpic + GameConstants.dropChanceRare) return Rarity.rare;
    if (roll < GameConstants.dropChanceLegendary + GameConstants.dropChanceEpic + GameConstants.dropChanceRare + GameConstants.dropChanceUncommon) return Rarity.uncommon;
    return Rarity.common;
  }

  static double _runeValue(Rarity rarity, RuneType type) {
    final baseValue = switch (type) {
      RuneType.attack => 5.0,
      RuneType.health => 15.0,
      RuneType.energy => 10.0,
      RuneType.speed => 8.0,
      RuneType.critChance => 0.05,
    };

    final multiplier = switch (rarity) {
      Rarity.common => 1.0,
      Rarity.uncommon => 1.5,
      Rarity.rare => 2.0,
      Rarity.epic => 3.0,
      Rarity.legendary => 5.0,
    };

    return baseValue * multiplier;
  }

  static String _runeName(RuneType type, Rarity rarity) {
    final prefix = switch (rarity) {
      Rarity.common => '',
      Rarity.uncommon => 'Gelişmiş ',
      Rarity.rare => 'Nadir ',
      Rarity.epic => 'Destansı ',
      Rarity.legendary => 'Efsanevi ',
    };

    final suffix = switch (type) {
      RuneType.attack => 'Ateş Rünü',
      RuneType.health => 'Yaşam Rünü',
      RuneType.energy => 'Enerji Rünü',
      RuneType.speed => 'Hız Rünü',
      RuneType.critChance => 'Kritik Rünü',
    };

    return '$prefix$suffix';
  }

  static String _runeDescription(RuneType type, double value) {
    return switch (type) {
      RuneType.attack => 'Saldırı gücü +${value.toInt()}',
      RuneType.health => 'Maksimum sağlık +${value.toInt()}',
      RuneType.energy => 'Maksimum enerji +${value.toInt()}',
      RuneType.speed => 'Hareket hızı +${value.toInt()}',
      RuneType.critChance => 'Kritik şans +${(value * 100).toInt()}%',
    };
  }
}
