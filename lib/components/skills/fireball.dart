import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../../game/constants.dart';
import '../../game/flame_keeper_game.dart';
import '../../utils/sprite_painter.dart';
import '../enemies/enemy.dart';

class Fireball extends PositionComponent with HasGameReference<FlameKeeperGame>, CollisionCallbacks {
  final Vector2 direction;
  double _animTime = 0;
  double _lifetime = 0;
  static const double maxLifetime = 2.0;

  Fireball({required Vector2 position, required this.direction})
      : super(position: position, size: Vector2.all(16), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(CircleHitbox(radius: 7));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _animTime += dt;
    _lifetime += dt;
    position += direction * GameConstants.fireballSpeed * dt;

    if (_lifetime > maxLifetime) {
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Enemy) {
      final damage = GameConstants.fireballDamage + game.gameState.bonusDamage + game.gameState.runeBonusDamage;
      other.takeDamage(damage);
      game.spawnDamageNumber(other.position, damage);
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    SpritePainter.drawFireball(canvas, 6, _animTime);
    canvas.restore();
  }
}
