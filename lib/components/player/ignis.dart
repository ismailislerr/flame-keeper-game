import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../../game/constants.dart';
import '../../game/flame_keeper_game.dart';
import '../../utils/sprite_painter.dart';
import 'player_state.dart';

class Ignis extends PositionComponent with HasGameReference<FlameKeeperGame>, CollisionCallbacks {
  PlayerAnimState animState = PlayerAnimState.idle;
  FacingDirection facing = FacingDirection.down;
  PlayerCombatState combat = PlayerCombatState();

  Vector2 velocity = Vector2.zero();
  double _animTime = 0;

  Ignis() : super(
    size: Vector2.all(GameConstants.playerSize),
    anchor: Anchor.center,
  );

  @override
  Future<void> onLoad() async {
    add(CircleHitbox(radius: GameConstants.playerSize * 0.35));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _animTime += dt;

    final state = game.gameState;

    // Energy regen
    state.restoreEnergy(GameConstants.energyRegenRate * dt);

    // Update combat timers
    _updateCombatTimers(dt);

    // Movement
    if (!combat.isAttacking && !combat.isDashing && animState != PlayerAnimState.dead) {
      _handleMovement(dt);
    }

    // Dash movement
    if (combat.isDashing) {
      _handleDash(dt);
    }

    // Death check
    if (state.isDead && animState != PlayerAnimState.dead) {
      animState = PlayerAnimState.dead;
      game.onPlayerDeath();
    }
  }

  void _updateCombatTimers(double dt) {
    if (combat.comboTimer > 0) {
      combat.comboTimer -= dt;
      if (combat.comboTimer <= 0) combat.comboCount = 0;
    }

    if (combat.attackTimer > 0) {
      combat.attackTimer -= dt;
      if (combat.attackTimer <= 0) combat.isAttacking = false;
    }

    if (combat.dashCooldownTimer > 0) {
      combat.dashCooldownTimer -= dt;
    }

    if (combat.iFrameTimer > 0) {
      combat.iFrameTimer -= dt;
      if (combat.iFrameTimer <= 0) combat.hasIFrames = false;
    }

    if (combat.shieldTimer > 0) {
      combat.shieldTimer -= dt;
      if (combat.shieldTimer <= 0) combat.hasShield = false;
    }

    if (combat.dashTimer > 0) {
      combat.dashTimer -= dt;
      if (combat.dashTimer <= 0) {
        combat.isDashing = false;
        combat.hasIFrames = false;
      }
    }
  }

  void _handleMovement(double dt) {
    final joystick = game.joystickDirection;
    if (joystick.length > 0.1) {
      final speed = GameConstants.playerSpeed + game.gameState.bonusSpeed;
      velocity = joystick.normalized() * speed;
      position += velocity * dt;
      animState = PlayerAnimState.walking;

      // Update facing
      if (joystick.x.abs() > joystick.y.abs()) {
        facing = joystick.x > 0 ? FacingDirection.right : FacingDirection.left;
      } else {
        facing = joystick.y > 0 ? FacingDirection.down : FacingDirection.up;
      }
    } else {
      velocity = Vector2.zero();
      if (animState == PlayerAnimState.walking) {
        animState = PlayerAnimState.idle;
      }
    }

    // Clamp to room bounds
    final roomWidth = GameConstants.roomWidth * GameConstants.tileSize;
    final roomHeight = GameConstants.roomHeight * GameConstants.tileSize;
    final margin = GameConstants.tileSize;
    position.x = position.x.clamp(margin, roomWidth - margin);
    position.y = position.y.clamp(margin, roomHeight - margin);
  }

  void _handleDash(double dt) {
    final dashVel = _facingVector() * GameConstants.dashSpeed;
    position += dashVel * dt;
  }

  Vector2 _facingVector() {
    switch (facing) {
      case FacingDirection.up: return Vector2(0, -1);
      case FacingDirection.down: return Vector2(0, 1);
      case FacingDirection.left: return Vector2(-1, 0);
      case FacingDirection.right: return Vector2(1, 0);
    }
  }

  // ── Actions ──────────────────────────────────────────────────
  void punch() {
    if (combat.isAttacking || combat.isDashing || animState == PlayerAnimState.dead) return;
    combat.isAttacking = true;
    combat.attackTimer = 0.25;
    combat.comboCount = (combat.comboCount % 3) + 1;
    combat.comboTimer = GameConstants.punchComboWindow;
    animState = PlayerAnimState.attacking;
    game.onPlayerPunch(combat.comboCount);
  }

  void castFireball() {
    if (combat.isAttacking || animState == PlayerAnimState.dead) return;
    if (game.gameState.energy < GameConstants.fireballCost) return;
    game.gameState.energy -= GameConstants.fireballCost;
    game.spawnFireball(position.clone(), _facingVector());
  }

  void castFlameWave() {
    if (combat.isAttacking || animState == PlayerAnimState.dead) return;
    if (game.gameState.energy < GameConstants.flameWaveCost) return;
    game.gameState.energy -= GameConstants.flameWaveCost;
    game.spawnFlameWave(position.clone());
  }

  void activateFireShield() {
    if (animState == PlayerAnimState.dead) return;
    if (game.gameState.energy < GameConstants.fireShieldCost) return;
    if (combat.hasShield) return;
    game.gameState.energy -= GameConstants.fireShieldCost;
    combat.hasShield = true;
    combat.shieldTimer = GameConstants.fireShieldDuration;
    game.spawnFireShield();
  }

  void castGroundSlam() {
    if (combat.isAttacking || animState == PlayerAnimState.dead) return;
    if (game.gameState.energy < GameConstants.groundSlamCost) return;
    game.gameState.energy -= GameConstants.groundSlamCost;
    combat.isAttacking = true;
    combat.attackTimer = 0.4;
    game.spawnGroundSlam(position.clone());
  }

  void dash() {
    if (combat.isDashing || combat.dashCooldownTimer > 0 || animState == PlayerAnimState.dead) return;
    combat.isDashing = true;
    combat.dashTimer = GameConstants.dashDuration;
    combat.dashCooldownTimer = GameConstants.dashCooldown;
    combat.hasIFrames = true;
    combat.iFrameTimer = GameConstants.dashDuration + GameConstants.iFrameDuration;
    animState = PlayerAnimState.dashing;
  }

  void takeDamage(double amount) {
    if (combat.hasIFrames || combat.hasShield || animState == PlayerAnimState.dead) return;
    game.gameState.takeDamage(amount);
    combat.hasIFrames = true;
    combat.iFrameTimer = GameConstants.iFrameDuration;
    animState = PlayerAnimState.hurt;
    game.onPlayerHit();
  }

  @override
  void render(Canvas canvas) {
    final healthPercent = game.gameState.health / (game.gameState.maxHealth + game.gameState.bonusHealth);

    // Flicker when i-frames
    if (combat.hasIFrames && (_animTime * 10).toInt() % 2 == 0) {
      canvas.saveLayer(null, Paint()..color = Color(0x88FFFFFF));
    }

    SpritePainter.drawIgnis(canvas, size, _animTime, healthPercent);

    if (combat.hasIFrames && (_animTime * 10).toInt() % 2 == 0) {
      canvas.restore();
    }

    // Shield visual
    if (combat.hasShield) {
      SpritePainter.drawFireShield(canvas, GameConstants.playerSize * 0.8, _animTime);
    }
  }
}
