import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'constants.dart';
import 'game_state.dart';
import '../components/player/ignis.dart';
import '../components/player/player_state.dart';
import '../components/enemies/enemy.dart';
import '../components/bosses/boss.dart';
import '../components/skills/fireball.dart';
import '../components/skills/flame_wave.dart';
import '../components/skills/fire_shield.dart';
import '../components/skills/ground_slam.dart';
import '../components/items/loot_drop.dart';
import '../components/items/item.dart';
import '../components/npcs/npc.dart';
import '../components/effects/damage_number.dart';
import '../components/effects/particle_effects.dart';
import '../components/effects/screen_effects.dart';
import '../world/game_world.dart';
import '../systems/combat_system.dart';
import '../systems/loot_system.dart';
import '../systems/save_system.dart';

class FlameKeeperGame extends FlameGame with HasCollisionDetection {
  late Ignis player;
  late GameWorld gameWorld;
  GameState gameState = GameState();
  GameScreen currentScreen = GameScreen.mainMenu;

  // Joystick input
  Vector2 joystickDirection = Vector2.zero();

  // Screen effects
  final ScreenShake screenShake = ScreenShake();
  final HitFlash hitFlash = HitFlash();

  // HUD update notifier
  final ValueNotifier<int> hudUpdateNotifier = ValueNotifier(0);
  int _hudCounter = 0;

  // NPC interaction
  NpcData? activeNpcData;
  final ValueNotifier<NpcData?> npcDataNotifier = ValueNotifier(null);

  // Room clear check
  double _roomCheckTimer = 0;

  @override
  Future<void> onLoad() async {
    gameWorld = GameWorld();
    add(gameWorld);

    final cameraComponent = CameraComponent(world: gameWorld);
    cameraComponent.viewfinder.anchor = Anchor.center;
    add(cameraComponent);

    player = Ignis();
    player.position = Vector2(
      GameConstants.roomWidth * GameConstants.tileSize / 2,
      GameConstants.roomHeight * GameConstants.tileSize / 2,
    );

    // Start at main menu
    currentScreen = GameScreen.mainMenu;
    overlays.add('mainMenu');
  }

  @override
  void update(double dt) {
    if (currentScreen != GameScreen.playing) return;
    super.update(dt);

    screenShake.update(dt);
    hitFlash.update(dt);

    // Update camera to follow player
    final cam = children.whereType<CameraComponent>().firstOrNull;
    if (cam != null) {
      cam.viewfinder.position = player.position + Vector2(screenShake.offsetX, screenShake.offsetY);
    }

    // Check room clear
    _roomCheckTimer += dt;
    if (_roomCheckTimer > 0.5) {
      _roomCheckTimer = 0;
      _checkRoomClear();
      _updateHud();
    }

    // Check enemy projectile collisions with player
    _checkProjectileCollisions();
  }

  void _checkRoomClear() {
    if (gameWorld.currentRoom != null && !gameWorld.currentRoom!.cleared) {
      if (!gameWorld.hasActiveEnemies) {
        gameWorld.onRoomCleared();
      }
    }
  }

  void _checkProjectileCollisions() {
    final projectiles = gameWorld.children.whereType<EnemyProjectile>().toList();
    for (final proj in projectiles) {
      final dist = (proj.position - player.position).length;
      if (dist < 20) {
        player.takeDamage(proj.damage);
        proj.removeFromParent();
      }
    }
  }

  void _updateHud() {
    _hudCounter++;
    hudUpdateNotifier.value = _hudCounter;
  }

  // ── Input ─────────────────────────────────────────────────
  void setJoystickDirection(double dx, double dy) {
    joystickDirection = Vector2(dx, dy);
  }

  // ── Game Flow ─────────────────────────────────────────────
  void startNewGame() {
    gameState = GameState();
    _startPlaying();
    gameWorld.loadVillage();
    gameWorld.add(player);
  }

  void loadGame() async {
    final loaded = await SaveSystem.load();
    if (loaded != null) {
      gameState = loaded;
      _startPlaying();
      gameWorld.loadVillage();
      gameWorld.add(player);
    } else {
      startNewGame();
    }
  }

