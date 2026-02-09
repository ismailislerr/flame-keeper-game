import 'package:flutter/material.dart';
import '../../components/npcs/npc.dart';
import '../../game/flame_keeper_game.dart';

class DialogOverlay extends StatefulWidget {
  final FlameKeeperGame game;
  final NpcData npcData;
  const DialogOverlay({super.key, required this.game, required this.npcData});

  @override
  State<DialogOverlay> createState() => _DialogOverlayState();
}

class _DialogOverlayState extends State<DialogOverlay> {
  int _currentLine = 0;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        margin: EdgeInsets.fromLTRB(16, 0, 16, 100),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Color(0xEE1A0A00),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Color(0xFFFF8800), width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // NPC Name
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Color(0xFF885500),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.npcData.name,
                    style: TextStyle(
                      color: Color(0xFFFFDD88),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Spacer(),
                GestureDetector(
                  onTap: () => widget.game.hideNpcInteraction(),
                  child: Icon(Icons.close, color: Colors.grey, size: 20),
                ),
              ],
            ),
            SizedBox(height: 12),
            // Dialog text
            Text(
              widget.npcData.dialogLines[_currentLine],
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            SizedBox(height: 12),
            // Next / Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (_currentLine < widget.npcData.dialogLines.length - 1)
                  GestureDetector(
                    onTap: () => setState(() => _currentLine++),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: Color(0xFF2A1A0A),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Color(0xFFFF8800)),
                      ),
                      child: Text('Devam >', style: TextStyle(color: Color(0xFFFF8800), fontSize: 13)),
                    ),
                  )
                else ...[
                  if (widget.npcData.type == NpcType.healer)
                    GestureDetector(
                      onTap: () {
                        widget.game.gameState.health = widget.game.gameState.maxHealth +
                            widget.game.gameState.bonusHealth;
                        widget.game.hideNpcInteraction();
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: Color(0xFF2A4A2A),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Color(0xFF44AA44)),
                        ),
                        child: Text('İyileş', style: TextStyle(color: Color(0xFF44AA44), fontSize: 13)),
                      ),
                    ),
                  SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => widget.game.hideNpcInteraction(),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: Color(0xFF2A1A0A),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade700),
                      ),
                      child: Text('Kapat', style: TextStyle(color: Colors.grey, fontSize: 13)),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
