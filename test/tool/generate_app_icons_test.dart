// Renders the app icons from GipfelLogoPainter. Skipped unless run with
// `flutter test test/tool/generate_app_icons_test.dart --dart-define=GENERATE_ICONS=true`.
// Covers iOS, Android, macOS, Windows and Linux.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/core/brand/gipfel_logo.dart';
import 'package:gipfelbuch/core/brand/logo_palette.dart';

const _generate = bool.fromEnvironment('GENERATE_ICONS');

void main() {
  testWidgets('generate app icon PNGs', (tester) async {
    await tester.runAsync(() async {
      final root = Directory.current.path;
      void write(String relative, Uint8List bytes) {
        final file = File('$root/$relative')..createSync(recursive: true);
        file.writeAsBytesSync(bytes);
      }

      for (final palette in LogoPalette.values) {
        final id = palette.name;
        final iosLight = await _render(
          palette,
          dark: false,
          px: 1024,
          bg: true,
          alpha: false,
        );
        final iosDark = await _render(
          palette,
          dark: true,
          px: 1024,
          bg: true,
          alpha: false,
        );
        final set = 'ios/Runner/Assets.xcassets/AppIcon-$id.appiconset';
        write('$set/icon-light.png', iosLight);
        write('$set/icon-dark.png', iosDark);
        if (palette == LogoPalette.wald) {
          const def = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
          write('$def/icon-light.png', iosLight);
          write('$def/icon-dark.png', iosDark);
        }

        // Adaptive-icon safe zone: disc diameter 61% of the width (disc is 72 of 100 units).
        write(
          'android/app/src/main/res/drawable-nodpi/ic_launcher_${id}_foreground.png',
          await _render(
            palette,
            dark: false,
            px: 432,
            bg: false,
            zoom: 0.61 / 0.72,
          ),
        );
        write(
          'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_$id.png',
          await _render(palette, dark: false, px: 192, bg: true),
        );
      }

      // Desktop icons: default palette (wald), light roles, rounded square.
      const wald = LogoPalette.wald;
      const macSet = 'macos/Runner/Assets.xcassets/AppIcon.appiconset';
      final macContents = jsonDecode(
        File('$root/$macSet/Contents.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final macPixels = <String, int>{};
      for (final entry in macContents['images'] as List<dynamic>) {
        final image = entry as Map<String, dynamic>;
        final points = int.parse((image['size'] as String).split('x').first);
        final scale = int.parse((image['scale'] as String).replaceAll('x', ''));
        macPixels[image['filename'] as String] = points * scale;
      }
      for (final mac in macPixels.entries) {
        write('$macSet/${mac.key}', await _renderDesktop(wald, mac.value));
      }

      const icoSizes = [16, 24, 32, 48, 64, 128, 256];
      final icoPngs = [
        for (final px in icoSizes) await _renderDesktop(wald, px),
      ];
      write('windows/runner/resources/app_icon.ico', _ico(icoSizes, icoPngs));

      write(
        'linux/runner/resources/app_icon.png',
        await _renderDesktop(wald, 256),
      );
    });
  }, skip: !_generate);
}

Future<Uint8List> _render(
  LogoPalette palette, {
  required bool dark,
  required int px,
  required bool bg,
  double zoom = 1,
  bool alpha = true,
}) async {
  final recorder = ui.PictureRecorder();
  final painter = GipfelLogoPainter(
    palette: palette,
    dark: dark,
    withBackground: bg,
    zoom: zoom,
  );
  painter.paint(Canvas(recorder), Size.square(px.toDouble()));
  final image = await recorder.endRecording().toImage(px, px);
  final data = await image.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  );
  return _png(data!.buffer.asUint8List(), px, px, alpha: alpha);
}

/// Light rounded square (radius 22.5% of the 82% inner size) on a transparent
/// canvas with a 9% margin per side, logo inside.
Future<Uint8List> _renderDesktop(LogoPalette palette, int px) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final inner = px * 0.82;
  final margin = (px - inner) / 2;
  canvas.drawRRect(
    ui.RRect.fromRectAndRadius(
      ui.Rect.fromLTWH(margin, margin, inner, inner),
      ui.Radius.circular(inner * 0.225),
    ),
    Paint()..color = palette.paper,
  );
  canvas.translate(margin, margin);
  GipfelLogoPainter(
    palette: palette,
    dark: false,
  ).paint(canvas, Size.square(inner));
  final image = await recorder.endRecording().toImage(px, px);
  final data = await image.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  );
  return _png(data!.buffer.asUint8List(), px, px, alpha: true);
}

/// Minimal PNG encoder: Flutter always writes RGBA, while iOS icons need RGB.
Uint8List _png(Uint8List rgba, int width, int height, {required bool alpha}) {
  final channels = alpha ? 4 : 3;
  final raw = BytesBuilder();
  for (var y = 0; y < height; y++) {
    raw.addByte(0); // filter type: none
    for (var x = 0; x < width; x++) {
      final i = (y * width + x) * 4;
      raw.add(rgba.sublist(i, i + channels));
    }
  }
  final header = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, height)
    ..setUint8(8, 8) // bit depth
    ..setUint8(9, alpha ? 6 : 2); // colour type: RGBA or RGB
  final out = BytesBuilder()
    ..add(const [137, 80, 78, 71, 13, 10, 26, 10])
    ..add(_chunk('IHDR', header.buffer.asUint8List()))
    ..add(_chunk('IDAT', ZLibEncoder().convert(raw.toBytes())))
    ..add(_chunk('IEND', const []));
  return out.toBytes();
}

/// ICO with PNG-encoded entries (Windows Vista+). Width/height byte 0 means 256.
Uint8List _ico(List<int> sizes, List<Uint8List> pngs) {
  final header = ByteData(6)
    ..setUint16(2, 1, Endian.little) // type: icon
    ..setUint16(4, sizes.length, Endian.little);
  final entries = ByteData(16 * sizes.length);
  var offset = 6 + 16 * sizes.length;
  for (var i = 0; i < sizes.length; i++) {
    final side = sizes[i] >= 256 ? 0 : sizes[i];
    entries
      ..setUint8(i * 16, side)
      ..setUint8(i * 16 + 1, side)
      ..setUint16(i * 16 + 4, 1, Endian.little) // colour planes
      ..setUint16(i * 16 + 6, 32, Endian.little) // bits per pixel
      ..setUint32(i * 16 + 8, pngs[i].length, Endian.little)
      ..setUint32(i * 16 + 12, offset, Endian.little);
    offset += pngs[i].length;
  }
  return Uint8List.fromList([
    ...header.buffer.asUint8List(),
    ...entries.buffer.asUint8List(),
    for (final png in pngs) ...png,
  ]);
}

Uint8List _chunk(String type, List<int> data) {
  final body = [...type.codeUnits, ...data];
  final length = ByteData(4)..setUint32(0, data.length);
  final crc = ByteData(4)..setUint32(0, _crc32(body));
  return Uint8List.fromList([
    ...length.buffer.asUint8List(),
    ...body,
    ...crc.buffer.asUint8List(),
  ]);
}

int _crc32(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final byte in bytes) {
    crc ^= byte;
    for (var bit = 0; bit < 8; bit++) {
      crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}