  void saveGame() async {
    await SaveSystem.save(gameState);
  }

  void _startPlaying() {
    currentScreen = GameScreen.playing;
    overlays.remove('mainMenu');
    overlays.remove('gameOver');
    overlays.remove('pauseMenu');
    overlays.remove('inventory');
    overlays.remove('skillTree');
    overlays.remove('dialog');
    overlays.add('hud');
    player.position = Vector2(
      GameConstants.roomWidth * GameConstants.tileSize / 2,
      GameConstants.roomHeight * GameConstants.tileSize / 2,
    );
  }

  void pauseGame() {
    currentScreen = GameScreen.paused;
    overlays.add('pauseMenu');
  }

  void resumeGame() {
    currentScreen = GameScreen.playing;
    overlays.remove('pauseMenu');
  }

  void returnToMainMenu() {
    currentScreen = GameScreen.mainMenu;
    overlays.clear();
    overlays.add('mainMenu');
    player.removeFromParent();
    gameWorld.children.whereType<PositionComponent>().toList().forEach((c) {
      if (c != gameWorld.currentRoom) c.removeFromParent();
    });
  }

  void showInventory() {
    currentScreen = GameScreen.inventory;
    overlays.remove('pauseMenu');
    overlays.add('inventory');
  }

  void hideInventory() {
    overlays.remove('inventory');
    currentScreen = GameScreen.paused;
    overlays.add('pauseMenu');
  }

  void showSkillTree() {
    currentScreen = GameScreen.skillTree;
    overlays.remove('pauseMenu');
    overlays.add('skillTree');
  }

  void hideSkillTree() {
    overlays.remove('skillTree');
    currentScreen = GameScreen.paused;
    overlays.add('pauseMenu');
  }

  // ── NPC Interaction ───────────────────────────────────────
  void showNpcInteraction(NpcData data) {
    activeNpcData = data;
    npcDataNotifier.value = data;
    currentScreen = GameScreen.dialog;
    overlays.add('dialog');
  }

  void hideNpcInteraction() {
    activeNpcData = null;
    npcDataNotifier.value = null;
    currentScreen = GameScreen.playing;
    overlays.remove('dialog');
  }

  void spawnVillageNpcs() {
    final npcs = Npc.villageNpcs();
    final positions = [
      Vector2(300, 200),
      Vector2(500, 200),
      Vector2(300, 400),
      Vector2(500, 400),
    ];
    for (int i = 0; i < npcs.length && i < positions.length; i++) {
      gameWorld.add(Npc(data: npcs[i], position: positions[i]));
    }
  }

  // ── Level Management ──────────────────────────────────────
  void enterBiome(BiomeType biome, int level) {
    gameState.currentBiome = biome;
    gameState.currentLevel = level;
    gameWorld.loadLevel(biome, level);
    player.position = Vector2(
      GameConstants.roomWidth * GameConstants.tileSize / 2,
      GameConstants.roomHeight * GameConstants.tileSize * 0.7,
    );
    if (!player.isMounted) gameWorld.add(player);
  }

  void onLevelComplete() {
    gameState.currentLevel = 0;
    gameWorld.loadVillage();
    player.position = Vector2(
      GameConstants.roomWidth * GameConstants.tileSize / 2,
      GameConstants.roomHeight * GameConstants.tileSize / 2,
    );
    if (!player.isMounted) gameWorld.add(player);
    saveGame();
  }

  void goToNextRoom() {
    gameWorld.nextRoom();
    if (!player.isMounted) gameWorld.add(player);
  }

  // ── Combat ────────────────────────────────────────────────
  void onPlayerPunch(int comboHit) {
    CombatSystem.processPunch(this, comboHit);
  }

  void spawnFireball(Vector2 position, Vector2 direction) {
    gameWorld.add(Fireball(position: position, direction: direction));
  }

  void spawnFlameWave(Vector2 position) {
    gameWorld.add(FlameWave(position: position));
  }

  void spawnFireShield() {
    gameWorld.add(FireShieldEffect());
  }

