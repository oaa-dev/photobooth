import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../printing/bluetooth_printer_controller.dart';
import '../settings/settings_controller.dart';
import '../shared/app_theme.dart';
import '../shared/route_names.dart';
import 'theme_effects_page.dart';

class CameraCapturePage extends StatefulWidget {
  const CameraCapturePage({
    required this.settings,
    required this.printer,
    required this.layoutShots,
    super.key,
  });

  final SettingsController settings;
  final BluetoothPrinterController printer;
  final int layoutShots;

  @override
  State<CameraCapturePage> createState() => _CameraCapturePageState();
}

class _CameraCapturePageState extends State<CameraCapturePage> {
  static const _countdownSeconds = 3;
  static const _betweenShotsDelay = Duration(milliseconds: 600);

  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  int _cameraIndex = 0;
  Object? _cameraError;
  bool _sessionActive = false;
  bool _capturing = false;
  bool _counting = false;
  int _countdownValue = 0;
  bool _flash = false;
  late final bool _effectsEnabled;
  Object? _captureError;
  final List<XFile> _captures = [];

  int get _requiredCount => widget.layoutShots;

  @override
  void initState() {
    super.initState();
    _effectsEnabled = widget.settings.value.cameraEffectsEnabled;
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      if (_cameras.isEmpty) {
        _cameras = await availableCameras();
      }
      if (_cameras.isEmpty) {
        throw StateError('No camera was found on this device.');
      }
      final frontCameras = _cameras.indexWhere(
        (item) => item.lensDirection == CameraLensDirection.front,
      );
      _cameraIndex = frontCameras == -1 ? 0 : frontCameras;
      await _openCamera(_cameraIndex);
    } catch (error) {
      if (mounted) {
        setState(() => _cameraError = error);
      }
    }
  }

  Future<void> _openCamera(int index) async {
    final controller = CameraController(
      _cameras[index],
      ResolutionPreset.high,
      enableAudio: false,
    );
    await controller.initialize();
    if (!mounted) {
      await controller.dispose();
      return;
    }
    setState(() {
      _controller = controller;
      _cameraError = null;
    });
  }

  Future<void> _startSession() async {
    if (_sessionActive || _controller == null) {
      return;
    }
    setState(() {
      _sessionActive = true;
      _captureError = null;
    });

    while (_captures.length < _requiredCount) {
      if (_effectsEnabled) {
        await _runCountdown();
        if (!mounted) {
          return;
        }
      }

      final captured = await _captureOne();
      if (!mounted) {
        return;
      }
      if (!captured) {
        setState(() => _sessionActive = false);
        return;
      }
      if (_captures.length >= _requiredCount) {
        break;
      }
      await Future<void>.delayed(_betweenShotsDelay);
      if (!mounted) {
        return;
      }
    }

    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        settings: const RouteSettings(name: GuestRoutes.themeEffects),
        builder: (_) => ThemeEffectsPage(
          settings: widget.settings,
          printer: widget.printer,
          photos: _captures,
        ),
      ),
    );
  }

  Future<void> _runCountdown() async {
    setState(() => _counting = true);
    for (var value = _countdownSeconds; value >= 1; value--) {
      setState(() => _countdownValue = value);
      SystemSound.play(SystemSoundType.click);
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!mounted) {
        return;
      }
    }
    setState(() {
      _counting = false;
      _countdownValue = 0;
    });
  }

  void _triggerFlash() {
    setState(() => _flash = true);
    Future<void>.delayed(const Duration(milliseconds: 150), () {
      if (mounted) {
        setState(() => _flash = false);
      }
    });
  }

  Future<bool> _captureOne() async {
    final controller = _controller;
    if (controller == null) {
      return false;
    }

    setState(() => _capturing = true);
    if (_effectsEnabled) {
      _triggerFlash();
      SystemSound.play(SystemSoundType.click);
    }
    try {
      final photo = await controller.takePicture();
      if (!mounted) {
        return false;
      }
      setState(() => _captures.add(photo));
      return true;
    } catch (error) {
      if (mounted) {
        setState(() => _captureError = error);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not take the photo: $error')),
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final canTap = !_sessionActive || _captureError != null;
    return Scaffold(
      backgroundColor: Colors.white,
      body: _cameraError != null
          ? _CameraFailure(error: _cameraError!, onRetry: _initializeCamera)
          : controller == null || !controller.value.isInitialized
              ? const Center(child: CircularProgressIndicator())
              : SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        child: SizedBox(
                          height: 44,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: _CapturePill(
                                  icon: Icons.close_rounded,
                                  onTap: Navigator.of(context).pop,
                                ),
                              ),
                              _CounterChip(
                                current: _captures.length,
                                total: _requiredCount,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: AspectRatio(
                              aspectRatio: 2 / 3,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.black12),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      _CoverCameraPreview(
                                          controller: controller),
                                      if (_counting)
                                        Container(
                                          color: Colors.black45,
                                          alignment: Alignment.center,
                                          child: Text(
                                            '$_countdownValue',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 88,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      IgnorePointer(
                                        child: AnimatedOpacity(
                                          opacity: _flash ? 1 : 0,
                                          duration:
                                              const Duration(milliseconds: 100),
                                          child: Container(color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                        child: Center(
                          child: Semantics(
                            label: _captureError != null
                                ? 'Resume photo session'
                                : _sessionActive
                                    ? 'Capturing photos'
                                    : 'Start photo session',
                            button: true,
                            child: InkWell(
                              onTap: canTap ? _startSession : null,
                              borderRadius: BorderRadius.circular(44),
                              child: Container(
                                width: 80,
                                height: 80,
                                decoration: const BoxDecoration(
                                  gradient: AppColors.heroGradient,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: _capturing
                                      ? const SizedBox(
                                          width: 28,
                                          height: 28,
                                          child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 3),
                                        )
                                      : Icon(
                                          _captureError != null
                                              ? Icons.refresh_rounded
                                              : Icons.circle,
                                          color: Colors.white,
                                          size: _captureError != null ? 30 : 24,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

/// Center-crops the live camera feed into the target box without distorting
/// it. `CameraPreview` stretches to fill whatever box it's given, so the feed
/// is first sized at its true (non-distorted) portrait aspect ratio — the
/// camera plugin's `aspectRatio` is width/height in the sensor's native
/// landscape orientation, so it must be inverted here since this booth is
/// used in portrait — and then `FittedBox.cover` crops that
/// correctly-proportioned box down to fill the target box.
class _CoverCameraPreview extends StatelessWidget {
  const _CoverCameraPreview({required this.controller});

  final CameraController controller;

  @override
  Widget build(BuildContext context) {
    final portraitAspectRatio = 1 / controller.value.aspectRatio;
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: 1000,
        height: 1000 / portraitAspectRatio,
        child: CameraPreview(controller),
      ),
    );
  }
}

class _CounterChip extends StatelessWidget {
  const _CounterChip({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: .06),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          '${current + (current < total ? 1 : 0)} / $total',
          style: const TextStyle(
              color: AppColors.secondaryDark, fontWeight: FontWeight.w600),
        ),
      );
}

class _CapturePill extends StatelessWidget {
  const _CapturePill({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.black.withValues(alpha: .06),
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(icon,
                size: 18,
                color: onTap == null
                    ? AppColors.secondaryGray
                    : AppColors.secondaryDark),
          ),
        ),
      );
}

class _CameraFailure extends StatelessWidget {
  const _CameraFailure({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.no_photography_rounded,
                  color: AppColors.secondaryDark, size: 64),
              const SizedBox(height: 16),
              const Text('Camera unavailable',
                  style:
                      TextStyle(color: AppColors.secondaryDark, fontSize: 24)),
              const SizedBox(height: 8),
              Text('$error',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.secondaryGray)),
              const SizedBox(height: 20),
              FilledButton(onPressed: onRetry, child: const Text('TRY AGAIN')),
            ],
          ),
        ),
      );
}
