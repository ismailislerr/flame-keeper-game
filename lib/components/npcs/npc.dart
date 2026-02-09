import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../../game/flame_keeper_game.dart';
import '../../utils/sprite_painter.dart';
import '../player/ignis.dart';

enum NpcType { elder, blacksmith, healer, merchant }

class NpcData {
  final String name;
  final NpcType type;
  final List<String> dialogLines;
  final Color robeColor;

  NpcData({
    required this.name,
    required this.type,
    required this.dialogLines,
    required this.robeColor,
  });
}

class Npc extends PositionComponent with HasGameReference<FlameKeeperGame>, CollisionCallbacks {
  final NpcData data;
  double _animTime = 0;
  bool _playerNearby = false;

  Npc({required this.data, required Vector2 position})
      : super(position: position, size: Vector2(24, 32), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(CircleHitbox(radius: 20));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _animTime += dt;
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Ignis) {
      _playerNearby = true;
      game.showNpcInteraction(data);
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);
    if (other is Ignis) {
      _playerNearby = false;
      game.hideNpcInteraction();
    }
  }

  @override
  void render(Canvas canvas) {
    SpritePainter.drawNpc(canvas, size, _animTime, data.robeColor);
  }

  static List<NpcData> villageNpcs() {
    return [
      NpcData(
        name: 'Yaşlı Bilge Aeron',
        type: NpcType.elder,
        robeColor: Color(0xFF8B4513),
        dialogLines: [
          'Hoş geldin, Ignis. Orbis dünyası karanlığa gömüldü.',
          'Ebedi Alev söndürüldüğünde, gölge yaratıklar istila etti.',
          'Sen, son ateş taşıyıcısın. Alevi geri getirmelisin!',
          'Önce ormandaki karanlığı temizlemelisin.',
        ],
      ),
      NpcData(
        name: 'Demirci Volkan',
        type: NpcType.blacksmith,
        robeColor: Color(0xFF555555),
        dialogLines: [
          'Rünlerin gücünü hafife alma!',
          'Savaşta topladığın rünleri kuşanarak güçlenebilirsin.',
          'Nadir rünler çok daha güçlüdür.',
        ],
      ),
      NpcData(
        name: 'Şifacı Lumina',
        type: NpcType.healer,
        robeColor: Color(0xFFDDDDDD),
        dialogLines: [
          'Ateşin sönmesine izin verme, küçük alev.',
          'Sağlık iksirleri düşmanlardan düşer.',
          'İyi dinlen, seni iyileştireyim.',
        ],
      ),
      NpcData(
        name: 'Tüccar Rowan',
        type: NpcType.merchant,
        robeColor: Color(0xFF006633),
        dialogLines: [
          'Tohumlar bu dünyada para yerine geçer.',
          'Düşmanları yendiğinde tohum toplarsın.',
          'Güzel mallarım var, bir göz at!',
        ],
      ),
    ];
  }
}