  void spawnGroundSlam(Vector2 position) {
    gameWorld.add(GroundSlam(position: position));
  }

  void spawnEnemyProjectile(Vector2 position, Vector2 direction, double damage) {
    gameWorld.add(EnemyProjectile(
      position: position,
      direction: direction,
      damage: damage,
    ));
  }

  // ── Effects ───────────────────────────────────────────────
  void spawnDamageNumber(Vector2 position, double damage) {
    gameWorld.add(DamageNumber(position: position.clone(), damage: damage));
  }

  void triggerScreenShake(double duration, double intensity) {
    screenShake.trigger(duration, intensity);
  }

  void onPlayerHit() {
    hitFlash.trigger();
    triggerScreenShake(0.1, 3);
    _spawnFireParticles(player.position, 5);
  }

  void _spawnFireParticles(Vector2 position, int count) {
    for (int i = 0; i < count; i++) {
      final vel = Vector2(
        (i - count / 2) * 15,
        -20 - i * 5.0,
      );
      gameWorld.add(FireParticle(
        position: position.clone(),
        velocity: vel,
        color: Color(0xFFFF6600),
      ));
    }
  }

  // ── Enemy Events ──────────────────────────────────────────
  void onEnemyKilled(Enemy enemy) {
    final leveled = gameState.addExperience(enemy.expDrop);
    if (leveled) {
      spawnDamageNumber(player.position + Vector2(0, -20), 0); // level up indicator
    }
    _spawnDeathEffect(enemy.position);
    _checkRoomClear();
    _updateHud();
  }

  void onBossDefeated(Boss boss) {
    gameState.addExperience(boss.expDrop);
    gameState.seeds += boss.seedDrop;
    gameState.defeatedBosses.add(gameState.currentBiome);

    // Unlock next biome
    switch (gameState.currentBiome) {
      case BiomeType.forest:
        gameState.unlockedBiomes.add(BiomeType.ice);
      case BiomeType.ice:
        gameState.unlockedBiomes.add(BiomeType.volcano);
      case BiomeType.volcano:
        gameState.unlockedBiomes.add(BiomeType.dark);
      case BiomeType.dark:
        // Game complete!
        break;
      case BiomeType.village:
        break;
    }

    _spawnDeathEffect(boss.position);
    triggerScreenShake(0.8, 10);
    _checkRoomClear();
    _updateHud();
  }

  void _spawnDeathEffect(Vector2 position) {
    gameWorld.add(DeathEffect(position: position.clone()));
    gameWorld.add(ExplosionEffect(position: position.clone()));
  }

  // ── Loot ──────────────────────────────────────────────────
  void spawnSeedDrop(Vector2 position, int amount) {
    gameWorld.add(SeedDrop(position: position, amount: amount));
  }

  void spawnItemDrop(Vector2 position) {
    final rarity = _rollRarity();
    gameWorld.add(LootDrop(position: position, rarity: rarity));
  }

  void onItemPickup(Rarity rarity) {
    LootSystem.processItemPickup(gameState, rarity);
    _updateHud();
  }

  Rarity _rollRarity() {
    final roll = (DateTime.now().millisecondsSinceEpoch % 100) / 100;
    if (roll < 0.02) return Rarity.legendary;
    if (roll < 0.10) return Rarity.epic;
    if (roll < 0.25) return Rarity.rare;
    if (roll < 0.50) return Rarity.uncommon;
    return Rarity.common;
  }

  // ── Death & Retry ─────────────────────────────────────────
  void onPlayerDeath() {
    currentScreen = GameScreen.gameOver;
    overlays.remove('hud');
    overlays.add('gameOver');
  }

  void retryFromVillage() {
    gameState.health = gameState.maxHealth + gameState.bonusHealth;
    gameState.energy = gameState.maxEnergy + gameState.runeBonusEnergy;
    gameState.seeds = (gameState.seeds * 0.7).toInt(); // Lose 30% seeds
    player.animState = PlayerAnimState.idle;
    player.combat.reset();
    _startPlaying();
    gameWorld.loadVillage();
    if (!player.isMounted) gameWorld.add(player);
  }
}

