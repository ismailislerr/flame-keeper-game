import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../../game/constants.dart';
import '../../utils/math_utils.dart';
import '../../utils/sprite_painter.dart';
import '../player/ignis.dart';
import 'boss.dart';

class ShadowLordNyx extends Boss {
  double _attackPatternTimer = 0;
  int _attackPattern = 0;
  double _teleportTimer = 0;

  ShadowLordNyx({required Vector2 position})
      : super(
          health: GameConstants.shadowLordHealth,
          damage: 30,
          speed: 50,
          bossName: 'Shadow Lord Nyx',
          seedDrop: 200,
          expDrop: 500,
          position: position,
          size: Vector2(64, 72),
        );

  @override
  void bossAI(double dt, Ignis player, double dist) {
    _attackPatternTimer -= dt;
    _teleportTimer -= dt;

    // Phase-based AI
    switch (phase) {
      case 0:
        _phase1AI(dt, player, dist);
      case 1:
        _phase2AI(dt, player, dist);
      default:
        _phase3AI(dt, player, dist);
    }
  }

  void _phase1AI(double dt, Ignis player, double dist) {
    // Basic chase and attack
    if (dist > 50) {
      final dir = MathUtils.directionTo(position, player.position);
      position += dir * speed * dt;
    }
    if (dist < 60) attack(player);

    // Void orb attack
    if (_attackPatternTimer <= 0) {
      _attackPatternTimer = 2.0;
      final dir = MathUtils.directionTo(position, player.position);
      game.spawnEnemyProjectile(position.clone(), dir, damage * 0.7);
    }
  }

  void _phase2AI(double dt, Ignis player, double dist) {
    // Teleport mechanic
    if (_teleportTimer <= 0) {
      _teleportTimer = 3.0;
      final angle = MathUtils.randomRange(0, 2 * pi);
      position = player.position + Vector2(cos(angle), sin(angle)) * 100;
    }

    // Spiral attack
    if (_attackPatternTimer <= 0) {
      _attackPatternTimer = 1.5;
      _attackPattern = (_attackPattern + 1) % 3;

      switch (_attackPattern) {
        case 0: // Void orbs in circle
          for (int i = 0; i < 8; i++) {
            final angle = i * pi / 4;
            game.spawnEnemyProjectile(
              position.clone(),
              Vector2(cos(angle), sin(angle)),
              damage * 0.5,
            );
          }
        case 1: // Targeted triple shot
          final dir = MathUtils.directionTo(position, player.position);
          for (int i = -1; i <= 1; i++) {
            final spread = dir.clone()..rotate(i * 0.3);
            game.spawnEnemyProjectile(position.clone(), spread, damage * 0.6);
          }
        case 2: // Charge attack
          final dir = MathUtils.directionTo(position, player.position);
          position += dir * 120;
          attack(player);
      }
    }

    if (dist < 50) attack(player);
  }

  void _phase3AI(double dt, Ignis player, double dist) {
    // Final phase - all attacks combined, faster
    _teleportTimer -= dt;
    if (_teleportTimer <= 0) {
      _teleportTimer = 2.0;
      final angle = MathUtils.randomRange(0, 2 * pi);
      position = player.position + Vector2(cos(angle), sin(angle)) * 80;
    }

    if (_attackPatternTimer <= 0) {
      _attackPatternTimer = 0.8;
      _attackPattern = (_attackPattern + 1) % 4;

      switch (_attackPattern) {
        case 0: // Spiral burst
          for (int i = 0; i < 12; i++) {
            final angle = animTime * 3 + i * pi / 6;
            game.spawnEnemyProjectile(
              position.clone(),
              Vector2(cos(angle), sin(angle)),
              damage * 0.4,
            );
          }
        case 1: // Homing shot
          final dir = MathUtils.directionTo(position, player.position);
          game.spawnEnemyProjectile(position.clone(), dir, damage * 0.8);
        case 2: // Ground slam
          game.spawnGroundSlam(position.clone());
          game.triggerScreenShake(0.3, 6);
        case 3: // Charge
          final dir = MathUtils.directionTo(position, player.position);
          position += dir * 100;
          attack(player);
      }
    }

    // Constantly move
    final dir = MathUtils.directionTo(position, player.position);
    position += dir * speed * 1.5 * dt;
    if (dist < 40) attack(player);
  }

  @override
  void onPhaseChange(int newPhase) {
    // Heal a bit on phase change
    health += maxHealth * 0.05;
    if (health > maxHealth) health = maxHealth;
  }

  @override
  void render(Canvas canvas) {
    if (isTransitioning) {
      // Phase transition effect
      final flashPaint = Paint()
        ..color = Color(0x88660099)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 15);
      canvas.drawCircle(Offset(size.x / 2, size.y / 2), 40, flashPaint);
    }

    if (isHitFlashing) {
      canvas.saveLayer(null, Paint()..colorFilter = ColorFilter.mode(Color(0xFFFF0000), BlendMode.modulate));
    }
    SpritePainter.drawShadowLordNyx(canvas, size, animTime, phase);
    if (isHitFlashing) canvas.restore();
    renderBossHealthBar(canvas);
  }
}
