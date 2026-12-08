import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

/// Camera preview lang muna ito.
///
/// Wala pang face detection / YOLO / hand tracking. Naka-setup lang ang
/// camera permission at preview para may simula ka.
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  bool _starting = false;
  String? _error;

  Future<void> _start() async {
    setState(() {
      _starting = true;
      _error = null;
    });

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw Exception('Walang camera na nakita sa device.');
      }

      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _starting = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _starting = false;
      });
    }
  }

  Future<void> _stop() async {
    final controller = _controller;
    setState(() {
      _controller = null;
    });
    await controller?.dispose();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    if (controller != null && controller.value.isInitialized) {
      return Column(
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
            padding: const EdgeInsets.all(12),
            child: TextButton.icon(
              onPressed: _stop,
              icon: const Icon(Icons.stop_circle_outlined),
              label: const Text('Stop camera'),
            ),
          ),
        ],
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_starting)
              const CircularProgressIndicator()
            else
              FilledButton.icon(
                onPressed: _start,
                icon: const Icon(Icons.videocam),
                label: const Text('Start Camera'),
              ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(
                'Camera error: $_error',
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            const Text(
              'Camera preview muna ito.\nWala pang face / YOLO / hand tracking.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
