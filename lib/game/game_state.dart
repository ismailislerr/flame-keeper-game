import 'constants.dart';

class GameState {
  // Player stats
  double health = GameConstants.playerMaxHealth;
  double maxHealth = GameConstants.playerMaxHealth;
  double energy = GameConstants.playerMaxEnergy;
  double maxEnergy = GameConstants.playerMaxEnergy;
  int seeds = 0;
  int playerLevel = 1;
  int experience = 0;

  // Progression
  BiomeType currentBiome = BiomeType.village;
  int currentLevel = 0; // 0 = hub, 1-3 = levels, 4 = boss
  int roomIndex = 0;
  bool isInBossRoom = false;

  // Skill tree points
  int skillPoints = 0;
  Map<SkillTreePath, int> skillTreeLevels = {
    SkillTreePath.fire: 0,
    SkillTreePath.endurance: 0,
    SkillTreePath.agility: 0,
  };

  // Unlocked biomes
  Set<BiomeType> unlockedBiomes = {BiomeType.village, BiomeType.forest};
  Set<BiomeType> defeatedBosses = {};

  // Inventory
  List<ItemData> inventory = [];
  List<RuneData> equippedRunes = [];

  // Stats from skill tree
  double get bonusDamage => (skillTreeLevels[SkillTreePath.fire] ?? 0) * 5.0;
  double get bonusHealth => (skillTreeLevels[SkillTreePath.endurance] ?? 0) * 10.0;
  double get bonusSpeed => (skillTreeLevels[SkillTreePath.agility] ?? 0) * 8.0;

  // Rune bonuses
  double get runeBonusDamage => equippedRunes
      .where((r) => r.type == RuneType.attack)
      .fold(0.0, (sum, r) => sum + r.value);
  double get runeBonusHealth => equippedRunes
      .where((r) => r.type == RuneType.health)
      .fold(0.0, (sum, r) => sum + r.value);
  double get runeBonusEnergy => equippedRunes
      .where((r) => r.type == RuneType.energy)
      .fold(0.0, (sum, r) => sum + r.value);

  int expForNextLevel() => playerLevel * 100;

  bool addExperience(int amount) {
    experience += amount;
    if (experience >= expForNextLevel()) {
      experience -= expForNextLevel();
      playerLevel++;
      skillPoints++;
      return true; // leveled up
    }
    return false;
  }

  void heal(double amount) {
    health = (health + amount).clamp(0, maxHealth + bonusHealth + runeBonusHealth);
  }

  void restoreEnergy(double amount) {
    energy = (energy + amount).clamp(0, maxEnergy + runeBonusEnergy);
  }

  void takeDamage(double amount) {
    health = (health - amount).clamp(0, maxHealth + bonusHealth + runeBonusHealth);
  }

  bool get isDead => health <= 0;

  void reset() {
    health = maxHealth + bonusHealth + runeBonusHealth;
    energy = maxEnergy + runeBonusEnergy;
    currentLevel = 0;
    roomIndex = 0;
    isInBossRoom = false;
    currentBiome = BiomeType.village;
  }
}

class ItemData {
  final String name;
  final String description;
  final ItemType type;
  final Rarity rarity;
  final double value;
  int quantity;

  ItemData({
    required this.name,
    required this.description,
    required this.type,
    required this.rarity,
    required this.value,
    this.quantity = 1,
  });
}

class RuneData {
  final String name;
  final String description;
  final RuneType type;
  final Rarity rarity;
  final double value;

  RuneData({
    required this.name,
    required this.description,
    required this.type,
    required this.rarity,
    required this.value,
  });
}

enum ItemType { healthPotion, energyPotion, seed }

enum RuneType { attack, health, energy, speed, critChance }
