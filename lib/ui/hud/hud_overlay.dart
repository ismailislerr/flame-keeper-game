import 'package:flutter/material.dart';
import '../../game/constants.dart';
import '../../game/flame_keeper_game.dart';

class HudOverlay extends StatelessWidget {
  final FlameKeeperGame game;

  const HudOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: game.hudUpdateNotifier,
      builder: (context, _, __) => Stack(
        children: [
          // HP Bar - top left
          Positioned(
            top: 12,
            left: 12,
            child: _buildHealthBar(),
          ),
          // Energy Bar - below HP
          Positioned(
            top: 36,
            left: 12,
            child: _buildEnergyBar(),
          ),
          // Seeds counter - top right
          Positioned(
            top: 12,
            right: 12,
            child: _buildSeedsCounter(),
          ),
          // Level info
          Positioned(
            top: 36,
            right: 12,
            child: _buildLevelInfo(),
          ),
          // Mini map - top right corner
          Positioned(
            top: 60,
            right: 12,
            child: _buildMiniMap(),
          ),
          // Boss health bar - top center
          if (game.gameState.isInBossRoom)
            Positioned(
              top: 8,
              left: MediaQuery.of(context).size.width * 0.25,
              right: MediaQuery.of(context).size.width * 0.25,
              child: _buildBossHealthBar(),
            ),
          // Joystick - bottom left
          Positioned(
            bottom: 30,
            left: 20,
            child: _buildJoystick(),
          ),
          // Skill buttons - bottom right
          Positioned(
            bottom: 20,
            right: 16,
            child: _buildSkillButtons(),
          ),
          // Pause button
          Positioned(
            top: 8,
            left: MediaQuery.of(context).size.width / 2 - 20,
            child: _buildPauseButton(),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthBar() {
    final state = game.gameState;
    final maxHp = state.maxHealth + state.bonusHealth + state.runeBonusHealth;
    final hpPercent = (state.health / maxHp).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'HP ${state.health.toInt()}/${maxHp.toInt()}',
          style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold,
            shadows: [Shadow(color: Colors.black, blurRadius: 2)]),
        ),
        SizedBox(height: 2),
        Container(
          width: 140,
          height: 12,
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.white24, width: 0.5),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: hpPercent,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: LinearGradient(
                  colors: [Color(0xFFFF6600), Color(0xFFFF3333)],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEnergyBar() {
    final state = game.gameState;
    final maxEnergy = state.maxEnergy + state.runeBonusEnergy;
    final energyPercent = (state.energy / maxEnergy).clamp(0.0, 1.0);
    return Container(
      width: 140,
      height: 8,
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.white24, width: 0.5),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: energyPercent,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            gradient: LinearGradient(
              colors: [Color(0xFF3399FF), Color(0xFF0066CC)],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSeedsCounter() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.eco, color: GameConstants.seedGold, size: 16),
          SizedBox(width: 4),
          Text(
            '${game.gameState.seeds}',
            style: TextStyle(color: GameConstants.seedGold, fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelInfo() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black38,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'Lv.${game.gameState.playerLevel}',
        style: TextStyle(color: Colors.white70, fontSize: 11),
      ),
    );
  }

  Widget _buildMiniMap() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.white24, width: 0.5),
      ),
      child: CustomPaint(painter: _MiniMapPainter(game)),
    );
  }

  Widget _buildBossHealthBar() {
    return Container(
      height: 16,
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color(0xFFFF0044), width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: 1.0, // Updated by boss component
          backgroundColor: Colors.black54,
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF0044)),
        ),
      ),
    );
  }

  Widget _buildJoystick() {
    return GestureDetector(
      onPanStart: (details) => _updateJoystick(details.localPosition),
      onPanUpdate: (details) => _updateJoystick(details.localPosition),
      onPanEnd: (_) => game.setJoystickDirection(0, 0),
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.1),
          border: Border.all(color: Colors.white24, width: 2),
        ),
        child: Center(
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.3),
              border: Border.all(color: Colors.white38, width: 1.5),
            ),
          ),
        ),
      ),
    );
  }

  void _updateJoystick(Offset localPos) {
    final center = Offset(60, 60);
    final delta = localPos - center;
    final maxDist = 50.0;
    final dist = delta.distance.clamp(0, maxDist);
    if (dist > 5) {
      final normalized = delta / delta.distance;
      game.setJoystickDirection(normalized.dx, normalized.dy);
    } else {
      game.setJoystickDirection(0, 0);
    }
  }

  Widget _buildSkillButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _skillButton('🔥', 'Fireball', GameConstants.fireballCost, () => game.player.castFireball()),
            SizedBox(width: 8),
            _skillButton('🌊', 'Wave', GameConstants.flameWaveCost, () => game.player.castFlameWave()),
          ],
        ),
        SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _skillButton('🛡️', 'Shield', GameConstants.fireShieldCost, () => game.player.activateFireShield()),
            SizedBox(width: 8),
            _skillButton('💥', 'Slam', GameConstants.groundSlamCost, () => game.player.castGroundSlam()),
          ],
        ),
        SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _skillButton('👊', 'Punch', 0, () => game.player.punch()),
            SizedBox(width: 8),
            _skillButton('💨', 'Dash', 0, () => game.player.dash()),
          ],
        ),
      ],
    );
  }

  Widget _skillButton(String icon, String label, double cost, VoidCallback onTap) {
    final hasEnergy = cost == 0 || game.gameState.energy >= cost;
    return GestureDetector(
      onTap: hasEnergy ? onTap : null,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: hasEnergy ? Colors.black54 : Colors.black87,
          border: Border.all(
            color: hasEnergy ? Color(0xFFFF8800) : Colors.grey.shade800,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: TextStyle(fontSize: 16)),
            Text(
              label,
              style: TextStyle(color: Colors.white70, fontSize: 7),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPauseButton() {
    return GestureDetector(
      onTap: () => game.pauseGame(),
      child: Container(
        width: 40,
        height: 30,
        decoration: BoxDecoration(
          color: Colors.black38,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.pause, color: Colors.white70, size: 20),
      ),
    );
  }
}

class _MiniMapPainter extends CustomPainter {
  final FlameKeeperGame game;
  _MiniMapPainter(this.game);

  @override
  void paint(Canvas canvas, Size size) {
    final room = game.gameWorld.currentRoom;
    if (room == null) return;

    final scaleX = size.width / (GameConstants.roomWidth * GameConstants.tileSize);
    final scaleY = size.height / (GameConstants.roomHeight * GameConstants.tileSize);

    // Draw room outline
    for (int y = 0; y < room.tiles.length; y++) {
      for (int x = 0; x < room.tiles[y].length; x++) {
        if (room.tiles[y][x] == 1) {
          canvas.drawRect(
            Rect.fromLTWH(x * GameConstants.tileSize * scaleX, y * GameConstants.tileSize * scaleY,
              GameConstants.tileSize * scaleX, GameConstants.tileSize * scaleY),
            Paint()..color = Color(0xFF444444),
          );
        }
      }
    }

    // Player dot
    final px = game.player.position.x * scaleX;
    final py = game.player.position.y * scaleY;
    canvas.drawCircle(Offset(px, py), 2, Paint()..color = Color(0xFFFF8800));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
