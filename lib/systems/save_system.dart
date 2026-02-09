import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../game/constants.dart';
import '../game/game_state.dart';

class SaveSystem {
  static const String _saveKey = 'flame_keeper_save';

  static Future<void> save(GameState state) async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'health': state.health,
      'maxHealth': state.maxHealth,
      'energy': state.energy,
      'maxEnergy': state.maxEnergy,
      'seeds': state.seeds,
      'playerLevel': state.playerLevel,
      'experience': state.experience,
      'skillPoints': state.skillPoints,
      'currentBiome': state.currentBiome.index,
      'currentLevel': state.currentLevel,
      'skillTreeLevels': {
        'fire': state.skillTreeLevels[SkillTreePath.fire],
        'endurance': state.skillTreeLevels[SkillTreePath.endurance],
        'agility': state.skillTreeLevels[SkillTreePath.agility],
      },
      'unlockedBiomes': state.unlockedBiomes.map((b) => b.index).toList(),
      'defeatedBosses': state.defeatedBosses.map((b) => b.index).toList(),
      'inventory': state.inventory.map((item) => {
        'name': item.name,
        'description': item.description,
        'type': item.type.index,
        'rarity': item.rarity.index,
        'value': item.value,
        'quantity': item.quantity,
      }).toList(),
      'equippedRunes': state.equippedRunes.map((rune) => {
        'name': rune.name,
        'description': rune.description,
        'type': rune.type.index,
        'rarity': rune.rarity.index,
        'value': rune.value,
      }).toList(),
    };
    await prefs.setString(_saveKey, jsonEncode(data));
  }

  static Future<GameState?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_saveKey);
    if (jsonStr == null) return null;

    try {
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      final state = GameState();
      state.health = (data['health'] as num).toDouble();
      state.maxHealth = (data['maxHealth'] as num).toDouble();
      state.energy = (data['energy'] as num).toDouble();
      state.maxEnergy = (data['maxEnergy'] as num).toDouble();
      state.seeds = data['seeds'] as int;
      state.playerLevel = data['playerLevel'] as int;
      state.experience = data['experience'] as int;
      state.skillPoints = data['skillPoints'] as int;
      state.currentBiome = BiomeType.values[data['currentBiome'] as int];
      state.currentLevel = data['currentLevel'] as int;

      final skillTree = data['skillTreeLevels'] as Map<String, dynamic>;
      state.skillTreeLevels[SkillTreePath.fire] = skillTree['fire'] as int;
      state.skillTreeLevels[SkillTreePath.endurance] = skillTree['endurance'] as int;
      state.skillTreeLevels[SkillTreePath.agility] = skillTree['agility'] as int;

      state.unlockedBiomes = (data['unlockedBiomes'] as List)
          .map((i) => BiomeType.values[i as int])
          .toSet();
      state.defeatedBosses = (data['defeatedBosses'] as List)
          .map((i) => BiomeType.values[i as int])
          .toSet();

      state.inventory = (data['inventory'] as List).map((item) {
        final m = item as Map<String, dynamic>;
        return ItemData(
          name: m['name'] as String,
          description: m['description'] as String,
          type: ItemType.values[m['type'] as int],
          rarity: Rarity.values[m['rarity'] as int],
          value: (m['value'] as num).toDouble(),
          quantity: m['quantity'] as int,
        );
      }).toList();

      state.equippedRunes = (data['equippedRunes'] as List).map((rune) {
        final m = rune as Map<String, dynamic>;
        return RuneData(
          name: m['name'] as String,
          description: m['description'] as String,
          type: RuneType.values[m['type'] as int],
          rarity: Rarity.values[m['rarity'] as int],
          value: (m['value'] as num).toDouble(),
        );
      }).toList();

      return state;
    } catch (e) {
      return null;
    }
  }

  static Future<void> deleteSave() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_saveKey);
  }

  static Future<bool> hasSave() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_saveKey);
  }
}
