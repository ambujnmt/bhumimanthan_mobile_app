import 'package:flutter/services.dart';

class OrientationHelper {
  OrientationHelper._();

  /// Sirf portrait (seedha). App startup pe aur video screen band hone pe.
  static Future<void> lockPortrait() {
    return SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
  }

  /// Sab orientation allow (video screen pe).
  static Future<void> unlockRotation() {
    return SystemChrome.setPreferredOrientations(DeviceOrientation.values);
  }

  /// Sirf landscape chahiye ho to (optional).
  static Future<void> lockLandscape() {
    return SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  /// Landscape/fullscreen me status bar aur nav bar chhupao
  static Future<void> hideStatusBar() {
    return SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  /// Normal state wapas
  static Future<void> showStatusBar() {
    return SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }
}
