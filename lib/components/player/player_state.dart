enum PlayerAnimState { idle, walking, attacking, dashing, hurt, dead }

enum FacingDirection { up, down, left, right }

class PlayerCombatState {
  int comboCount = 0;
  double comboTimer = 0;
  bool isAttacking = false;
  double attackTimer = 0;
  bool isDashing = false;
  double dashTimer = 0;
  double dashCooldownTimer = 0;
  bool hasIFrames = false;
  double iFrameTimer = 0;
  bool hasShield = false;
  double shieldTimer = 0;

  void reset() {
    comboCount = 0;
    comboTimer = 0;
    isAttacking = false;
    attackTimer = 0;
    isDashing = false;
    dashTimer = 0;
    dashCooldownTimer = 0;
    hasIFrames = false;
    iFrameTimer = 0;
    hasShield = false;
    shieldTimer = 0;
  }
}
