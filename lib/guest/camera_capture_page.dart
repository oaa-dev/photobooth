import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../settings/settings_controller.dart';
import 'image_selection_page.dart';

class CameraCapturePage extends StatefulWidget {
  const CameraCapturePage({required this.settings, super.key});

  final SettingsController settings;

  @override
  State<CameraCapturePage> createState() => _CameraCapturePageState();
}

class _CameraCapturePageState extends State<CameraCapturePage> {
  CameraController? _controller;
  Object? _cameraError;
  bool _capturing = false;
  final List<XFile> _captures = [];

  int get _requiredCount => widget.settings.value.captureCount;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw StateError('No camera was found on this device.');
      }
      final frontCameras = cameras.where(
        (item) => item.lensDirection == CameraLensDirection.front,
      );
      final camera = frontCameras.isEmpty ? cameras.first : frontCameras.first;
      final controller =
          CameraController(camera, ResolutionPreset.high, enableAudio: false);
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
    } catch (error) {
      if (mounted) {
        setState(() => _cameraError = error);
      }
    }
  }

  Future<void> _takePhoto() async {
    final controller = _controller;
    if (controller == null ||
        _capturing ||
        _captures.length >= _requiredCount) {
      return;
    }

    setState(() => _capturing = true);
    try {
      final photo = await controller.takePicture();
      if (!mounted) {
        return;
      }
      setState(() => _captures.add(photo));
      if (_captures.length == _requiredCount) {
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => ImageSelectionPage(
              settings: widget.settings,
              captures: _captures,
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not take the photo: $error')),
        );
      }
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
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('Photo ${_captures.length + 1} of $_requiredCount'),
      ),
      body: _cameraError != null
          ? _CameraFailure(error: _cameraError!, onRetry: _initializeCamera)
          : controller == null || !controller.value.isInitialized
              ? const Center(child: CircularProgressIndicator())
              : SafeArea(
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: AspectRatio(
                            aspectRatio: controller.value.aspectRatio,
                            child: CameraPreview(controller),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_captures.length} / $_requiredCount',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 20),
                            ),
                            Semantics(
                              label: 'Take photo ${_captures.length + 1}',
                              button: true,
                              child: InkWell(
                                onTap: _capturing ? null : _takePhoto,
                                borderRadius: BorderRadius.circular(44),
                                child: Ink(
                                  width: 88,
                                  height: 88,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.white, width: 5),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(7),
                                    child: DecoratedBox(
                                      decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle),
                                      child: _capturing
                                          ? const Padding(
                                              padding: EdgeInsets.all(22),
                                              child:
                                                  CircularProgressIndicator(),
                                            )
                                          : const SizedBox(),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 50),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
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
                  color: Colors.white, size: 64),
              const SizedBox(height: 16),
              const Text('Camera unavailable',
                  style: TextStyle(color: Colors.white, fontSize: 24)),
              const SizedBox(height: 8),
              Text('$error',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 20),
              FilledButton(onPressed: onRetry, child: const Text('TRY AGAIN')),
            ],
          ),
        ),
      );
}
