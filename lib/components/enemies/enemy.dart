import 'dart:math';
import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../../game/constants.dart';
import '../../game/flame_keeper_game.dart';
import '../../game/game_state.dart';
import '../../utils/math_utils.dart';
import '../player/ignis.dart';

enum EnemyAI { chase, patrol, ranged, stationary }

abstract class Enemy extends PositionComponent with HasGameReference<FlameKeeperGame>, CollisionCallbacks {
  double health;
  double maxHealth;
  double speed;
  double damage;
  double attackCooldown;
  double _attackTimer = 0;
  double animTime = 0;
  bool isDead = false;
  EnemyAI aiType;
  int seedDrop;
  int expDrop;

  // Patrol
  Vector2 _patrolTarget = Vector2.zero();
  double _patrolTimer = 0;

  // Hit flash
  double _hitFlashTimer = 0;

  Enemy({
    required this.health,
    required this.speed,
    required this.damage,
    this.attackCooldown = 1.0,
    this.aiType = EnemyAI.chase,
    this.seedDrop = 3,
    this.expDrop = 10,
    required Vector2 position,
    required Vector2 size,
  }) : maxHealth = health, super(position: position, size: size, anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(CircleHitbox(radius: size.x * 0.35));
    _patrolTarget = position.clone();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isDead) return;
    animTime += dt;

    if (_attackTimer > 0) _attackTimer -= dt;
    if (_hitFlashTimer > 0) _hitFlashTimer -= dt;

    final player = game.player;
    final distToPlayer = MathUtils.distanceBetween(position, player.position);

    switch (aiType) {
      case EnemyAI.chase:
        _chaseAI(dt, player, distToPlayer);
      case EnemyAI.patrol:
        _patrolAI(dt, player, distToPlayer);
      case EnemyAI.ranged:
        _rangedAI(dt, player, distToPlayer);
      case EnemyAI.stationary:
        _stationaryAI(dt, player, distToPlayer);
    }
  }

  void _chaseAI(double dt, Ignis player, double dist) {
    if (dist < 200) {
      final dir = MathUtils.directionTo(position, player.position);
      position += dir * speed * dt;
    }
    if (dist < 30 && _attackTimer <= 0) {
      _attack(player);
    }
  }

  void _patrolAI(double dt, Ignis player, double dist) {
    _patrolTimer -= dt;
    if (_patrolTimer <= 0) {
      _patrolTarget = position + MathUtils.randomDirection() * MathUtils.randomRange(30, 80);
      _patrolTimer = MathUtils.randomRange(2, 4);
    }

    if (dist < 150) {
      final dir = MathUtils.directionTo(position, player.position);
      position += dir * speed * dt;
    } else {
      final dir = MathUtils.directionTo(position, _patrolTarget);
      position += dir * speed * 0.5 * dt;
    }

    if (dist < 30 && _attackTimer <= 0) {
      _attack(player);
    }
  }

  void _rangedAI(double dt, Ignis player, double dist) {
    if (dist < 80) {
      // Move away
      final dir = MathUtils.directionTo(player.position, position);
      position += dir * speed * dt;
    } else if (dist > 200) {
      final dir = MathUtils.directionTo(position, player.position);
      position += dir * speed * dt;
    }

    if (dist < 250 && _attackTimer <= 0) {
      _rangedAttack(player);
    }
  }

  void _stationaryAI(double dt, Ignis player, double dist) {
    if (dist < 50 && _attackTimer <= 0) {
      _attack(player);
    }
  }

  void _attack(Ignis player) {
    _attackTimer = attackCooldown;
    player.takeDamage(damage);
  }

  void _rangedAttack(Ignis player) {
    _attackTimer = attackCooldown;
    final dir = MathUtils.directionTo(position, player.position);
    game.spawnEnemyProjectile(position.clone(), dir, damage);
  }

  void takeDamage(double amount) {
    if (isDead) return;
    health -= amount;
    _hitFlashTimer = 0.1;

    if (health <= 0) {
      die();
    }
  }

  void die() {
    isDead = true;
    game.onEnemyKilled(this);
    _spawnLoot();
    removeFromParent();
  }

  void _spawnLoot() {
    game.spawnSeedDrop(position.clone(), seedDrop);
    if (MathUtils.chance(0.15)) {
      game.spawnItemDrop(position.clone());
    }
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Ignis && _attackTimer <= 0) {
      _attack(other);
    }
  }

  void renderHealthBar(Canvas canvas) {
    if (health >= maxHealth) return;
    final barWidth = size.x * 0.8;
    final barHeight = 3.0;
    final x = (size.x - barWidth) / 2;
    final y = -6.0;

    canvas.drawRect(Rect.fromLTWH(x, y, barWidth, barHeight), Paint()..color = Color(0xFF333333));
    final healthWidth = barWidth * (health / maxHealth);
    canvas.drawRect(Rect.fromLTWH(x, y, healthWidth, barHeight), Paint()..color = Color(0xFFFF3333));
  }

  bool get isHitFlashing => _hitFlashTimer > 0;
}
