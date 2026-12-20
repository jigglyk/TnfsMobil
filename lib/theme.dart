import 'package:flutter/material.dart';

/// CL8UDS renk paleti (site.css :root değişkenleri).
class ZxColors {
  static const bgSky = Color(0xFFA5B7D4);
  static const panelBg = Color(0xFF9AABC9);
  static const topbarBg = Color(0xFF8FA0BF);
  static const rowLine = Color(0xFFA597A1);
  static const btnPrimary = Color(0xFFFCB08C);
  static const btnHover = Color(0xFFEF9D7F);
  static const focusEdge = Color(0xFFD6938A);
  static const menuLine = Color(0xFFB48D92);
  static const textDark = Color(0xFF20232A);
  static const bubble = Color(0xFFE8EEF7);
}

const zxFont = 'ZXKare';

TextStyle zx(
  double size, {
  FontWeight? weight,
  Color color = ZxColors.textDark,
}) => TextStyle(
  fontFamily: zxFont,
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: 1.25,
);
