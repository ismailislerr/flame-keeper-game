import 'package:flutter/material.dart';
import '../../game/flame_keeper_game.dart';

class PauseMenu extends StatelessWidget {
  final FlameKeeperGame game;
  const PauseMenu({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          width: 280,
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Color(0xEE1A0A00),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Color(0xFFFF8800), width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'DURAKLAT',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF8800),
                  letterSpacing: 3,
                ),
              ),
              SizedBox(height: 32),
              _button('DEVAM ET', Icons.play_arrow, () => game.resumeGame()),
              SizedBox(height: 12),
              _button('ENVANTER', Icons.inventory_2, () => game.showInventory()),
              SizedBox(height: 12),
              _button('YETENEK AĞACI', Icons.account_tree, () => game.showSkillTree()),
              SizedBox(height: 12),
              _button('KAYDET', Icons.save, () => game.saveGame()),
              SizedBox(height: 12),
              _button('ANA MENÜ', Icons.home, () => game.returnToMainMenu()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _button(String text, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 44,
        decoration: BoxDecoration(
          color: Color(0xFF2A1A0A),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Color(0xFF885500), width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Color(0xFFFF8800), size: 18),
            SizedBox(width: 8),
            Text(text, style: TextStyle(color: Color(0xFFFFAA44), fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
