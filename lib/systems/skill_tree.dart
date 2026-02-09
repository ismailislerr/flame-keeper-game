import '../game/constants.dart';
import '../game/game_state.dart';

class SkillTreeSystem {
  static const int maxLevel = 10;

  static final Map<SkillTreePath, List<SkillNode>> skillNodes = {
    SkillTreePath.fire: [
      SkillNode(name: 'Ateş Gücü I', description: 'Saldırı +5', level: 1, cost: 1),
      SkillNode(name: 'Ateş Gücü II', description: 'Saldırı +10', level: 2, cost: 1),
      SkillNode(name: 'Yanma Efekti', description: 'Saldırılar yakma verir', level: 3, cost: 2),
      SkillNode(name: 'Ateş Gücü III', description: 'Saldırı +15', level: 4, cost: 2),
      SkillNode(name: 'Ateş Topu+', description: 'Ateş topu daha büyük', level: 5, cost: 3),
      SkillNode(name: 'Alev Dalgası+', description: 'Alev dalgası daha geniş', level: 6, cost: 3),
      SkillNode(name: 'İnferno', description: 'Tüm saldırılar +20%', level: 7, cost: 4),
      SkillNode(name: 'Ateş Gücü IV', description: 'Saldırı +25', level: 8, cost: 4),
      SkillNode(name: 'Ateş Ustası', description: 'Enerji maliyeti -20%', level: 9, cost: 5),
      SkillNode(name: 'Ebedi Alev', description: 'Saldırı gücü x2', level: 10, cost: 5),
    ],
    SkillTreePath.endurance: [
      SkillNode(name: 'Dayanıklılık I', description: 'Sağlık +10', level: 1, cost: 1),
      SkillNode(name: 'Dayanıklılık II', description: 'Sağlık +20', level: 2, cost: 1),
      SkillNode(name: 'Zırh', description: 'Hasar -10%', level: 3, cost: 2),
      SkillNode(name: 'Dayanıklılık III', description: 'Sağlık +30', level: 4, cost: 2),
      SkillNode(name: 'Kalkan+', description: 'Kalkan süresi +2sn', level: 5, cost: 3),
      SkillNode(name: 'Sağlık Yenileme', description: 'Yavaş sağlık yenileme', level: 6, cost: 3),
      SkillNode(name: 'Ağır Zırh', description: 'Hasar -20%', level: 7, cost: 4),
      SkillNode(name: 'Dayanıklılık IV', description: 'Sağlık +50', level: 8, cost: 4),
      SkillNode(name: 'İkinci Şans', description: 'Ölünce bir kez canlan', level: 9, cost: 5),
      SkillNode(name: 'Yenilmez', description: 'Sağlık x1.5', level: 10, cost: 5),
    ],
    SkillTreePath.agility: [
      SkillNode(name: 'Çeviklik I', description: 'Hız +8', level: 1, cost: 1),
      SkillNode(name: 'Çeviklik II', description: 'Hız +16', level: 2, cost: 1),
      SkillNode(name: 'Hızlı Dash', description: 'Dash bekleme -0.3sn', level: 3, cost: 2),
      SkillNode(name: 'Çeviklik III', description: 'Hız +24', level: 4, cost: 2),
      SkillNode(name: 'Çift Dash', description: 'Arka arkaya 2 dash', level: 5, cost: 3),
      SkillNode(name: 'Kaçınma', description: '%10 hasar kaçınma', level: 6, cost: 3),
      SkillNode(name: 'Hız Aşımı', description: 'Hız +40', level: 7, cost: 4),
      SkillNode(name: 'Çeviklik IV', description: 'Hız +50', level: 8, cost: 4),
      SkillNode(name: 'Gölge Adım', description: 'Dash sırasında görünmez', level: 9, cost: 5),
      SkillNode(name: 'Rüzgar Yürüyüşü', description: 'Hız x1.5', level: 10, cost: 5),
    ],
  };

  static bool canUpgrade(GameState state, SkillTreePath path) {
    final currentLevel = state.skillTreeLevels[path] ?? 0;
    if (currentLevel >= maxLevel) return false;
    final nodes = skillNodes[path]!;
    if (currentLevel >= nodes.length) return false;
    return state.skillPoints >= nodes[currentLevel].cost;
  }

  static bool upgrade(GameState state, SkillTreePath path) {
    if (!canUpgrade(state, path)) return false;
    final currentLevel = state.skillTreeLevels[path] ?? 0;
    final node = skillNodes[path]![currentLevel];
    state.skillPoints -= node.cost;
    state.skillTreeLevels[path] = currentLevel + 1;
    return true;
  }
}

class SkillNode {
  final String name;
  final String description;
  final int level;
  final int cost;

  SkillNode({
    required this.name,
    required this.description,
    required this.level,
    required this.cost,
  });
}
