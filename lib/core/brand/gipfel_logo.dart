import 'package:flutter/material.dart';

import 'logo_palette.dart';

/// "Kreis mit Bergen" logo. Geometry is defined on a 100x100 viewBox.
class GipfelLogo extends StatelessWidget {
  const GipfelLogo({
    this.size = 48,
    this.palette = LogoPalette.wald,
    this.withBackground = false,
    this.brightness,
    super.key,
  });

  final double size;
  final LogoPalette palette;

  /// Full square behind the disc (app icons); off for in-app use.
  final bool withBackground;

  /// Overrides the theme brightness when set.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final dark =
        (brightness ?? Theme.of(context).brightness) == Brightness.dark;
    return Semantics(
      image: true,
      label: 'Sandsteinbuch',
      child: CustomPaint(
        size: Size.square(size),
        painter: GipfelLogoPainter(
          palette: palette,
          dark: dark,
          withBackground: withBackground,
        ),
      ),
    );
  }
}

/// Shared by the widget and the icon generator (test/tool).
class GipfelLogoPainter extends CustomPainter {
  const GipfelLogoPainter({
    required this.palette,
    required this.dark,
    this.withBackground = false,
    this.zoom = 1,
  });

  final LogoPalette palette;
  final bool dark;
  final bool withBackground;

  /// Scales the logo around the canvas centre; `0.61 / 0.72` makes the disc
  /// 61% of the width (adaptive-icon safe zone).
  final double zoom;

  @override
  void paint(Canvas canvas, Size size) {
    final p = palette;
    final bg = dark ? p.night : p.paper;
    final disc = dark ? p.main : p.soft;
    final mtn = dark ? p.night : p.main;
    final cap = dark ? p.glow : p.paper;

    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width / 100 * zoom);
    canvas.translate(-50, -50);

    if (withBackground) {
      canvas.drawRect(const Rect.fromLTWH(0, 0, 100, 100), Paint()..color = bg);
    }
    const center = Offset(50, 50);
    canvas.drawCircle(center, 36, Paint()..color = disc);

    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: 36)),
    );
    canvas.drawCircle(const Offset(30, 34), 5, Paint()..color = p.acc);
    canvas.drawPath(
      Path()
        ..moveTo(28, 88)
        ..lineTo(62, 26)
        ..lineTo(96, 88)
        ..close(),
      Paint()..color = mtn.withValues(alpha: 0.6),
    );
    canvas.drawPath(
      Path()
        ..moveTo(62, 26)
        ..lineTo(67.48, 36)
        ..lineTo(64, 34)
        ..lineTo(61, 37)
        ..lineTo(58.5, 34.5)
        ..lineTo(56.52, 36)
        ..close(),
      Paint()..color = cap.withValues(alpha: 0.85),
    );
    canvas.drawPath(
      Path()
        ..moveTo(8, 88)
        ..lineTo(42, 36)
        ..lineTo(56, 56)
        ..lineTo(64, 46)
        ..lineTo(92, 88)
        ..close(),
      Paint()..color = mtn,
    );
    canvas.drawPath(
      Path()
        ..moveTo(42, 36)
        ..lineTo(49, 46)
        ..lineTo(45.5, 44)
        ..lineTo(42, 47.5)
        ..lineTo(39, 44)
        ..lineTo(35.5, 46)
        ..close(),
      Paint()..color = cap,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(GipfelLogoPainter old) =>
      old.palette != palette ||
      old.dark != dark ||
      old.withBackground != withBackground ||
      old.zoom != zoom;
}
