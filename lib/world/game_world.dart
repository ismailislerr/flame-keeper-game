import 'package:flame/components.dart';
import '../game/constants.dart';
import '../game/flame_keeper_game.dart';
import 'room.dart';
import 'room_generator.dart';
import 'biomes/biome.dart';
import 'biomes/village_hub.dart';
import 'door_portal.dart';

class GameWorld extends World with HasGameReference<FlameKeeperGame> {
  Room? currentRoom;
  List<RoomData>? currentLevelRooms;
  int currentRoomIndex = 0;
  final List<Component> _activeEnemies = [];

  @override
  Future<void> onLoad() async {
    // Will be populated when game starts
  }

  void loadVillage() {
    _clearRoom();
    final roomData = RoomGenerator.generateRoom(BiomeType.village, isStartRoom: true);
    currentRoom = Room(
      tiles: roomData.tiles,
      biome: BiomeType.village,
      isStartRoom: true,
      enemySpawnPoints: roomData.enemySpawnPoints,
      doorPositions: roomData.doorPositions,
    );
    currentRoom!.cleared = true;
    add(currentRoom!);

    // Spawn portals
    for (final portal in VillageHub.createPortals()) {
      add(portal);
      _activeEnemies.add(portal); // track for cleanup
    }

    // Spawn NPCs
    game.spawnVillageNpcs();
  }

  void loadLevel(BiomeType biome, int levelNum) {
    _clearRoom();
    currentLevelRooms = RoomGenerator.generateLevel(biome, 4 + levelNum);
    currentRoomIndex = 0;
    _loadRoom(biome);
  }

  void _loadRoom(BiomeType biome) {
    _clearRoom();
    if (currentLevelRooms == null || currentRoomIndex >= currentLevelRooms!.length) return;

    final roomData = currentLevelRooms![currentRoomIndex];
    final isBossRoom = currentRoomIndex == currentLevelRooms!.length - 1;
    final isStartRoom = currentRoomIndex == 0;

    currentRoom = Room(
      tiles: roomData.tiles,
      biome: biome,
      isBossRoom: isBossRoom,
      isStartRoom: isStartRoom,
      enemySpawnPoints: roomData.enemySpawnPoints,
      doorPositions: roomData.doorPositions,
    );
    add(currentRoom!);

    // Spawn enemies
    if (isBossRoom) {
      final bossPos = Vector2(
        GameConstants.roomWidth * GameConstants.tileSize / 2,
        GameConstants.roomHeight * GameConstants.tileSize / 3,
      );
      final boss = BiomeFactory.spawnBoss(biome, bossPos);
      add(boss);
      _activeEnemies.add(boss);
    } else if (!isStartRoom) {
      for (final spawnPoint in roomData.enemySpawnPoints) {
        final enemy = BiomeFactory.spawnEnemy(biome, spawnPoint);
        add(enemy);
        _activeEnemies.add(enemy);
      }
    }

    // Place player at start
    game.player.position = Vector2(
      GameConstants.roomWidth * GameConstants.tileSize / 2,
      GameConstants.roomHeight * GameConstants.tileSize * 0.7,
    );
  }

  void nextRoom() {
    if (currentLevelRooms == null) return;
    currentRoomIndex++;
    if (currentRoomIndex < currentLevelRooms!.length) {
      _loadRoom(game.gameState.currentBiome);
    } else {
      // Level complete - return to village
      game.onLevelComplete();
    }
  }

  void onRoomCleared() {
    currentRoom?.cleared = true;
    // Spawn door portal to next room
    if (currentRoom != null && currentLevelRooms != null) {
      final doorPos = Vector2(
        GameConstants.roomWidth * GameConstants.tileSize / 2,
        GameConstants.tileSize * 2,
      );
      final portal = DoorPortal(position: doorPos);
      add(portal);
      _activeEnemies.add(portal);
    }
  }

  void _clearRoom() {
    for (final enemy in _activeEnemies) {
      enemy.removeFromParent();
    }
    _activeEnemies.clear();
    currentRoom?.removeFromParent();
    currentRoom = null;
  }

  bool get hasActiveEnemies => _activeEnemies.any((e) {
    if (e is! PositionComponent) return false;
    return e.isMounted;
  });
}
