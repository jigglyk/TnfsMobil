import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme.dart';

/// 16x16 piksel sprite içindeki tek bir dikdörtgen.
class Px {
  const Px(this.x, this.y, this.w, this.h, this.color, {this.wing = false});
  final double x, y, w, h;
  final Color color;
  final bool wing;
}

const _peach = Color(0xFFFCB08C);
const _dark = Color(0xFF20232A);
const _white = Color(0xFFFFFFFF);
const _ice = Color(0xFFE8EEF7);
const _rose = Color(0xFFD6938A);
const _mauve = Color(0xFFB48D92);
const _coral = Color(0xFFEF9D7F);

class CritterConfig {
  const CritterConfig({
    required this.id,
    required this.name,
    required this.flying,
    required this.y,
    required this.vx,
    required this.vy,
    required this.baseSpeed,
    this.targetId,
    required this.sprite,
  });
  final String id;
  final String name;
  final bool flying;
  final double y;
  final double vx;
  final double vy;
  final double baseSpeed;
  final String? targetId;
  final List<Px> sprite;
}

/// game.js `critterConfigs` (SVG'ler piksel dikdörtgenlerine çevrildi).
const critterConfigs = <CritterConfig>[
  // --- YÜRÜYEN EKİP ---
  CritterConfig(
    id: 'disket',
    name: 'TAPE-BIT',
    flying: false,
    y: 16,
    vx: 2.3,
    vy: 0,
    baseSpeed: 2.3,
    sprite: [
      Px(3, 2, 10, 11, _peach),
      Px(2, 4, 1, 7, _peach),
      Px(13, 4, 1, 7, _peach),
      Px(4, 4, 8, 4, _dark),
      Px(5, 5, 2, 2, _white),
      Px(9, 5, 2, 2, _white),
      Px(4, 13, 2, 3, _dark),
      Px(10, 13, 2, 3, _dark),
    ],
  ),
  CritterConfig(
    id: 'hayalet',
    name: 'SPECTRE',
    flying: false,
    y: 62,
    vx: 2.4,
    vy: 0,
    baseSpeed: 2.4,
    targetId: 'disket',
    sprite: [
      Px(4, 2, 8, 2, _ice),
      Px(3, 4, 10, 9, _ice),
      Px(3, 13, 2, 2, _ice),
      Px(7, 13, 2, 2, _ice),
      Px(11, 13, 2, 2, _ice),
      Px(5, 6, 2, 2, _dark),
      Px(10, 6, 2, 2, _dark),
      Px(7, 9, 3, 2, _rose),
    ],
  ),
  CritterConfig(
    id: 'slime',
    name: 'BUG-SLIME',
    flying: false,
    y: 16,
    vx: 2.3,
    vy: 0,
    baseSpeed: 2.3,
    targetId: 'hayalet',
    sprite: [
      Px(5, 4, 6, 2, _rose),
      Px(3, 6, 10, 4, _rose),
      Px(2, 10, 12, 4, _mauve),
      Px(5, 8, 2, 2, _dark),
      Px(9, 8, 2, 2, _dark),
      Px(7, 11, 2, 1, _dark),
    ],
  ),
  CritterConfig(
    id: 'avci',
    name: 'ZX-BOT',
    flying: false,
    y: 62,
    vx: 2.45,
    vy: 0,
    baseSpeed: 2.45,
    targetId: 'slime',
    sprite: [
      Px(7, 1, 2, 2, _coral),
      Px(3, 3, 10, 9, _dark),
      Px(4, 5, 3, 2, _peach),
      Px(9, 5, 3, 2, _peach),
      Px(5, 9, 6, 2, _coral),
      Px(4, 12, 3, 4, _dark),
      Px(9, 12, 3, 4, _dark),
    ],
  ),
  // --- UÇAN EKİP ---
  CritterConfig(
    id: 'piksel-kus',
    name: 'SKY-CHIP',
    flying: true,
    y: 175,
    vx: -2.5,
    vy: 0.9,
    baseSpeed: 2.5,
    sprite: [
      Px(5, 2, 5, 3, _ice, wing: true),
      Px(3, 5, 9, 6, _peach),
      Px(12, 7, 3, 2, _coral),
      Px(9, 6, 2, 2, _dark),
      Px(1, 6, 2, 4, _rose),
    ],
  ),
  CritterConfig(
    id: 'yarasa',
    name: 'PIXEL-BAT',
    flying: true,
    y: 225,
    vx: -2.6,
    vy: -0.8,
    baseSpeed: 2.6,
    targetId: 'piksel-kus',
    sprite: [
      Px(0, 4, 4, 4, _dark, wing: true),
      Px(1, 8, 2, 2, _dark, wing: true),
      Px(12, 4, 4, 4, _dark, wing: true),
      Px(13, 8, 2, 2, _dark, wing: true),
      Px(5, 3, 2, 2, _dark),
      Px(9, 3, 2, 2, _dark),
      Px(4, 5, 8, 7, _dark),
      Px(5, 7, 2, 2, _peach),
      Px(9, 7, 2, 2, _peach),
      Px(6, 10, 1, 1, _white),
      Px(9, 10, 1, 1, _white),
    ],
  ),
  CritterConfig(
    id: 'ufo',
    name: 'ZX-UFO',
    flying: true,
    y: 250,
    vx: 2.55,
    vy: 0.7,
    baseSpeed: 2.55,
    targetId: 'yarasa',
    sprite: [
      Px(5, 3, 6, 3, _ice),
      Px(7, 4, 2, 2, _dark),
      Px(2, 6, 12, 3, _mauve),
      Px(1, 7, 14, 2, _dark),
      Px(3, 7, 2, 1, _peach),
      Px(7, 7, 2, 1, _peach),
      Px(11, 7, 2, 1, _peach),
      Px(6, 10, 4, 3, Color(0xB3FCB08C)),
    ],
  ),
];

