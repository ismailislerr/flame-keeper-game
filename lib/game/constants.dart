import 'dart:ui';

class GameConstants {
  // Screen & World
  static const double gameWidth = 800;
  static const double gameHeight = 600;
  static const double tileSize = 32;
  static const int roomWidth = 25;
  static const int roomHeight = 19;

  // Player
  static const double playerSpeed = 120;
  static const double playerMaxHealth = 100;
  static const double playerMaxEnergy = 100;
  static const double energyRegenRate = 5; // per second
  static const double playerSize = 28;
  static const double dashSpeed = 300;
  static const double dashDuration = 0.2;
  static const double dashCooldown = 1.0;
  static const double iFrameDuration = 0.3;

  // Combat
  static const double punchDamage = 10;
  static const double punchRange = 40;
  static const double punchComboWindow = 0.5;
  static const double fireballDamage = 25;
  static const double fireballSpeed = 200;
  static const double fireballCost = 15;
  static const double flameWaveDamage = 35;
  static const double flameWaveCost = 25;
  static const double flameWaveRadius = 80;
  static const double fireShieldDuration = 3.0;
  static const double fireShieldCost = 30;
  static const double groundSlamDamage = 40;
  static const double groundSlamCost = 35;
  static const double groundSlamRadius = 100;

  // Enemy base stats
  static const double slimeHealth = 30;
  static const double slimeSpeed = 40;
  static const double slimeDamage = 5;
  static const double wolfHealth = 50;
  static const double wolfSpeed = 80;
  static const double wolfDamage = 10;

  // Boss stats
  static const double treantLordHealth = 500;
  static const double frostDragonHealth = 750;
  static const double magmaTitanHealth = 1000;
  static const double shadowLordHealth = 1500;

  // Loot
  static const double dropChanceCommon = 0.4;
  static const double dropChanceUncommon = 0.25;
  static const double dropChanceRare = 0.15;
  static const double dropChanceEpic = 0.08;
  static const double dropChanceLegendary = 0.02;

  // Colors - Ignis
  static const Color ignisCore = Color(0xFFFF6600);
  static const Color ignisOuter = Color(0xFFFFAA00);
  static const Color ignisGlow = Color(0xFFFFDD44);
  static const Color ignisHot = Color(0xFFFFFFCC);

  // Colors - Biomes
  static const Color forestGreen = Color(0xFF2D5A27);
  static const Color forestDark = Color(0xFF1A3A15);
  static const Color iceBlue = Color(0xFF88CCFF);
  static const Color iceDark = Color(0xFF4488BB);
  static const Color volcanoRed = Color(0xFFCC3300);
  static const Color volcanoDark = Color(0xFF661A00);
  static const Color darkPurple = Color(0xFF330066);
  static const Color darkBlack = Color(0xFF110022);
  static const Color villageWarm = Color(0xFF8B7355);

  // Colors - UI
  static const Color healthRed = Color(0xFFFF3333);
  static const Color energyBlue = Color(0xFF3399FF);
  static const Color seedGold = Color(0xFFFFD700);
  static const Color uiBg = Color(0xCC000000);
  static const Color uiBorder = Color(0xFF555555);

  // Rarity Colors
  static const Color rarityCommon = Color(0xFFAAAAAA);
  static const Color rarityUncommon = Color(0xFF55FF55);
  static const Color rarityRare = Color(0xFF5555FF);
  static const Color rarityEpic = Color(0xFFAA00FF);
  static const Color rarityLegendary = Color(0xFFFFAA00);
}

enum BiomeType { village, forest, ice, volcano, dark }

enum Rarity { common, uncommon, rare, epic, legendary }

enum GameScreen { mainMenu, playing, paused, gameOver, inventory, skillTree, dialog }

enum EnemyType {
  shadowSlime, darkVine, shadowWolf, corruptedTreant,
  iceWisp, frostGolem, snowBat,
  lavaSlime, fireImp, rockGuardian,
  shadowPhantom, darkKnight, voidMage,
}

enum BossType { treantLord, frostDragon, magmaTitan, shadowLordNyx }

enum SkillType { punch, fireball, flameWave, fireShield, groundSlam, dash }

enum SkillTreePath { fire, endurance, agility }
