import 'package:flutter/services.dart';

import 'logo_palette.dart';

const _channel = MethodChannel('de.sandsteinbuch.app/app_icon');

/// Switches the home-screen icon. No native handler exists on macOS or in tests,
/// so a missing handler is a no-op.
Future<void> setAppIcon(LogoPalette palette) async {
  try {
    await _channel.invokeMethod<void>('setIcon', palette.name);
  } on MissingPluginException {
    // No native handler on this platform.
  } on PlatformException {
    // Icon change refused by the OS; the saved palette still applies in-app.
  }
}
