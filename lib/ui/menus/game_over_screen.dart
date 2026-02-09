import 'package:flutter/material.dart';
import '../../game/flame_keeper_game.dart';

class GameOverScreen extends StatelessWidget {
  final FlameKeeperGame game;
  const GameOverScreen({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [Color(0xDD220000), Color(0xDD000000)],
          radius: 1.0,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'ATEŞ SÖNDÜ',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFF3333),
                letterSpacing: 4,
                shadows: [
                  Shadow(color: Color(0xFFFF0000), blurRadius: 20),
                ],
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Ignis karanlığa yenildi...',
              style: TextStyle(fontSize: 16, color: Color(0xFF999999)),
            ),
            SizedBox(height: 8),
            Text(
              'Toplanan Tohum: ${game.gameState.seeds}',
              style: TextStyle(fontSize: 14, color: Color(0xFFFFD700)),
            ),
            Text(
              'Seviye: ${game.gameState.playerLevel}',
              style: TextStyle(fontSize: 14, color: Color(0xFFFFAA44)),
            ),
            SizedBox(height: 48),
            GestureDetector(
              onTap: () => game.retryFromVillage(),
              child: Container(
                width: 200,
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF4A1A0A), Color(0xFF2A0A00)],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Color(0xFFFF6600), width: 1.5),
                ),
                child: Center(
                  child: Text(
                    'KÖYE DÖN',
                    style: TextStyle(
                      color: Color(0xFFFF8800),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),
            GestureDetector(
              onTap: () => game.returnToMainMenu(),
              child: Text(
                'Ana Menüye Dön',
                style: TextStyle(color: Color(0xFF666666), fontSize: 14, decoration: TextDecoration.underline),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
