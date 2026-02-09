import 'dart:ui';
import 'package:flame/components.dart';

class DamageNumber extends PositionComponent {
  final double damage;
  final bool isCritical;
  double _lifetime = 0;
  static const double maxLifetime = 0.8;

  DamageNumber({
    required Vector2 position,
    required this.damage,
    this.isCritical = false,
  }) : super(position: position, anchor: Anchor.center);

  @override
  void update(double dt) {
    super.update(dt);
    _lifetime += dt;
    position.y -= 40 * dt;
    if (_lifetime >= maxLifetime) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final opacity = (1 - _lifetime / maxLifetime).clamp(0.0, 1.0);
    final fontSize = isCritical ? 16.0 : 12.0;
    final color = isCritical ? Color(0xFFFF0000) : Color(0xFFFFFF00);

    final paragraphBuilder = ParagraphBuilder(ParagraphStyle(
      textAlign: TextAlign.center,
      fontSize: fontSize,
    ))
      ..pushStyle(TextStyle(
        color: color.withOpacity(opacity),
        fontSize: fontSize,
        fontWeight: isCritical ? FontWeight.bold : FontWeight.normal,
      ))
      ..addText(damage.toInt().toString());

    final paragraph = paragraphBuilder.build()
      ..layout(ParagraphConstraints(width: 60));
    canvas.drawParagraph(paragraph, Offset(-30, -fontSize / 2));
  }
}
