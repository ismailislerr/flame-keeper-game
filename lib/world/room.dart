import 'dart:ui';
import 'package:flame/components.dart';
import '../game/constants.dart';
import '../utils/sprite_painter.dart';

class Room extends PositionComponent {
  final List<List<int>> tiles; // 0 = floor, 1 = wall
  final BiomeType biome;
  final bool isBossRoom;
  final bool isStartRoom;
  final List<Vector2> enemySpawnPoints;
  final List<Vector2> doorPositions;
  bool cleared = false;

  Room({
    required this.tiles,
    required this.biome,
    this.isBossRoom = false,
    this.isStartRoom = false,
    required this.enemySpawnPoints,
    required this.doorPositions,
  }) : super(
    size: Vector2(
      GameConstants.roomWidth * GameConstants.tileSize,
      GameConstants.roomHeight * GameConstants.tileSize,
    ),
  );

  @override
  void render(Canvas canvas) {
    for (int y = 0; y < tiles.length; y++) {
      for (int x = 0; x < tiles[y].length; x++) {
        final rect = Rect.fromLTWH(
          x * GameConstants.tileSize,
          y * GameConstants.tileSize,
          GameConstants.tileSize,
          GameConstants.tileSize,
        );
        SpritePainter.drawTile(canvas, rect, biome, tiles[y][x] == 1);
      }
    }

    // Draw doors if room is cleared
    if (cleared) {
      for (final doorPos in doorPositions) {
        canvas.save();
        canvas.translate(doorPos.x, doorPos.y);
        SpritePainter.drawPortal(canvas, GameConstants.tileSize * 0.8, 0);
        canvas.restore();
      }
    }
  }

  bool isWall(double x, double y) {
    final tileX = (x / GameConstants.tileSize).floor();
    final tileY = (y / GameConstants.tileSize).floor();
    if (tileY < 0 || tileY >= tiles.length || tileX < 0 || tileX >= tiles[0].length) return true;
    return tiles[tileY][tileX] == 1;
  }
}
