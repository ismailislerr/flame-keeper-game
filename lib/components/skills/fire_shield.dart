import 'dart:ui';
import 'package:flame/components.dart';
import '../../game/flame_keeper_game.dart';
import '../../utils/sprite_painter.dart';

class FireShieldEffect extends PositionComponent with HasGameReference<FlameKeeperGame> {
  double _animTime = 0;

  FireShieldEffect() : super(size: Vector2.all(50), anchor: Anchor.center);

  @override
  void update(double dt) {
    super.update(dt);
    _animTime += dt;

    // Follow player
    final player = game.player;
    position = player.position.clone();

    // Remove when shield expires
    if (!player.combat.hasShield) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    SpritePainter.drawFireShield(canvas, 20, _animTime);
    canvas.restore();
  }
}
