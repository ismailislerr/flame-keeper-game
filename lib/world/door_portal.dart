import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../game/flame_keeper_game.dart';
import '../utils/sprite_painter.dart';
import '../components/player/ignis.dart';

class DoorPortal extends PositionComponent with HasGameReference<FlameKeeperGame>, CollisionCallbacks {
  double _animTime = 0;
  bool _activated = false;

  DoorPortal({required Vector2 position})
      : super(position: position, size: Vector2.all(32), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(CircleHitbox(radius: 18));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _animTime += dt;
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Ignis && !_activated) {
      _activated = true;
      game.goToNextRoom();
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    SpritePainter.drawPortal(canvas, 14, _animTime);
    canvas.restore();
  }
}
