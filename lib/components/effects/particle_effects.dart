import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';

class FireParticle extends PositionComponent {
  double _lifetime = 0;
  final double maxLifetime;
  final Vector2 velocity;
  final double particleSize;
  final Color color;

  FireParticle({
    required Vector2 position,
    required this.velocity,
    this.maxLifetime = 0.5,
    this.particleSize = 3,
    this.color = const Color(0xFFFF6600),
  }) : super(position: position, anchor: Anchor.center);

  @override
  void update(double dt) {
    super.update(dt);
    _lifetime += dt;
    position += velocity * dt;
    velocity.y -= 20 * dt; // float up
    if (_lifetime >= maxLifetime) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final opacity = (1 - _lifetime / maxLifetime).clamp(0.0, 1.0);
    final size = particleSize * (1 - _lifetime / maxLifetime * 0.5);
    final paint = Paint()
      ..color = color.withOpacity(opacity)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawCircle(Offset.zero, size, paint);
  }
}

class ExplosionEffect extends PositionComponent {
  double _lifetime = 0;
  static const double maxLifetime = 0.4;
  final double radius;
  final Color color;

  ExplosionEffect({
    required Vector2 position,
    this.radius = 20,
    this.color = const Color(0xFFFF6600),
  }) : super(position: position, anchor: Anchor.center);

  @override
  void update(double dt) {
    super.update(dt);
    _lifetime += dt;
    if (_lifetime >= maxLifetime) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final progress = _lifetime / maxLifetime;
    final currentRadius = radius * progress;
    final opacity = (1 - progress).clamp(0.0, 1.0);

    final paint = Paint()
      ..color = color.withOpacity(opacity * 0.6)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawCircle(Offset.zero, currentRadius, paint);

    final innerPaint = Paint()
      ..color = Color(0xFFFFFFCC).withOpacity(opacity * 0.8)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(Offset.zero, currentRadius * 0.5, innerPaint);
  }
}

class DeathEffect extends PositionComponent {
  final List<_DeathParticle> _particles = [];
  double _lifetime = 0;
  static const double maxLifetime = 0.8;
  static final Random _rng = Random();

  DeathEffect({required Vector2 position, Color color = const Color(0xFF553388)})
      : super(position: position, anchor: Anchor.center) {
    for (int i = 0; i < 12; i++) {
      final angle = _rng.nextDouble() * 2 * pi;
      final speed = 30 + _rng.nextDouble() * 60;
      _particles.add(_DeathParticle(
        velocity: Vector2(cos(angle) * speed, sin(angle) * speed),
        color: color,
        size: 2 + _rng.nextDouble() * 3,
      ));
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _lifetime += dt;
    for (final p in _particles) {
      p.position += p.velocity * dt;
      p.velocity *= 0.95;
    }
    if (_lifetime >= maxLifetime) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final opacity = (1 - _lifetime / maxLifetime).clamp(0.0, 1.0);
    for (final p in _particles) {
      final paint = Paint()
        ..color = p.color.withOpacity(opacity)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2);
      canvas.drawCircle(Offset(p.position.x, p.position.y), p.size * opacity, paint);
    }
  }
}

class _DeathParticle {
  Vector2 position = Vector2.zero();
  Vector2 velocity;
  Color color;
  double size;

  _DeathParticle({required this.velocity, required this.color, required this.size});
}

class EnemyProjectile extends PositionComponent {
  final Vector2 velocity;
  final double damage;
  double _lifetime = 0;

  EnemyProjectile({
    required Vector2 position,
    required Vector2 direction,
    required this.damage,
    double speed = 120,
  }) : velocity = direction.normalized() * speed,
       super(position: position, size: Vector2.all(8), anchor: Anchor.center);

  @override
  void update(double dt) {
    super.update(dt);
    _lifetime += dt;
    position += velocity * dt;
    if (_lifetime > 3.0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = Color(0xFF9900CC)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(Offset(size.x / 2, size.y / 2), 4, paint);
    final corePaint = Paint()..color = Color(0xFFCC66FF);
    canvas.drawCircle(Offset(size.x / 2, size.y / 2), 2, corePaint);
  }
}
