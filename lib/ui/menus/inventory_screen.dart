import 'package:flutter/material.dart';
import '../../game/constants.dart';
import '../../game/flame_keeper_game.dart';
import '../../game/game_state.dart';
import '../../systems/loot_system.dart';

class InventoryScreen extends StatelessWidget {
  final FlameKeeperGame game;
  const InventoryScreen({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black87,
      child: SafeArea(
        child: Column(
          children: [
            _header(),
            Expanded(
              child: Row(
                children: [
                  // Inventory
                  Expanded(flex: 3, child: _inventoryList()),
                  // Equipped Runes
                  Expanded(flex: 2, child: _equippedRunes()),
                ],
              ),
            ),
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
            onTap: () => game.hideInventory(),
            child: Icon(Icons.arrow_back, color: Color(0xFFFF8800)),
          ),
          SizedBox(width: 16),
          Text(
            'ENVANTER',
            style: TextStyle(
              color: Color(0xFFFF8800),
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          Spacer(),
          Icon(Icons.eco, color: GameConstants.seedGold, size: 18),
          SizedBox(width: 4),
          Text(
            '${game.gameState.seeds}',
            style: TextStyle(color: GameConstants.seedGold, fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _inventoryList() {
    final items = game.gameState.inventory;
    if (items.isEmpty) {
      return Center(
        child: Text('Envanter boş', style: TextStyle(color: Colors.grey)),
      );
    }
    return ListView.builder(
      padding: EdgeInsets.all(8),
      itemCount: items.length,
      itemBuilder: (context, index) => _itemCard(items[index], index),
    );
  }

  Widget _itemCard(ItemData item, int index) {
    final rarityColor = _rarityColor(item.rarity);
    return Container(
      margin: EdgeInsets.only(bottom: 6),
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: rarityColor.withOpacity(0.5), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: rarityColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: rarityColor, width: 1),
            ),
            child: Center(
              child: Icon(
                item.type == ItemType.healthPotion ? Icons.favorite : Icons.bolt,
                color: rarityColor,
                size: 18,
              ),
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: TextStyle(color: rarityColor, fontSize: 13, fontWeight: FontWeight.bold)),
                Text(item.description, style: TextStyle(color: Colors.grey, fontSize: 10)),
              ],
            ),
          ),
          if (item.quantity > 1)
            Text('x${item.quantity}', style: TextStyle(color: Colors.white70, fontSize: 12)),
          SizedBox(width: 8),
          if (item.type == ItemType.healthPotion || item.type == ItemType.energyPotion)
            GestureDetector(
              onTap: () => LootSystem.usePotion(game.gameState, index),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Color(0xFF2A4A2A),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('Kullan', style: TextStyle(color: Colors.green, fontSize: 11)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _equippedRunes() {
    return Container(
      margin: EdgeInsets.all(8),
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Color(0xFF0A0A1A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color(0xFF4444AA), width: 1),
      ),
      child: Column(
        children: [
          Text(
            'RÜNLER',
            style: TextStyle(color: Color(0xFF8888FF), fontSize: 14, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text('(Maks. 3)', style: TextStyle(color: Colors.grey, fontSize: 10)),
          SizedBox(height: 8),
          ...List.generate(3, (i) {
            if (i < game.gameState.equippedRunes.length) {
              final rune = game.gameState.equippedRunes[i];
              return Container(
                margin: EdgeInsets.only(bottom: 6),
                padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Color(0xFF1A1A2A),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _rarityColor(rune.rarity), width: 0.5),
                ),
                child: Column(
                  children: [
                    Text(rune.name, style: TextStyle(color: _rarityColor(rune.rarity), fontSize: 10)),
                    Text(rune.description, style: TextStyle(color: Colors.grey, fontSize: 8)),
                    GestureDetector(
                      onTap: () => LootSystem.unequipRune(game.gameState, i),
                      child: Text('Çıkar', style: TextStyle(color: Colors.red, fontSize: 9)),
                    ),
                  ],
                ),
              );
            }
            return Container(
              margin: EdgeInsets.only(bottom: 6),
              height: 40,
              decoration: BoxDecoration(
                color: Color(0xFF111122),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.grey.shade800, width: 0.5),
              ),
              child: Center(child: Text('Boş Slot', style: TextStyle(color: Colors.grey.shade700, fontSize: 10))),
            );
          }),
        ],
      ),
    );
  }

  Color _rarityColor(Rarity rarity) {
    return switch (rarity) {
      Rarity.common => GameConstants.rarityCommon,
      Rarity.uncommon => GameConstants.rarityUncommon,
      Rarity.rare => GameConstants.rarityRare,
      Rarity.epic => GameConstants.rarityEpic,
      Rarity.legendary => GameConstants.rarityLegendary,
    };
  }
}
