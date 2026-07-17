/// Route names used to identify which screen is on top of the navigator
/// stack, so shared behavior (like the inactivity auto-return) can tell
/// guest-flow screens apart from owner-only screens.
class GuestRoutes {
  GuestRoutes._();

  /// Matches [Navigator.defaultRouteName], which is what `MaterialApp.home`
  /// is pushed with.
  static const landing = '/';
  static const cameraCapture = 'cameraCapture';
  static const chooseLayout = 'chooseLayout';
  static const themeEffects = 'themeEffects';
  static const qrDownload = 'qrDownload';
  static const pinGate = 'pinGate';
  static const settings = 'settings';

  static const _ownerRoutes = {pinGate, settings};

  static bool isOwnerRoute(String? name) => _ownerRoutes.contains(name);
}
