import 'package:flutter/material.dart';
import '../../game/constants.dart';
import '../../game/flame_keeper_game.dart';
import '../../systems/skill_tree.dart';

class SkillTreeScreen extends StatefulWidget {
  final FlameKeeperGame game;
  const SkillTreeScreen({super.key, required this.game});

  @override
  State<SkillTreeScreen> createState() => _SkillTreeScreenState();
}

class _SkillTreeScreenState extends State<SkillTreeScreen> {
  SkillTreePath selectedPath = SkillTreePath.fire;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black87,
      child: SafeArea(
        child: Column(
          children: [
            _header(),
            _pathSelector(),
            Expanded(child: _skillList()),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(0xFF1A0A00),
        border: Border(bottom: BorderSide(color: Color(0xFF885500))),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => widget.game.hideSkillTree(),
            child: Icon(Icons.arrow_back, color: Color(0xFFFF8800)),
          ),
          SizedBox(width: 16),
          Text(
            'YETENEK AĞACI',
            style: TextStyle(
              color: Color(0xFFFF8800),
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          Spacer(),
          Icon(Icons.star, color: Color(0xFFFFDD00), size: 18),
          SizedBox(width: 4),
          Text(
            '${widget.game.gameState.skillPoints} SP',
            style: TextStyle(color: Color(0xFFFFDD00), fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _pathSelector() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _pathTab(SkillTreePath.fire, 'Ateş Yolu', Color(0xFFFF6600), Icons.local_fire_department),
          _pathTab(SkillTreePath.endurance, 'Dayanıklılık', Color(0xFF44AA44), Icons.shield),
          _pathTab(SkillTreePath.agility, 'Çeviklik', Color(0xFF4488FF), Icons.speed),
        ],
      ),
    );
  }

  Widget _pathTab(SkillTreePath path, String name, Color color, IconData icon) {
    final isSelected = selectedPath == path;
    final level = widget.game.gameState.skillTreeLevels[path] ?? 0;
    return GestureDetector(
      onTap: () => setState(() => selectedPath = path),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? color : Colors.grey.shade700),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            SizedBox(width: 6),
            Column(
              children: [
                Text(name, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
                Text('Lv.$level', style: TextStyle(color: Colors.grey, fontSize: 9)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _skillList() {
    final nodes = SkillTreeSystem.skillNodes[selectedPath]!;
    final currentLevel = widget.game.gameState.skillTreeLevels[selectedPath] ?? 0;

    return ListView.builder(
      padding: EdgeInsets.all(12),
      itemCount: nodes.length,
      itemBuilder: (context, index) {
        final node = nodes[index];
        final isUnlocked = index < currentLevel;
        final isNext = index == currentLevel;
        final canAfford = widget.game.gameState.skillPoints >= node.cost;

        return Container(
          margin: EdgeInsets.only(bottom: 8),
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isUnlocked ? Color(0xFF1A2A1A) : Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isUnlocked
                  ? Color(0xFF44AA44)
                  : isNext
                      ? Color(0xFFFF8800)
                      : Colors.grey.shade800,
              width: isNext ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isUnlocked ? Color(0xFF44AA44) : Color(0xFF333333),
                ),
                child: Center(
                  child: isUnlocked
                      ? Icon(Icons.check, color: Colors.white, size: 18)
                      : Text('${node.level}', style: TextStyle(color: Colors.white, fontSize: 14)),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      node.name,
                      style: TextStyle(
                        color: isUnlocked ? Color(0xFF88FF88) : Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(node.description, style: TextStyle(color: Colors.grey, fontSize: 11)),
                  ],
                ),
              ),
              if (isNext && canAfford)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      SkillTreeSystem.upgrade(widget.game.gameState, selectedPath);
                    });
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Color(0xFFFF8800),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '${node.cost} SP',
                      style: TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                )
              else if (isNext && !canAfford)
                Text('${node.cost} SP', style: TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        );
      },
    );
  }
}