class Critter {
  Critter(this.cfg, double startX)
    : x = startX,
      y = cfg.y,
      vx = cfg.vx,
      vy = cfg.vy,
      phase = Random().nextDouble() * pi * 2;
  final CritterConfig cfg;
  double x, y, vx, vy, phase;
  bool caught = false;
  double hopY = 0;
}

/// Pikselleri keskin çizen sprite ressamı. `flap` kanat çırpma ölçeği.
class SpritePainter extends CustomPainter {
  SpritePainter(this.sprite, this.flap);
  final List<Px> sprite;
  final double flap;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 16;
    final paint = Paint()..isAntiAlias = false;
    final wings = sprite.where((p) => p.wing).toList();
    double cy = 8;
    if (wings.isNotEmpty) {
      final top = wings.map((p) => p.y).reduce(min);
      final bottom = wings.map((p) => p.y + p.h).reduce(max);
      cy = (top + bottom) / 2;
    }
    for (final p in sprite) {
      paint.color = p.color;
      double y = p.y, h = p.h;
      if (p.wing && flap != 1) {
        // transform: scaleY(-0.7) translateY(2px) etrafında merkezden.
        final y1 = cy + (p.y - cy) * flap + 2;
        final y2 = cy + (p.y + p.h - cy) * flap + 2;
        y = min(y1, y2);
        h = (y2 - y1).abs();
      }
      canvas.drawRect(Rect.fromLTWH(p.x * s, y * s, p.w * s, h * s), paint);
    }
  }

  @override
  bool shouldRepaint(SpritePainter old) =>
      old.flap != flap || old.sprite != sprite;
}

/// `#worldCreatures` + `#arenaHud`: oyun alanında koşuşturan, dokunarak
/// yakalanıp sürüklenebilen piksel yaratıklar (game.js).
class CritterWorld extends StatefulWidget {
  const CritterWorld({
    super.key,
    required this.zoneHeight,
    required this.lang,
    required this.translations,
  });

  final double zoneHeight;
  final String lang;
  final Map<String, String> translations;

  @override
  State<CritterWorld> createState() => _CritterWorldState();
}

