import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../../game/constants.dart';
import '../../game/flame_keeper_game.dart';
import '../../utils/math_utils.dart';
import '../player/ignis.dart';

abstract class Boss extends PositionComponent with HasGameReference<FlameKeeperGame>, CollisionCallbacks {
  double health;
  double maxHealth;
  double damage;
  double speed;
  double animTime = 0;
  bool isDead = false;
  int phase = 0;
  double _attackTimer = 0;
  double _hitFlashTimer = 0;
  double _phaseTransitionTimer = 0;
  bool _isTransitioning = false;
  int seedDrop;
  int expDrop;
  final String bossName;

  Boss({
    required this.health,
    required this.damage,
    required this.speed,
    required this.bossName,
    required Vector2 position,
    required Vector2 size,
    this.seedDrop = 50,
    this.expDrop = 100,
  }) : maxHealth = health, super(position: position, size: size, anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(CircleHitbox(radius: size.x * 0.4));
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isDead) return;
    animTime += dt;
    if (_attackTimer > 0) _attackTimer -= dt;
    if (_hitFlashTimer > 0) _hitFlashTimer -= dt;

    if (_isTransitioning) {
      _phaseTransitionTimer -= dt;
      if (_phaseTransitionTimer <= 0) {
        _isTransitioning = false;
        onPhaseChange(phase);
      }
      return;
    }

    final player = game.player;
    final dist = MathUtils.distanceBetween(position, player.position);
    bossAI(dt, player, dist);
  }

  void bossAI(double dt, Ignis player, double dist);
  void onPhaseChange(int newPhase) {}

  void attack(Ignis player) {
    if (_attackTimer > 0) return;
    _attackTimer = 1.5;
    player.takeDamage(damage);
  }

  void rangedAttack(Ignis player) {
    if (_attackTimer > 0) return;
    _attackTimer = 2.0;
    final dir = MathUtils.directionTo(position, player.position);
    game.spawnEnemyProjectile(position.clone(), dir, damage);
  }

  void takeDamage(double amount) {
    if (isDead || _isTransitioning) return;
    health -= amount;
    _hitFlashTimer = 0.15;

    // Phase transitions
    final healthPercent = health / maxHealth;
    if (phase == 0 && healthPercent <= 0.6) {
      _startPhaseTransition(1);
    } else if (phase == 1 && healthPercent <= 0.3) {
      _startPhaseTransition(2);
    }

    if (health <= 0) {
      die();
    }
  }

  void _startPhaseTransition(int newPhase) {
    phase = newPhase;
    _isTransitioning = true;
    _phaseTransitionTimer = 1.0;
    game.triggerScreenShake(0.5, 8);
  }

  void die() {
    isDead = true;
    game.onBossDefeated(this);
    removeFromParent();
  }

  bool get isHitFlashing => _hitFlashTimer > 0;
  bool get isTransitioning => _isTransitioning;

  void renderBossHealthBar(Canvas canvas) {
    final barWidth = size.x * 1.2;
    final barHeight = 5.0;
    final x = (size.x - barWidth) / 2;
    final y = -10.0;

    canvas.drawRect(Rect.fromLTWH(x, y, barWidth, barHeight), Paint()..color = Color(0xFF333333));
    final healthWidth = barWidth * (health / maxHealth);
    final healthColor = phase == 0 ? Color(0xFFFF3333) : phase == 1 ? Color(0xFFFF8800) : Color(0xFFFF0000);
    canvas.drawRect(Rect.fromLTWH(x, y, healthWidth, barHeight), Paint()..color = healthColor);

    // Border
    canvas.drawRect(
      Rect.fromLTWH(x, y, barWidth, barHeight),
      Paint()..color = Color(0xFFFFFFFF)..style = PaintingStyle.stroke..strokeWidth = 0.5,
    );
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Ignis) {
      attack(other);
    }
  }
}
