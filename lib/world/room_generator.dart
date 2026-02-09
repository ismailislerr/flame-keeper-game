import 'dart:math';
import 'package:flame/components.dart';
import '../game/constants.dart';

class RoomGenerator {
  static final Random _rng = Random();

  static RoomData generateRoom(BiomeType biome, {bool isBossRoom = false, bool isStartRoom = false}) {
    final width = GameConstants.roomWidth;
    final height = GameConstants.roomHeight;

    // Initialize with walls
    final tiles = List.generate(height, (y) => List.generate(width, (x) => 1));

    // Carve out the room
    if (isBossRoom) {
      _generateBossRoom(tiles, width, height);
    } else if (isStartRoom) {
      _generateStartRoom(tiles, width, height);
    } else {
      _generateNormalRoom(tiles, width, height);
    }

    // Generate enemy spawn points
    final enemySpawns = <Vector2>[];
    if (!isStartRoom) {
      final numEnemies = isBossRoom ? 0 : 3 + _rng.nextInt(4);
      for (int i = 0; i < numEnemies; i++) {
        Vector2 pos;
        int attempts = 0;
        do {
          final x = 3 + _rng.nextInt(width - 6);
          final y = 3 + _rng.nextInt(height - 6);
          pos = Vector2(
            x * GameConstants.tileSize + GameConstants.tileSize / 2,
            y * GameConstants.tileSize + GameConstants.tileSize / 2,
          );
          attempts++;
        } while (tiles[pos.y ~/ GameConstants.tileSize][pos.x ~/ GameConstants.tileSize] == 1 && attempts < 20);

        if (attempts < 20) enemySpawns.add(pos);
      }
    }

    // Door positions
    final doors = <Vector2>[];
    // Top door
    doors.add(Vector2(width / 2 * GameConstants.tileSize, GameConstants.tileSize));
    // Bottom door
    doors.add(Vector2(width / 2 * GameConstants.tileSize, (height - 1) * GameConstants.tileSize));
    // Left door
    doors.add(Vector2(GameConstants.tileSize, height / 2 * GameConstants.tileSize));
    // Right door
    doors.add(Vector2((width - 1) * GameConstants.tileSize, height / 2 * GameConstants.tileSize));

    return RoomData(
      tiles: tiles,
      enemySpawnPoints: enemySpawns,
      doorPositions: doors,
    );
  }

  static void _generateNormalRoom(List<List<int>> tiles, int width, int height) {
    // Clear main area
    for (int y = 1; y < height - 1; y++) {
      for (int x = 1; x < width - 1; x++) {
        tiles[y][x] = 0;
      }
    }

    // Add random pillars/obstacles
    final numObstacles = 2 + _rng.nextInt(4);
    for (int i = 0; i < numObstacles; i++) {
      final ox = 3 + _rng.nextInt(width - 6);
      final oy = 3 + _rng.nextInt(height - 6);
      final ow = 1 + _rng.nextInt(2);
      final oh = 1 + _rng.nextInt(2);
      for (int y = oy; y < oy + oh && y < height - 1; y++) {
        for (int x = ox; x < ox + ow && x < width - 1; x++) {
          tiles[y][x] = 1;
        }
      }
    }

    // Ensure door openings
    _ensureDoorOpenings(tiles, width, height);
  }

  static void _generateBossRoom(List<List<int>> tiles, int width, int height) {
    // Large open area for boss fight
    for (int y = 1; y < height - 1; y++) {
      for (int x = 1; x < width - 1; x++) {
        tiles[y][x] = 0;
      }
    }

    // Corner pillars
    for (final corner in [
      [3, 3], [3, height - 4], [width - 4, 3], [width - 4, height - 4]
    ]) {
      tiles[corner[1]][corner[0]] = 1;
      tiles[corner[1] + 1][corner[0]] = 1;
      tiles[corner[1]][corner[0] + 1] = 1;
    }

    _ensureDoorOpenings(tiles, width, height);
  }

  static void _generateStartRoom(List<List<int>> tiles, int width, int height) {
    // Simple open room
    for (int y = 1; y < height - 1; y++) {
      for (int x = 1; x < width - 1; x++) {
        tiles[y][x] = 0;
      }
    }
    _ensureDoorOpenings(tiles, width, height);
  }

  static void _ensureDoorOpenings(List<List<int>> tiles, int width, int height) {
    final midX = width ~/ 2;
    final midY = height ~/ 2;
    // Top
    tiles[0][midX] = 0;
    tiles[1][midX] = 0;
    // Bottom
    tiles[height - 1][midX] = 0;
    tiles[height - 2][midX] = 0;
    // Left
    tiles[midY][0] = 0;
    tiles[midY][1] = 0;
    // Right
    tiles[midY][width - 1] = 0;
    tiles[midY][width - 2] = 0;
  }

  static List<RoomData> generateLevel(BiomeType biome, int numRooms) {
    final rooms = <RoomData>[];
    rooms.add(generateRoom(biome, isStartRoom: true));
    for (int i = 1; i < numRooms - 1; i++) {
      rooms.add(generateRoom(biome));
    }
    rooms.add(generateRoom(biome, isBossRoom: true));
    return rooms;
  }
}

class RoomData {
  final List<List<int>> tiles;
  final List<Vector2> enemySpawnPoints;
  final List<Vector2> doorPositions;

  RoomData({
    required this.tiles,
    required this.enemySpawnPoints,
    required this.doorPositions,
  });
}
