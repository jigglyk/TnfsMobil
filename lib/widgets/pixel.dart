import 'package:flutter/material.dart';

import '../theme.dart';

/// `.pixel-box`: 3px koyu çerçeve, piksel gölge ve iç kabartma.
class PixelBox extends StatelessWidget {
  const PixelBox({
    super.key,
    required this.child,
    this.color = ZxColors.panelBg,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    this.outline,
  });

  final Widget child;
  final Color color;
  final EdgeInsets padding;
  final Color? outline;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: ZxColors.textDark, width: 3),
        boxShadow: const [
          BoxShadow(color: ZxColors.textDark, offset: Offset(3, 3)),
        ],
      ),
      foregroundDecoration: outline == null
          ? null
          : BoxDecoration(border: Border.all(color: outline!, width: 3)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Colors.white.withValues(alpha: 0.25),
              width: 3,
            ),
            left: BorderSide(
              color: Colors.white.withValues(alpha: 0.25),
              width: 3,
            ),
            bottom: BorderSide(
              color: ZxColors.textDark.withValues(alpha: 0.14),
              width: 3,
            ),
            right: BorderSide(
              color: ZxColors.textDark.withValues(alpha: 0.14),
              width: 3,
            ),
          ),
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// `.pixel-btn`: basıldığında 2px kayan, gölgesi kaybolan piksel buton.
class PixelButton extends StatefulWidget {
  const PixelButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.primary = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    this.shadow = 2,
    this.minHeight = 42,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final bool primary;
  final EdgeInsets padding;
  final double shadow;
  final double minHeight;

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final base = widget.primary ? ZxColors.btnPrimary : ZxColors.panelBg;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onPressed,
        child: Transform.translate(
          offset: _down ? Offset(widget.shadow, widget.shadow) : Offset.zero,
          child: Container(
            constraints: BoxConstraints(minHeight: widget.minHeight),
            decoration: BoxDecoration(
              color: _down ? ZxColors.btnHover : base,
              border: Border.all(color: ZxColors.textDark, width: 3),
              boxShadow: _down
                  ? null
                  : [
                      BoxShadow(
                        color: ZxColors.textDark,
                        offset: Offset(widget.shadow, widget.shadow),
                      ),
                    ],
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withValues(alpha: 0.35),
                    width: 2,
                  ),
                  left: BorderSide(
                    color: Colors.white.withValues(alpha: 0.35),
                    width: 2,
                  ),
                  bottom: BorderSide(
                    color: ZxColors.textDark.withValues(alpha: 0.2),
                    width: 2,
                  ),
                  right: BorderSide(
                    color: ZxColors.textDark.withValues(alpha: 0.2),
                    width: 2,
                  ),
                ),
              ),
              child: Padding(
                padding: widget.padding,
                child: DefaultTextStyle.merge(
                  style: zx(14),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `.card-title`
class CardTitle extends StatelessWidget {
  const CardTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: zx(16)),
  );
}

/// Satır altı çizgisi (`border-bottom: 2px solid var(--row-line)`).
const rowLine = Border(bottom: BorderSide(color: ZxColors.rowLine, width: 2));
