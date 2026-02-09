import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../../game/constants.dart';
import '../../game/flame_keeper_game.dart';
import '../../utils/sprite_painter.dart';
import '../enemies/enemy.dart';

class GroundSlam extends PositionComponent with HasGameReference<FlameKeeperGame>, CollisionCallbacks {
  double _animTime = 0;
  final Set<Enemy> _hitEnemies = {};

  GroundSlam({required Vector2 position})
      : super(position: position, size: Vector2.all(GameConstants.groundSlamRadius * 2), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(CircleHitbox(radius: GameConstants.groundSlamRadius));
    game.triggerScreenShake(0.3, 5);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _animTime += dt;

    if (_animTime > 0.6) {
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Enemy && !_hitEnemies.contains(other)) {
      _hitEnemies.add(other);
      final damage = GameConstants.groundSlamDamage + game.gameState.bonusDamage;
      other.takeDamage(damage);
      game.spawnDamageNumber(other.position, damage);
      // Knockback
      final dir = (other.position - position).normalized();
      other.position += dir * 30;
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    SpritePainter.drawGroundSlam(canvas, _animTime * GameConstants.groundSlamRadius * 2, _animTime);
    canvas.restore();
  }
}
