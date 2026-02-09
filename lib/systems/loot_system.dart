import '../game/constants.dart';
import '../game/game_state.dart';
import '../components/items/item.dart';
import '../utils/math_utils.dart';

class LootSystem {
  static void processItemPickup(GameState state, Rarity rarity) {
    if (MathUtils.chance(0.5)) {
      // Potion
      final potion = ItemFactory.generatePotion();
      _addToInventory(state, potion);
    } else {
      // Rune
      final rune = ItemFactory.generateRune();
      state.inventory.add(ItemData(
        name: rune.name,
        description: rune.description,
        type: ItemType.healthPotion,
        rarity: rune.rarity,
        value: rune.value,
      ));
    }
  }

  static void _addToInventory(GameState state, ItemData item) {
    // Check for existing stacks
    final existing = state.inventory.where((i) => i.name == item.name).toList();
    if (existing.isNotEmpty) {
      existing.first.quantity += item.quantity;
    } else {
      state.inventory.add(item);
    }
  }

  static void usePotion(GameState state, int index) {
    if (index >= state.inventory.length) return;
    final item = state.inventory[index];

    switch (item.type) {
      case ItemType.healthPotion:
        state.heal(item.value);
        break;
      case ItemType.energyPotion:
        state.restoreEnergy(item.value);
        break;
      case ItemType.seed:
        break;
    }

    item.quantity--;
    if (item.quantity <= 0) {
      state.inventory.removeAt(index);
    }
  }

  static void equipRune(GameState state, RuneData rune) {
    if (state.equippedRunes.length >= 3) return; // max 3 runes
    state.equippedRunes.add(rune);
  }

  static void unequipRune(GameState state, int index) {
    if (index >= state.equippedRunes.length) return;
    state.equippedRunes.removeAt(index);
  }

  static int shopPrice(Rarity rarity) {
    return switch (rarity) {
      Rarity.common => 10,
      Rarity.uncommon => 25,
      Rarity.rare => 50,
      Rarity.epic => 100,
      Rarity.legendary => 250,
    };
  }
}
