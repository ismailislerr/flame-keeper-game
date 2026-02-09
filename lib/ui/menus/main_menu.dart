import 'dart:math';
import 'package:flutter/material.dart';
import '../../game/flame_keeper_game.dart';

class MainMenu extends StatefulWidget {
  final FlameKeeperGame game;
  const MainMenu({super.key, required this.game});

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: Duration(seconds: 3))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [Color(0xFF1A0A00), Color(0xFF000000)],
          radius: 1.2,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated title
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final glow = 0.5 + 0.5 * sin(_controller.value * 2 * pi);
                return Text(
                  'FLAME KEEPER',
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFF8800),
                    letterSpacing: 4,
                    shadows: [
                      Shadow(color: Color(0xFFFF6600).withOpacity(glow), blurRadius: 20),
                      Shadow(color: Color(0xFFFF4400).withOpacity(glow * 0.5), blurRadius: 40),
                    ],
                  ),
                );
              },
            ),
            SizedBox(height: 8),
            Text(
              'Ignis\'in Macerası',
              style: TextStyle(
                fontSize: 18,
                color: Color(0xFFFFAA44),
                letterSpacing: 2,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Orbis dünyasını karanlıktan kurtar',
              style: TextStyle(fontSize: 13, color: Color(0xFF888888)),
            ),
            SizedBox(height: 60),
            _menuButton('YENİ OYUN', Icons.play_arrow, () {
              widget.game.startNewGame();
            }),
            SizedBox(height: 16),
            _menuButton('DEVAM ET', Icons.save, () {
              widget.game.loadGame();
            }),
            SizedBox(height: 16),
            _menuButton('AYARLAR', Icons.settings, () {
              // settings
            }),
            SizedBox(height: 40),
            Text(
              'v1.0.0',
              style: TextStyle(color: Color(0xFF444444), fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuButton(String text, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 220,
        height: 50,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2A1A0A), Color(0xFF1A0A00)],
          ),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Color(0xFFFF8800), width: 1.5),
          boxShadow: [
            BoxShadow(color: Color(0x44FF6600), blurRadius: 8),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Color(0xFFFF8800), size: 22),
            SizedBox(width: 10),
            Text(
              text,
              style: TextStyle(
                color: Color(0xFFFFAA44),
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
