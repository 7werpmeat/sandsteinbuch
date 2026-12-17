import 'dart:ui' show Color;

/// Logo colour schemes; names are stored in settings and passed to the native icon switch.
enum LogoPalette {
  wald(
    main: Color(0xFF1E5631),
    acc: Color(0xFFC9773F),
    paper: Color(0xFFF3EFE8),
    night: Color(0xFF0B0F0C),
    soft: Color(0xFFB9D6C1),
    glow: Color(0xFF7FD49A),
  ),
  elbe(
    main: Color(0xFF2F4A55),
    acc: Color(0xFFD9A066),
    paper: Color(0xFFECE7DC),
    night: Color(0xFF0E171B),
    soft: Color(0xFFB4C7CD),
    glow: Color(0xFF8FB8C6),
  ),
  sand(
    main: Color(0xFF8A5A3B),
    acc: Color(0xFF3F6B4A),
    paper: Color(0xFFF5EEE4),
    night: Color(0xFF120D09),
    soft: Color(0xFFE0CBB6),
    glow: Color(0xFFE0B48F),
  ),
  abend(
    main: Color(0xFFB4532A),
    acc: Color(0xFFE9B44C),
    paper: Color(0xFFFBEEDF),
    night: Color(0xFF170C07),
    soft: Color(0xFFF0C3A6),
    glow: Color(0xFFF0A27A),
  ),
  moos(
    main: Color(0xFF2D6A4F),
    acc: Color(0xFFF4A259),
    paper: Color(0xFFF1F5F2),
    night: Color(0xFF0A120E),
    soft: Color(0xFFBFDDCD),
    glow: Color(0xFF74C69D),
  ),
  nacht(
    main: Color(0xFF24346B),
    acc: Color(0xFFF2A541),
    paper: Color(0xFFEEF0F6),
    night: Color(0xFF0A0E1C),
    soft: Color(0xFFBCC4E2),
    glow: Color(0xFF9DB0F0),
  ),
  beere(
    main: Color(0xFF4B3B6E),
    acc: Color(0xFFE9A23B),
    paper: Color(0xFFF3F0F7),
    night: Color(0xFF100C18),
    soft: Color(0xFFD2C8E4),
    glow: Color(0xFFB9A6EA),
  ),
  granit(
    main: Color(0xFF2B2F33),
    acc: Color(0xFFE4572E),
    paper: Color(0xFFF2F2F0),
    night: Color(0xFF0E0F10),
    soft: Color(0xFFC9CCCF),
    glow: Color(0xFFDADDE0),
  );

  const LogoPalette({
    required this.main,
    required this.acc,
    required this.paper,
    required this.night,
    required this.soft,
    required this.glow,
  });

  final Color main;
  final Color acc;
  final Color paper;
  final Color night;
  final Color soft;
  final Color glow;
}
