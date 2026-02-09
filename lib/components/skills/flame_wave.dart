import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../../game/constants.dart';
import '../../game/flame_keeper_game.dart';
import '../../utils/sprite_painter.dart';
import '../enemies/enemy.dart';

class FlameWave extends PositionComponent with HasGameReference<FlameKeeperGame>, CollisionCallbacks {
  double _animTime = 0;
  double _currentRadius = 0;
  final Set<Enemy> _hitEnemies = {};

  FlameWave({required Vector2 position})
      : super(position: position, size: Vector2.all(GameConstants.flameWaveRadius * 2), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(CircleHitbox(radius: GameConstants.flameWaveRadius));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _animTime += dt;
    _currentRadius = _animTime * GameConstants.flameWaveRadius * 3;

    if (_animTime > 0.5) {
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Enemy && !_hitEnemies.contains(other)) {
      _hitEnemies.add(other);
      final damage = GameConstants.flameWaveDamage + game.gameState.bonusDamage;
      other.takeDamage(damage);
      game.spawnDamageNumber(other.position, damage);
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    SpritePainter.drawFlameWave(canvas, _currentRadius, _animTime);
    canvas.restore();
  }
}
