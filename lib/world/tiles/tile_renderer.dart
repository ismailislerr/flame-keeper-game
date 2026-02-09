import 'dart:ui';
import '../../game/constants.dart';

class TileRenderer {
  static void renderTileMap(Canvas canvas, List<List<int>> tiles, BiomeType biome) {
    for (int y = 0; y < tiles.length; y++) {
      for (int x = 0; x < tiles[y].length; x++) {
        final rect = Rect.fromLTWH(
          x * GameConstants.tileSize,
          y * GameConstants.tileSize,
          GameConstants.tileSize,
          GameConstants.tileSize,
        );
        final isWall = tiles[y][x] == 1;
        _drawBiomeTile(canvas, rect, biome, isWall, x, y);
      }
    }
  }

  static void _drawBiomeTile(Canvas canvas, Rect rect, BiomeType biome, bool isWall, int x, int y) {
    final Color color;
    if (isWall) {
      switch (biome) {
        case BiomeType.forest:
          color = (x + y) % 2 == 0 ? Color(0xFF1A3A15) : Color(0xFF1E4218);
        case BiomeType.ice:
          color = (x + y) % 2 == 0 ? Color(0xFF336688) : Color(0xFF3A7099);
        case BiomeType.volcano:
          color = (x + y) % 2 == 0 ? Color(0xFF4A2A1A) : Color(0xFF553320);
        case BiomeType.dark:
          color = (x + y) % 2 == 0 ? Color(0xFF110022) : Color(0xFF180030);
        case BiomeType.village:
          color = (x + y) % 2 == 0 ? Color(0xFF5A4A3A) : Color(0xFF645444);
      }
    } else {
      switch (biome) {
        case BiomeType.forest:
          color = (x + y) % 2 == 0 ? Color(0xFF2D5A27) : Color(0xFF326230);
        case BiomeType.ice:
          color = (x + y) % 2 == 0 ? Color(0xFF88BBDD) : Color(0xFF90C3E5);
        case BiomeType.volcano:
          color = (x + y) % 2 == 0 ? Color(0xFF6B3A2A) : Color(0xFF744333);
        case BiomeType.dark:
          color = (x + y) % 2 == 0 ? Color(0xFF1A0033) : Color(0xFF200040);
        case BiomeType.village:
          color = (x + y) % 2 == 0 ? Color(0xFF8B7355) : Color(0xFF957D5F);
      }
    }

    canvas.drawRect(rect, Paint()..color = color);
  }
}