class _CritterWorldState extends State<CritterWorld>
    with SingleTickerProviderStateMixin {
  static const double size = 34;
  late final Ticker _ticker;
  final _key = GlobalKey();
  List<Critter> _critters = [];
  final Map<String, Critter> _byId = {};
  int _caughtCount = 0;
  Size _world = Size.zero;
  Duration _last = Duration.zero;
  double _acc = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _ensureCritters(Size world) {
    if (_critters.isNotEmpty) return;
    _critters = [
      for (var i = 0; i < critterConfigs.length; i++)
        Critter(critterConfigs[i], (world.width - 50) * (i + 1) / 8),
    ];
    for (final c in _critters) {
      _byId[c.cfg.id] = c;
    }
  }

  // requestAnimationFrame ~60 FPS'e göre ayarlanmış adımlar.
  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (_world == Size.zero || _critters.isEmpty) return;
    _acc += dt.clamp(0, 0.1);
    var steps = 0;
    while (_acc >= 1 / 60 && steps < 4) {
      _acc -= 1 / 60;
      _step();
      steps++;
    }
    if (steps > 0) setState(() {});
  }

  void _step() {
    final now = DateTime.now().millisecondsSinceEpoch.toDouble();
    final maxWidth = _world.width - 44;
    final zoneHeight = widget.zoneHeight;

    for (final c in _critters) {
      if (c.caught) continue;
      c.phase += 0.14;

      if (!c.cfg.flying) {
        final targetId = c.cfg.targetId;
        if (targetId != null) {
          final target = _byId[targetId]!;
          final diff = target.x - c.x;
          if (!target.caught && diff.abs() > 38) {
            final desired = diff > 0 ? 1 : -1;
            c.vx += (desired * c.cfg.baseSpeed - c.vx) * 0.08;
          } else if (target.caught) {
            c.vx += (sin(now / 220) * c.cfg.baseSpeed - c.vx) * 0.1;
          }
        } else {
          final chaser = _byId['hayalet']!;
          if (!chaser.caught && (chaser.x - c.x).abs() < 105) {
            final flee = c.x >= chaser.x ? 1 : -1;
            c.vx = flee * (c.cfg.baseSpeed * 1.15);
          } else {
            final sign = c.vx >= 0 ? 1 : -1;
            c.vx += (sign * c.cfg.baseSpeed - c.vx) * 0.06;
          }
        }
        c.x += c.vx;
        if (c.x <= 6) {
          c.x = 6;
          c.vx = c.vx.abs();
        } else if (c.x >= maxWidth) {
          c.x = maxWidth;
          c.vx = -c.vx.abs();
        }
        c.hopY = c.cfg.y + (sin(c.phase * 1.8)).abs() * 7;
      } else {
        final minAirY = min(110.0, zoneHeight - 64);
        final maxAirY = zoneHeight - 53;
        final targetId = c.cfg.targetId;
        if (targetId != null) {
          final target = _byId[targetId]!;
          final dx = target.x - c.x;
          final dy = target.y - c.y;
          final dist = sqrt(dx * dx + dy * dy);
          if (!target.caught && dist > 44) {
            c.vx += ((dx / dist) * c.cfg.baseSpeed - c.vx) * 0.07;
            c.vy += ((dy / dist) * (c.cfg.baseSpeed * 0.75) - c.vy) * 0.07;
          } else if (target.caught) {
            c.vx += (cos(c.phase * 0.5) * c.cfg.baseSpeed - c.vx) * 0.08;
            c.vy = sin(c.phase) * 1.2;
          }
        } else {
          final chaser = _byId['yarasa']!;
          final dx = c.x - chaser.x;
          final dy = c.y - chaser.y;
          final dist = sqrt(dx * dx + dy * dy);
          if (!chaser.caught && dist < 130 && dist > 1) {
            c.vx += ((dx / dist) * (c.cfg.baseSpeed * 1.15) - c.vx) * 0.08;
            c.vy += ((dy / dist) * 1.5 - c.vy) * 0.08;
          } else {
            final sign = c.vx >= 0 ? 1 : -1;
            c.vx += (sign * c.cfg.baseSpeed - c.vx) * 0.05;
            c.vy = sin(c.phase * 0.7) * 1.2;
          }
        }
        c.x += c.vx;
        c.y += c.vy;
        if (c.x <= 6) {
          c.x = 6;
          c.vx = c.vx.abs();
        } else if (c.x >= maxWidth) {
          c.x = maxWidth;
          c.vx = -c.vx.abs();
        }
        if (c.y <= minAirY) {
          c.y = minAirY;
          c.vy = c.vy.abs();
        } else if (c.y >= maxAirY) {
          c.y = maxAirY;
          c.vy = -c.vy.abs();
        }
      }
    }
  }

  void _grab(Critter c) {
    if (!c.caught) _caughtCount++;
    c.caught = true;
    setState(() {});
  }

  void _move(Critter c, Offset global) {
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final local = box.globalToLocal(global);
    c.x = (local.dx - size / 2).clamp(4, _world.width - size - 4);
    c.y = (_world.height - local.dy - size / 2).clamp(
      6,
      widget.zoneHeight - size - 2,
    );
  }

  void _release(Critter c) {
    if (!c.caught) return;
    c.caught = false;
    c.vx = (Random().nextBool() ? 1 : -1) * (c.cfg.baseSpeed * 1.45);
    if (!c.cfg.flying) {
      c.y = c.cfg.y;
    } else {
      c.y = c.y.clamp(125, max(125, widget.zoneHeight - 46));
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.translations;
    final now = DateTime.now().millisecondsSinceEpoch;
    // .wing-anim: 0.24s steps(2) → 120ms'de bir kanat konumu değişir.
    final flap = (now ~/ 120).isEven ? 1.0 : -0.7;

    return LayoutBuilder(
      builder: (context, constraints) {
        _world = constraints.biggest;
        _ensureCritters(_world);
        return Stack(
          key: _key,
          clipBehavior: Clip.hardEdge,
          children: [
            // Yakalama sayacı (arena-hud)
            Positioned(
              right: 10,
              bottom: widget.zoneHeight - 14,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 4,
                  ),
                  decoration: const BoxDecoration(
                    color: ZxColors.panelBg,
                    border: Border.fromBorderSide(
                      BorderSide(color: ZxColors.textDark, width: 2),
                    ),
                    boxShadow: [
                      BoxShadow(color: ZxColors.textDark, offset: Offset(2, 2)),
                    ],
                  ),
                  child: Text(
                    '${t['hudCaughtPrefix']} $_caughtCount',
                    style: zx(13),
                  ),
                ),
              ),
            ),
            for (final c in _critters) _buildCritter(c, t, now, flap),
          ],
        );
      },
    );
  }

  Widget _buildCritter(Critter c, Map<String, String> t, int now, double flap) {
    final dir = c.vx >= 0 ? 1.0 : -1.0;
    Matrix4 transform;
    if (c.caught) {
      transform = Matrix4.identity()
        ..scaleByDouble(1.22, 1.22, 1, 1)
        ..rotateZ(sin(now / 55) * 12 * pi / 180);
    } else if (c.cfg.flying) {
      final tilt = (c.vy * 4).clamp(-18, 18) * pi / 180;
      transform = Matrix4.identity()
        ..scaleByDouble(dir, 1, 1, 1)
        ..rotateZ(tilt);
    } else {
      transform = Matrix4.identity()..scaleByDouble(dir, 1, 1, 1);
    }

    final bottom = c.caught || c.cfg.flying ? c.y : c.hopY;
    return Positioned(
      left: c.x,
      bottom: bottom,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanDown: (_) => _grab(c),
        onPanUpdate: (d) => _move(c, d.globalPosition),
        onPanEnd: (_) => _release(c),
        onPanCancel: () => _release(c),
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // Dokunma alanını biraz büyüt (.critter::before inset -5px)
              const Positioned(
                left: -5,
                right: -5,
                top: -5,
                bottom: -5,
                child: SizedBox.expand(),
              ),
              Transform(
                alignment: Alignment.center,
                transform: transform,
                child: CustomPaint(
                  size: const Size(size, size),
                  painter: SpritePainter(c.cfg.sprite, flap),
                ),
              ),
              if (c.caught)
                Positioned(
                  top: -19,
                  child: Container(
                    color: ZxColors.textDark,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    child: Text(
                      t['caughtTag']!,
                      style: zx(10, color: ZxColors.btnPrimary),
                      softWrap: false,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
