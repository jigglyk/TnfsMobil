import 'dart:math';

import 'package:flutter/material.dart';

import '../theme.dart';

/// `.monster-box`: sprites.png içindeki 16x16 yüzlerden birini gösteren,
/// dokununca dosya seçtiren canavar kutusu. `chomp` animasyonu dahil.
class MonsterBox extends StatefulWidget {
  const MonsterBox({
    super.key,
    required this.hungry,
    required this.chompTrigger,
    required this.onTap,
    required this.label,
  });

  final bool hungry;

  /// Değeri her değiştiğinde ısırma animasyonu oynar.
  final int chompTrigger;
  final VoidCallback onTap;
  final String label;

  @override
  State<MonsterBox> createState() => _MonsterBoxState();
}

class _MonsterBoxState extends State<MonsterBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _chomp = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  @override
  void didUpdateWidget(MonsterBox old) {
    super.didUpdateWidget(old);
    if (old.chompTrigger != widget.chompTrigger) _chomp.forward(from: 0);
  }

  @override
  void dispose() {
    _chomp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _chomp,
          builder: (context, _) {
            final showHungry = widget.hungry || _chomp.isAnimating;
            // @keyframes chomp, steps(3)
            final v = _chomp.value;
            double scale = 1, rot = 0;
            if (_chomp.isAnimating) {
              final step = min(2, (v * 3).floor());
              const scales = [1.0, 1.16, 0.92];
              const rots = [0.0, -4.0, 4.0];
              scale = scales[step];
              rot = rots[step];
            }
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..scaleByDouble(scale, scale, 1, 1)
                ..rotateZ(rot * pi / 180),
              child: _face(showHungry),
            );
          },
        ),
      ),
    );
  }

  Widget _face(bool showHungry) => Container(
    width: 64,
    height: 64,
    decoration: BoxDecoration(
      color: ZxColors.bgSky,
      border: Border.all(color: ZxColors.textDark, width: 3),
    ),
    alignment: Alignment.center,
    child: SizedBox(
      width: 54,
      height: 54,
      child: ClipRect(
        child: OverflowBox(
          maxWidth: 162,
          maxHeight: 162,
          alignment: showHungry ? const Alignment(0, -1) : Alignment.topLeft,
          child: Image.asset(
            'assets/images/sprites.png',
            width: 162,
            height: 162,
            filterQuality: FilterQuality.none,
            fit: BoxFit.fill,
          ),
        ),
      ),
    ),
  );
}
