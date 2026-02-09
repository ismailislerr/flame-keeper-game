import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../../game/constants.dart';
import '../../game/flame_keeper_game.dart';
import '../../utils/sprite_painter.dart';
import '../../components/player/ignis.dart';

class BiomePortal extends PositionComponent with HasGameReference<FlameKeeperGame>, CollisionCallbacks {
  final BiomeType biome;
  final String label;
  double _animTime = 0;
  bool _isUnlocked = false;

  BiomePortal({
    required this.biome,
    required this.label,
    required Vector2 position,
  }) : super(position: position, size: Vector2.all(40), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(CircleHitbox(radius: 22));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _animTime += dt;
    _isUnlocked = game.gameState.unlockedBiomes.contains(biome);
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Ignis && _isUnlocked) {
      game.enterBiome(biome, 1);
    }
  }

  @override
  void render(Canvas canvas) {
    if (_isUnlocked) {
      canvas.save();
      canvas.translate(size.x / 2, size.y / 2);
      SpritePainter.drawPortal(canvas, 18, _animTime);
      canvas.restore();
    } else {
      // Locked portal
      final paint = Paint()
        ..color = Color(0xFF333333)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(Offset(size.x / 2, size.y / 2), 16, paint);
      final lockPaint = Paint()..color = Color(0xFF666666);
      canvas.drawRect(
        Rect.fromCenter(center: Offset(size.x / 2, size.y / 2), width: 10, height: 12),
        lockPaint,
      );
    }

    // Label
    final paragraphBuilder = ParagraphBuilder(ParagraphStyle(
      textAlign: TextAlign.center,
      fontSize: 8,
    ))
      ..pushStyle(TextStyle(
        color: _isUnlocked ? _portalColor() : Color(0xFF666666),
        fontSize: 8,
      ))
      ..addText(label);
    final paragraph = paragraphBuilder.build()..layout(ParagraphConstraints(width: 60));
    canvas.drawParagraph(paragraph, Offset((size.x - 60) / 2, size.y + 4));
  }

  Color _portalColor() {
    return switch (biome) {
      BiomeType.forest => GameConstants.forestGreen,
      BiomeType.ice => GameConstants.iceBlue,
      BiomeType.volcano => GameConstants.volcanoRed,
      BiomeType.dark => GameConstants.darkPurple,
      BiomeType.village => GameConstants.villageWarm,
    };
  }
}

class VillageHub {
  static List<BiomePortal> createPortals() {
    return [
      BiomePortal(
        biome: BiomeType.forest,
        label: 'Orman',
        position: Vector2(200, 150),
      ),
      BiomePortal(
        biome: BiomeType.ice,
        label: 'Buz Diyarı',
        position: Vector2(600, 150),
      ),
      BiomePortal(
        biome: BiomeType.volcano,
        label: 'Volkan',
        position: Vector2(200, 450),
      ),
      BiomePortal(
        biome: BiomeType.dark,
        label: 'Karanlık Kale',
        position: Vector2(600, 450),
      ),
    ];
  }
}
