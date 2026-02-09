import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import '../game/constants.dart';

/// Utility class for programmatic Canvas drawing - no assets needed
class SpritePainter {
  static final Random _rng = Random();

  // ── Ignis (Player) ──────────────────────────────────────────
  static void drawIgnis(Canvas canvas, Vector2 size, double animTime, double healthPercent) {
    final cx = size.x / 2;
    final cy = size.y / 2;
    final radius = size.x * 0.3;

    // Glow aura
    final glowPaint = Paint()
      ..color = GameConstants.ignisGlow.withOpacity(0.2 + 0.1 * sin(animTime * 5))
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(Offset(cx, cy), radius * 2, glowPaint);

    // Body (ember core)
    final bodyPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          GameConstants.ignisHot,
          GameConstants.ignisCore,
          GameConstants.ignisOuter.withOpacity(0.6),
        ],
        stops: [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: radius));
    canvas.drawCircle(Offset(cx, cy), radius, bodyPaint);

    // Eyes
    final eyePaint = Paint()..color = Color(0xFF000000);
    canvas.drawCircle(Offset(cx - 4, cy - 3), 2.5, eyePaint);
    canvas.drawCircle(Offset(cx + 4, cy - 3), 2.5, eyePaint);
    final eyeHighlight = Paint()..color = Color(0xFFFFFFFF);
    canvas.drawCircle(Offset(cx - 3.5, cy - 4), 1, eyeHighlight);
    canvas.drawCircle(Offset(cx + 4.5, cy - 4), 1, eyeHighlight);

    // Flame particles on top
    for (int i = 0; i < 5; i++) {
      final angle = (animTime * 3 + i * 1.2) % (2 * pi);
      final flameX = cx + sin(angle + i) * radius * 0.4;
      final flameY = cy - radius * 0.5 - (animTime * 20 + i * 5) % 15;
      final flameSize = 2.0 + sin(animTime * 6 + i) * 1.5;
      final flameColor = i.isEven ? GameConstants.ignisGlow : GameConstants.ignisOuter;
      final flamePaint = Paint()
        ..color = flameColor.withOpacity(0.7 + 0.3 * sin(animTime * 8 + i))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawCircle(Offset(flameX, flameY), flameSize, flamePaint);
    }

    // Health indicator: dim when low
    if (healthPercent < 0.3) {
      final dimPaint = Paint()
        ..color = Color(0x44000000)
        ..blendMode = BlendMode.srcATop;
      canvas.drawCircle(Offset(cx, cy), radius, dimPaint);
    }
  }

  // ── Shadow Slime ────────────────────────────────────────────
  static void drawShadowSlime(Canvas canvas, Vector2 size, double animTime) {
    final cx = size.x / 2;
    final cy = size.y * 0.6;
    final squish = 1.0 + 0.1 * sin(animTime * 4);
    final w = size.x * 0.35 * squish;
    final h = size.y * 0.3 / squish;

    final bodyPaint = Paint()
      ..shader = RadialGradient(
        colors: [Color(0xFF553388), Color(0xFF221144)],
      ).createShader(Rect.fromCenter(center: Offset(cx, cy), width: w * 2, height: h * 2));
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: w * 2, height: h * 2), bodyPaint);

    // Shadow eyes
    final eyePaint = Paint()..color = Color(0xFFFF00FF);
    canvas.drawCircle(Offset(cx - 5, cy - 3), 2, eyePaint);
    canvas.drawCircle(Offset(cx + 5, cy - 3), 2, eyePaint);
  }

  // ── Dark Vine ───────────────────────────────────────────────
  static void drawDarkVine(Canvas canvas, Vector2 size, double animTime) {
    final cx = size.x / 2;
    final cy = size.y / 2;
    final vinePaint = Paint()
      ..color = Color(0xFF114411)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 4; i++) {
      final path = Path();
      final angle = i * pi / 2 + animTime * 0.5;
      path.moveTo(cx, cy);
      path.quadraticBezierTo(
        cx + cos(angle) * 15,
        cy + sin(angle) * 15,
        cx + cos(angle) * size.x * 0.4,
        cy + sin(angle) * size.y * 0.4,
      );
      canvas.drawPath(path, vinePaint);
    }

    // Core
    final corePaint = Paint()..color = Color(0xFF662266);
    canvas.drawCircle(Offset(cx, cy), 5, corePaint);
    final eyePaint = Paint()..color = Color(0xFFFF3366);
    canvas.drawCircle(Offset(cx, cy), 2, eyePaint);
  }

  // ── Shadow Wolf ─────────────────────────────────────────────
  static void drawShadowWolf(Canvas canvas, Vector2 size, double animTime) {
    final cx = size.x / 2;
    final cy = size.y / 2;

    // Body
    final bodyPaint = Paint()..color = Color(0xFF332244);
    final bodyPath = Path();
    bodyPath.moveTo(cx - 12, cy + 5);
    bodyPath.lineTo(cx - 8, cy - 8);
    bodyPath.lineTo(cx - 4, cy - 12); // ear
    bodyPath.lineTo(cx, cy - 6);
    bodyPath.lineTo(cx + 4, cy - 12); // ear
    bodyPath.lineTo(cx + 8, cy - 8);
    bodyPath.lineTo(cx + 14, cy);
    bodyPath.lineTo(cx + 16, cy + 5); // tail
    bodyPath.lineTo(cx + 10, cy + 8);
    bodyPath.lineTo(cx - 10, cy + 8);
    bodyPath.close();
    canvas.drawPath(bodyPath, bodyPaint);

    // Eyes
    final eyePaint = Paint()..color = Color(0xFFFF4444);
    canvas.drawCircle(Offset(cx - 4, cy - 4), 2, eyePaint);
    canvas.drawCircle(Offset(cx + 4, cy - 4), 2, eyePaint);

    // Shadow aura
    final auraPaint = Paint()
      ..color = Color(0x33660066)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(Offset(cx, cy), 16, auraPaint);
  }

  // ── Corrupted Treant ────────────────────────────────────────
  static void drawCorruptedTreant(Canvas canvas, Vector2 size, double animTime) {
    final cx = size.x / 2;
    final cy = size.y / 2;

    // Trunk
    final trunkPaint = Paint()..color = Color(0xFF443322);
    canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy + 4), width: 12, height: 18), trunkPaint);

    // Branches
    final branchPaint = Paint()
      ..color = Color(0xFF335522)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < 3; i++) {
      final angle = -pi / 2 + (i - 1) * 0.8 + sin(animTime * 2 + i) * 0.15;
      canvas.drawLine(
        Offset(cx, cy - 5),
        Offset(cx + cos(angle) * 14, cy - 5 + sin(angle) * 14),
        branchPaint,
      );
    }

    // Corruption
    final corruptPaint = Paint()..color = Color(0xFF993388).withOpacity(0.5 + 0.3 * sin(animTime * 3));
    canvas.drawCircle(Offset(cx, cy), 8, corruptPaint);

    // Eyes
    final eyePaint = Paint()..color = Color(0xFFFF0066);
    canvas.drawCircle(Offset(cx - 3, cy - 2), 2, eyePaint);
    canvas.drawCircle(Offset(cx + 3, cy - 2), 2, eyePaint);
  }

  // ── Ice Wisp ────────────────────────────────────────────────
  static void drawIceWisp(Canvas canvas, Vector2 size, double animTime) {
    final cx = size.x / 2;
    final cy = size.y / 2;
    final float = sin(animTime * 3) * 3;

    final glowPaint = Paint()
      ..color = Color(0x4488CCFF)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(Offset(cx, cy + float), 12, glowPaint);

    final corePaint = Paint()
      ..shader = RadialGradient(
        colors: [Color(0xFFFFFFFF), Color(0xFF88CCFF)],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy + float), radius: 6));
    canvas.drawCircle(Offset(cx, cy + float), 6, corePaint);

    // Sparkles
    for (int i = 0; i < 4; i++) {
      final angle = animTime * 2 + i * pi / 2;
      final sx = cx + cos(angle) * 10;
      final sy = cy + float + sin(angle) * 10;
      final sparkPaint = Paint()..color = Color(0xAADDEEFF);
      canvas.drawCircle(Offset(sx, sy), 1.5, sparkPaint);
    }
  }

  // ── Frost Golem ─────────────────────────────────────────────
  static void drawFrostGolem(Canvas canvas, Vector2 size, double animTime) {
    final cx = size.x / 2;
    final cy = size.y / 2;

    // Body
    final bodyPaint = Paint()..color = Color(0xFF6699BB);
    canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy + 2), width: 18, height: 22), bodyPaint);

    // Ice armor detail
    final icePaint = Paint()..color = Color(0xFFAADDFF);
    canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy - 2), width: 14, height: 8), icePaint);

    // Head
    canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy - 10), width: 12, height: 8), bodyPaint);

    // Eyes
    final eyePaint = Paint()..color = Color(0xFF0044FF);
    canvas.drawCircle(Offset(cx - 3, cy - 10), 2, eyePaint);
    canvas.drawCircle(Offset(cx + 3, cy - 10), 2, eyePaint);

    // Frost aura
    final auraPaint = Paint()
      ..color = Color(0x2288CCFF)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawCircle(Offset(cx, cy), 18, auraPaint);
  }

  // ── Snow Bat ────────────────────────────────────────────────
  static void drawSnowBat(Canvas canvas, Vector2 size, double animTime) {
    final cx = size.x / 2;
    final cy = size.y / 2;
    final wingFlap = sin(animTime * 8) * 0.4;

    // Wings
    final wingPaint = Paint()..color = Color(0xFF8899AA);
    final leftWing = Path();
    leftWing.moveTo(cx, cy);
    leftWing.quadraticBezierTo(cx - 15, cy - 10 + wingFlap * 10, cx - 18, cy + wingFlap * 5);
    leftWing.lineTo(cx, cy + 3);
    leftWing.close();
    canvas.drawPath(leftWing, wingPaint);

    final rightWing = Path();
    rightWing.moveTo(cx, cy);
    rightWing.quadraticBezierTo(cx + 15, cy - 10 + wingFlap * 10, cx + 18, cy + wingFlap * 5);
    rightWing.lineTo(cx, cy + 3);
    rightWing.close();
    canvas.drawPath(rightWing, wingPaint);

    // Body
    final bodyPaint = Paint()..color = Color(0xFF556677);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: 8, height: 10), bodyPaint);

    // Eyes
    final eyePaint = Paint()..color = Color(0xFFFF6666);
    canvas.drawCircle(Offset(cx - 2, cy - 2), 1.5, eyePaint);
    canvas.drawCircle(Offset(cx + 2, cy - 2), 1.5, eyePaint);
  }

  // ── Lava Slime ──────────────────────────────────────────────
  static void drawLavaSlime(Canvas canvas, Vector2 size, double animTime) {
    final cx = size.x / 2;
    final cy = size.y * 0.6;
    final squish = 1.0 + 0.12 * sin(animTime * 3);

    final bodyPaint = Paint()
      ..shader = RadialGradient(
        colors: [Color(0xFFFF6600), Color(0xFFCC2200)],
      ).createShader(Rect.fromCenter(center: Offset(cx, cy), width: 24, height: 20));
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: 22 * squish, height: 18 / squish),
      bodyPaint,
    );

    // Lava bubbles
    for (int i = 0; i < 3; i++) {
      final bx = cx - 6 + i * 6.0;
      final by = cy - 4 + sin(animTime * 5 + i * 2) * 2;
      final bubblePaint = Paint()..color = Color(0xFFFFAA00);
      canvas.drawCircle(Offset(bx, by), 1.5, bubblePaint);
    }

    // Eyes
    final eyePaint = Paint()..color = Color(0xFFFFFF00);
    canvas.drawCircle(Offset(cx - 4, cy - 2), 2, eyePaint);
    canvas.drawCircle(Offset(cx + 4, cy - 2), 2, eyePaint);
  }

  // ── Fire Imp ────────────────────────────────────────────────
  static void drawFireImp(Canvas canvas, Vector2 size, double animTime) {
    final cx = size.x / 2;
    final cy = size.y / 2;

    // Body
    final bodyPaint = Paint()..color = Color(0xFFAA2200);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy + 2), width: 14, height: 16), bodyPaint);

    // Horns
    final hornPaint = Paint()..color = Color(0xFF661100);
    canvas.drawLine(Offset(cx - 5, cy - 6), Offset(cx - 7, cy - 14), hornPaint..strokeWidth = 2);
    canvas.drawLine(Offset(cx + 5, cy - 6), Offset(cx + 7, cy - 14), hornPaint..strokeWidth = 2);

    // Fire on head
    final firePaint = Paint()
      ..color = Color(0xFFFF8800).withOpacity(0.7 + 0.3 * sin(animTime * 6))
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(Offset(cx, cy - 10), 4, firePaint);

    // Eyes
    final eyePaint = Paint()..color = Color(0xFFFFFF00);
    canvas.drawCircle(Offset(cx - 3, cy - 1), 2, eyePaint);
    canvas.drawCircle(Offset(cx + 3, cy - 1), 2, eyePaint);
  }

  // ── Rock Guardian ───────────────────────────────────────────
  static void drawRockGuardian(Canvas canvas, Vector2 size, double animTime) {
    final cx = size.x / 2;
    final cy = size.y / 2;

    // Body (rocky shape)
    final bodyPaint = Paint()..color = Color(0xFF665544);
    final bodyPath = Path();
    bodyPath.moveTo(cx - 10, cy + 10);
    bodyPath.lineTo(cx - 12, cy - 4);
    bodyPath.lineTo(cx - 6, cy - 12);
    bodyPath.lineTo(cx + 6, cy - 12);
    bodyPath.lineTo(cx + 12, cy - 4);
    bodyPath.lineTo(cx + 10, cy + 10);
    bodyPath.close();
    canvas.drawPath(bodyPath, bodyPaint);

    // Lava cracks
    final crackPaint = Paint()
      ..color = Color(0xFFFF4400).withOpacity(0.5 + 0.3 * sin(animTime * 2))
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(cx - 4, cy - 8), Offset(cx - 2, cy + 4), crackPaint);
    canvas.drawLine(Offset(cx + 2, cy - 6), Offset(cx + 4, cy + 6), crackPaint);

    // Eyes
    final eyePaint = Paint()..color = Color(0xFFFF8800);
    canvas.drawCircle(Offset(cx - 4, cy - 6), 2.5, eyePaint);
    canvas.drawCircle(Offset(cx + 4, cy - 6), 2.5, eyePaint);
  }

  // ── Shadow Phantom ──────────────────────────────────────────
  static void drawShadowPhantom(Canvas canvas, Vector2 size, double animTime) {
    final cx = size.x / 2;
    final cy = size.y / 2;
    final float = sin(animTime * 2) * 4;

    // Ghost body
    final bodyPaint = Paint()
      ..color = Color(0x88220044)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4);
    final bodyPath = Path();
    bodyPath.moveTo(cx - 10, cy + 8 + float);
    bodyPath.quadraticBezierTo(cx - 12, cy - 8 + float, cx, cy - 12 + float);
    bodyPath.quadraticBezierTo(cx + 12, cy - 8 + float, cx + 10, cy + 8 + float);
    for (int i = 0; i < 4; i++) {
      final x = cx + 10 - i * 5.0;
      bodyPath.quadraticBezierTo(x - 1, cy + 12 + float, x - 3, cy + 8 + float);
    }
    bodyPath.close();
    canvas.drawPath(bodyPath, bodyPaint);

    // Eyes
    final eyePaint = Paint()..color = Color(0xFFCC00FF);
    canvas.drawCircle(Offset(cx - 4, cy - 4 + float), 2.5, eyePaint);
    canvas.drawCircle(Offset(cx + 4, cy - 4 + float), 2.5, eyePaint);
  }

  // ── Dark Knight ─────────────────────────────────────────────
  static void drawDarkKnight(Canvas canvas, Vector2 size, double animTime) {
    final cx = size.x / 2;
    final cy = size.y / 2;

    // Armor body
    final armorPaint = Paint()..color = Color(0xFF222233);
    canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy + 2), width: 16, height: 20), armorPaint);

    // Helmet
    final helmetPaint = Paint()..color = Color(0xFF333344);
    canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy - 10), width: 14, height: 10), helmetPaint);
    // Visor
    canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy - 9), width: 10, height: 3), Paint()..color = Color(0xFF111122));

    // Eyes through visor
    final eyePaint = Paint()..color = Color(0xFFFF0044);
    canvas.drawCircle(Offset(cx - 3, cy - 9), 1.5, eyePaint);
    canvas.drawCircle(Offset(cx + 3, cy - 9), 1.5, eyePaint);

    // Sword
    final swordPaint = Paint()..color = Color(0xFF8888AA)..strokeWidth = 2;
    final swordAngle = sin(animTime * 2) * 0.2;
    canvas.drawLine(
      Offset(cx + 10, cy - 4),
      Offset(cx + 10 + cos(swordAngle - pi / 4) * 14, cy - 4 + sin(swordAngle - pi / 4) * 14),
      swordPaint,
    );

    // Dark aura
    final auraPaint = Paint()
      ..color = Color(0x22440066)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(Offset(cx, cy), 18, auraPaint);
  }

  // ── Void Mage ───────────────────────────────────────────────
  static void drawVoidMage(Canvas canvas, Vector2 size, double animTime) {
    final cx = size.x / 2;
    final cy = size.y / 2;

    // Robe
    final robePaint = Paint()..color = Color(0xFF110033);
    final robePath = Path();
    robePath.moveTo(cx - 8, cy - 8);
    robePath.lineTo(cx + 8, cy - 8);
    robePath.lineTo(cx + 12, cy + 10);
    robePath.lineTo(cx - 12, cy + 10);
    robePath.close();
    canvas.drawPath(robePath, robePaint);

    // Hood
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy - 10), width: 16, height: 12), robePaint);

    // Eyes
    final eyePaint = Paint()..color = Color(0xFF9900FF);
    canvas.drawCircle(Offset(cx - 3, cy - 10), 2, eyePaint);
    canvas.drawCircle(Offset(cx + 3, cy - 10), 2, eyePaint);

    // Void orb
    final orbPaint = Paint()
      ..color = Color(0xFF6600CC).withOpacity(0.5 + 0.3 * sin(animTime * 4))
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(Offset(cx, cy + 14), 5 + sin(animTime * 3) * 1.5, orbPaint);
  }

  // ── Boss: Ancient Treant Lord ───────────────────────────────
  static void drawTreantLord(Canvas canvas, Vector2 size, double animTime) {
    final cx = size.x / 2;
    final cy = size.y / 2;

    // Massive trunk
    final trunkPaint = Paint()..color = Color(0xFF3D2817);
    canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy + 8), width: 30, height: 40), trunkPaint);

    // Crown of branches
    final branchPaint = Paint()
      ..color = Color(0xFF2D5A27)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < 6; i++) {
      final angle = -pi / 2 + (i - 2.5) * 0.5 + sin(animTime * 1.5 + i) * 0.1;
      canvas.drawLine(
        Offset(cx, cy - 10),
        Offset(cx + cos(angle) * 28, cy - 10 + sin(angle) * 28),
        branchPaint,
      );
    }

    // Corruption veins
    final corruptPaint = Paint()
      ..color = Color(0xFF993388).withOpacity(0.4 + 0.3 * sin(animTime * 2))
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(cx - 8, cy - 5), Offset(cx - 12, cy + 20), corruptPaint);
    canvas.drawLine(Offset(cx + 8, cy - 5), Offset(cx + 12, cy + 20), corruptPaint);

    // Face
    final eyePaint = Paint()..color = Color(0xFFFF0066);
    canvas.drawCircle(Offset(cx - 6, cy - 2), 4, eyePaint);
    canvas.drawCircle(Offset(cx + 6, cy - 2), 4, eyePaint);
    final mouthPaint = Paint()..color = Color(0xFF660033)..strokeWidth = 2..style = PaintingStyle.stroke;
    canvas.drawArc(Rect.fromCenter(center: Offset(cx, cy + 6), width: 14, height: 8), 0, pi, false, mouthPaint);
  }

  // ── Boss: Frost Dragon ─────────────────────────────────────
  static void drawFrostDragon(Canvas canvas, Vector2 size, double animTime) {
    final cx = size.x / 2;
    final cy = size.y / 2;

    // Body
    final bodyPaint = Paint()
      ..shader = RadialGradient(
        colors: [Color(0xFF88CCFF), Color(0xFF4466AA)],
      ).createShader(Rect.fromCenter(center: Offset(cx, cy), width: 50, height: 40));
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy + 4), width: 40, height: 28), bodyPaint);

    // Head
    final headPaint = Paint()..color = Color(0xFF6699CC);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + 18, cy - 8), width: 18, height: 14), headPaint);

    // Wings
    final wingPaint = Paint()..color = Color(0xFF88AACC).withOpacity(0.7);
    final wingFlap = sin(animTime * 3) * 5;
    final leftWing = Path();
    leftWing.moveTo(cx - 5, cy - 2);
    leftWing.quadraticBezierTo(cx - 20, cy - 25 + wingFlap, cx - 28, cy - 10 + wingFlap);
    leftWing.lineTo(cx - 5, cy + 4);
    leftWing.close();
    canvas.drawPath(leftWing, wingPaint);

    // Tail
    final tailPaint = Paint()..color = Color(0xFF5588AA)..strokeWidth = 4..style = PaintingStyle.stroke;
    final tailPath = Path();
    tailPath.moveTo(cx - 18, cy + 4);
    tailPath.quadraticBezierTo(cx - 28, cy + 10, cx - 32, cy + sin(animTime * 2) * 5);
    canvas.drawPath(tailPath, tailPaint);

    // Eyes
    final eyePaint = Paint()..color = Color(0xFF00CCFF);
    canvas.drawCircle(Offset(cx + 20, cy - 10), 3, eyePaint);

    // Ice breath particles
    final breathPaint = Paint()
      ..color = Color(0x6688CCFF)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4);
    for (int i = 0; i < 3; i++) {
      final bx = cx + 28 + i * 6 + sin(animTime * 4 + i) * 3;
      final by = cy - 8 + cos(animTime * 3 + i) * 4;
      canvas.drawCircle(Offset(bx, by), 3 - i * 0.5, breathPaint);
    }
  }

  // ── Boss: Magma Titan ──────────────────────────────────────
  static void drawMagmaTitan(Canvas canvas, Vector2 size, double animTime) {
    final cx = size.x / 2;
    final cy = size.y / 2;

    // Body
    final bodyPaint = Paint()..color = Color(0xFF554433);
    final bodyPath = Path();
    bodyPath.moveTo(cx - 18, cy + 16);
    bodyPath.lineTo(cx - 20, cy - 8);
    bodyPath.lineTo(cx - 10, cy - 18);
    bodyPath.lineTo(cx + 10, cy - 18);
    bodyPath.lineTo(cx + 20, cy - 8);
    bodyPath.lineTo(cx + 18, cy + 16);
    bodyPath.close();
    canvas.drawPath(bodyPath, bodyPaint);

    // Magma cracks
    final magmaPaint = Paint()
      ..color = Color(0xFFFF4400).withOpacity(0.6 + 0.3 * sin(animTime * 3))
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(cx - 8, cy - 14), Offset(cx - 10, cy + 10), magmaPaint);
    canvas.drawLine(Offset(cx + 4, cy - 12), Offset(cx + 8, cy + 12), magmaPaint);
    canvas.drawLine(Offset(cx - 2, cy - 6), Offset(cx + 6, cy + 4), magmaPaint);

    // Arms
    canvas.drawRect(Rect.fromLTWH(cx - 26, cy - 6, 8, 18), bodyPaint);
    canvas.drawRect(Rect.fromLTWH(cx + 18, cy - 6, 8, 18), bodyPaint);

    // Eyes
    final eyePaint = Paint()..color = Color(0xFFFFAA00);
    canvas.drawCircle(Offset(cx - 6, cy - 10), 3.5, eyePaint);
    canvas.drawCircle(Offset(cx + 6, cy - 10), 3.5, eyePaint);

    // Magma glow
    final glowPaint = Paint()
      ..color = Color(0x33FF4400)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(Offset(cx, cy), 25, glowPaint);
  }

  // ── Boss: Shadow Lord Nyx ──────────────────────────────────
  static void drawShadowLordNyx(Canvas canvas, Vector2 size, double animTime, int phase) {
    final cx = size.x / 2;
    final cy = size.y / 2;

    // Aura intensity based on phase
    final auraIntensity = 0.3 + phase * 0.15;
    final auraPaint = Paint()
      ..color = Color(0xFF330066).withOpacity(auraIntensity + 0.1 * sin(animTime * 2))
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 15 + phase * 5.0);
    canvas.drawCircle(Offset(cx, cy), 30 + phase * 5.0, auraPaint);

    // Cape/Robe
    final robePaint = Paint()..color = Color(0xFF110022);
    final robePath = Path();
    robePath.moveTo(cx - 14, cy - 14);
    robePath.lineTo(cx + 14, cy - 14);
    robePath.lineTo(cx + 20, cy + 18);
    robePath.quadraticBezierTo(cx, cy + 22, cx - 20, cy + 18);
    robePath.close();
    canvas.drawPath(robePath, robePaint);

    // Crown/Horns
    final hornPaint = Paint()..color = Color(0xFF440088);
    canvas.drawLine(Offset(cx - 8, cy - 14), Offset(cx - 12, cy - 26), hornPaint..strokeWidth = 3);
    canvas.drawLine(Offset(cx + 8, cy - 14), Offset(cx + 12, cy - 26), hornPaint..strokeWidth = 3);
    if (phase >= 2) {
      canvas.drawLine(Offset(cx, cy - 16), Offset(cx, cy - 30), hornPaint..strokeWidth = 3);
    }

    // Face
    final facePaint = Paint()..color = Color(0xFF220044);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy - 10), width: 18, height: 14), facePaint);

    // Eyes (more intense with phase)
    final eyeColor = phase == 0 ? Color(0xFFCC00FF) : phase == 1 ? Color(0xFFFF0066) : Color(0xFFFF0000);
    final eyePaint = Paint()
      ..color = eyeColor
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawCircle(Offset(cx - 4, cy - 11), 3, eyePaint);
    canvas.drawCircle(Offset(cx + 4, cy - 11), 3, eyePaint);

    // Void orbs (more with phase)
    for (int i = 0; i < phase + 2; i++) {
      final angle = animTime * 1.5 + i * (2 * pi / (phase + 2));
      final orbDist = 22.0 + phase * 4;
      final ox = cx + cos(angle) * orbDist;
      final oy = cy + sin(angle) * orbDist;
      final orbPaint = Paint()
        ..color = Color(0xFF6600CC).withOpacity(0.6)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawCircle(Offset(ox, oy), 4, orbPaint);
    }
  }

  // ── Effects ─────────────────────────────────────────────────
  static void drawFireball(Canvas canvas, double radius, double animTime) {
    final corePaint = Paint()
      ..shader = RadialGradient(
        colors: [Color(0xFFFFFFCC), Color(0xFFFF6600), Color(0xFFCC3300)],
        stops: [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius));
    canvas.drawCircle(Offset.zero, radius, corePaint);

    final glowPaint = Paint()
      ..color = Color(0x44FF6600)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(Offset.zero, radius * 1.5, glowPaint);
  }

  static void drawFlameWave(Canvas canvas, double radius, double animTime) {
    final wavePaint = Paint()
      ..color = Color(0x88FF6600)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(Offset.zero, radius, wavePaint);

    final innerPaint = Paint()
      ..color = Color(0x33FFAA00)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawCircle(Offset.zero, radius * 0.8, innerPaint);
  }

  static void drawFireShield(Canvas canvas, double radius, double animTime) {
    for (int i = 0; i < 8; i++) {
      final angle = animTime * 2 + i * pi / 4;
      final x = cos(angle) * radius;
      final y = sin(angle) * radius;
      final flamePaint = Paint()
        ..color = Color(0xAAFF8800)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawCircle(Offset(x, y), 5, flamePaint);
    }

    final ringPaint = Paint()
      ..color = Color(0x44FFAA00)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(Offset.zero, radius, ringPaint);
  }

  static void drawGroundSlam(Canvas canvas, double radius, double animTime) {
    final wavePaint = Paint()
      ..color = Color(0x66CC6600)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6 - animTime * 4
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(Offset.zero, radius, wavePaint);

    // Rock debris
    for (int i = 0; i < 6; i++) {
      final angle = i * pi / 3;
      final dist = radius * 0.8;
      final rockPaint = Paint()..color = Color(0xFF887766);
      canvas.drawRect(
        Rect.fromCenter(center: Offset(cos(angle) * dist, sin(angle) * dist), width: 4, height: 4),
        rockPaint,
      );
    }
  }

  // ── Tiles ───────────────────────────────────────────────────
  static void drawTile(Canvas canvas, Rect rect, BiomeType biome, bool isWall) {
    final Paint paint;
    if (isWall) {
      switch (biome) {
        case BiomeType.forest:
          paint = Paint()..color = Color(0xFF1A3A15);
        case BiomeType.ice:
          paint = Paint()..color = Color(0xFF336688);
        case BiomeType.volcano:
          paint = Paint()..color = Color(0xFF4A2A1A);
        case BiomeType.dark:
          paint = Paint()..color = Color(0xFF110022);
        case BiomeType.village:
          paint = Paint()..color = Color(0xFF5A4A3A);
      }
    } else {
      switch (biome) {
        case BiomeType.forest:
          paint = Paint()..color = Color(0xFF2D5A27);
        case BiomeType.ice:
          paint = Paint()..color = Color(0xFF88BBDD);
        case BiomeType.volcano:
          paint = Paint()..color = Color(0xFF6B3A2A);
        case BiomeType.dark:
          paint = Paint()..color = Color(0xFF1A0033);
        case BiomeType.village:
          paint = Paint()..color = Color(0xFF8B7355);
      }
    }
    canvas.drawRect(rect, paint);

    // Subtle grid line
    final gridPaint = Paint()
      ..color = Color(0x11FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    canvas.drawRect(rect, gridPaint);
  }

  // ── Loot Drop ───────────────────────────────────────────────
  static void drawLootDrop(Canvas canvas, double size, Rarity rarity, double animTime) {
    final color = _rarityColor(rarity);
    final float = sin(animTime * 3) * 2;

    final glowPaint = Paint()
      ..color = color.withOpacity(0.3)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(Offset(0, float), size * 0.8, glowPaint);

    final itemPaint = Paint()..color = color;
    canvas.drawRect(
      Rect.fromCenter(center: Offset(0, float), width: size * 0.5, height: size * 0.5),
      itemPaint,
    );
  }

  static Color _rarityColor(Rarity rarity) {
    switch (rarity) {
      case Rarity.common:
        return GameConstants.rarityCommon;
      case Rarity.uncommon:
        return GameConstants.rarityUncommon;
      case Rarity.rare:
        return GameConstants.rarityRare;
      case Rarity.epic:
        return GameConstants.rarityEpic;
      case Rarity.legendary:
        return GameConstants.rarityLegendary;
    }
  }

  // ── NPC ─────────────────────────────────────────────────────
  static void drawNpc(Canvas canvas, Vector2 size, double animTime, Color robeColor) {
    final cx = size.x / 2;
    final cy = size.y / 2;

    // Body
    final robePaint = Paint()..color = robeColor;
    canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy + 3), width: 14, height: 18), robePaint);

    // Head
    final skinPaint = Paint()..color = Color(0xFFDDBB99);
    canvas.drawCircle(Offset(cx, cy - 8), 7, skinPaint);

    // Eyes
    final eyePaint = Paint()..color = Color(0xFF222222);
    canvas.drawCircle(Offset(cx - 2.5, cy - 8.5), 1.2, eyePaint);
    canvas.drawCircle(Offset(cx + 2.5, cy - 8.5), 1.2, eyePaint);

    // Indicator
    final indicatorPaint = Paint()
      ..color = Color(0xFFFFFF00).withOpacity(0.5 + 0.5 * sin(animTime * 3));
    canvas.drawCircle(Offset(cx, cy - 20), 3, indicatorPaint);
  }

  // ── Seed (Currency) ─────────────────────────────────────────
  static void drawSeed(Canvas canvas, double size, double animTime) {
    final float = sin(animTime * 4) * 1.5;
    final glowPaint = Paint()
      ..color = Color(0x44FFD700)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(Offset(0, float), size * 0.6, glowPaint);

    final seedPaint = Paint()..color = GameConstants.seedGold;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, float), width: size * 0.4, height: size * 0.5),
      seedPaint,
    );
  }

  // ── Portal / Door ───────────────────────────────────────────
  static void drawPortal(Canvas canvas, double size, double animTime) {
    final glowPaint = Paint()
      ..color = Color(0x448800FF)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(Offset.zero, size * 0.6, glowPaint);

    for (int i = 0; i < 3; i++) {
      final ringPaint = Paint()
        ..color = Color(0xAA6600CC).withOpacity(0.3 + 0.2 * sin(animTime * 3 + i))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(Offset.zero, size * (0.3 + i * 0.1) + sin(animTime * 2 + i) * 2, ringPaint);
    }
  }
}
