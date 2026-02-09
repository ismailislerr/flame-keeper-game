import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../../game/constants.dart';
import '../../game/flame_keeper_game.dart';
import '../../utils/sprite_painter.dart';
import '../player/ignis.dart';

class SeedDrop extends PositionComponent with HasGameReference<FlameKeeperGame>, CollisionCallbacks {
  final int amount;
  double _animTime = 0;

  SeedDrop({required Vector2 position, required this.amount})
      : super(position: position, size: Vector2.all(16), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(CircleHitbox(radius: 10));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _animTime += dt;
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Ignis) {
      game.gameState.seeds += amount;
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    SpritePainter.drawSeed(canvas, 12, _animTime);
    canvas.restore();
  }
}

class LootDrop extends PositionComponent with HasGameReference<FlameKeeperGame>, CollisionCallbacks {
  final Rarity rarity;
  double _animTime = 0;

  LootDrop({required Vector2 position, required this.rarity})
      : super(position: position, size: Vector2.all(20), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(CircleHitbox(radius: 12));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _animTime += dt;
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Ignis) {
      game.onItemPickup(rarity);
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    SpritePainter.drawLootDrop(canvas, 16, rarity, _animTime);
    canvas.restore();
  }
}
