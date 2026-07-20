import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/material.dart';

/// Full-screen crop step shown after picking an image for the landing
/// background or hero block, so an arbitrarily-sized upload always ends up
/// at the fixed [aspectRatio] the landing page expects instead of being
/// stretched or letterboxed. Pops with the cropped PNG bytes, or `null` if
/// the owner backs out.
class CropImagePage extends StatefulWidget {
  const CropImagePage({
    required this.imageBytes,
    required this.aspectRatio,
    required this.title,
    super.key,
  });

  final Uint8List imageBytes;
  final double aspectRatio;
  final String title;

  @override
  State<CropImagePage> createState() => _CropImagePageState();
}

class _CropImagePageState extends State<CropImagePage> {
  final _controller = CropController();
  bool _cropping = false;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: Text(widget.title),
          actions: [
            TextButton(
              onPressed: _cropping
                  ? null
                  : () {
                      setState(() => _cropping = true);
                      _controller.crop();
                    },
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                disabledForegroundColor: Colors.white38,
              ),
              child: Text(_cropping ? 'CROPPING…' : 'DONE'),
            ),
          ],
        ),
        body: Crop(
          image: widget.imageBytes,
          controller: _controller,
          aspectRatio: widget.aspectRatio,
          baseColor: Colors.black,
          onCropped: (result) {
            switch (result) {
              case CropSuccess(:final croppedImage):
                Navigator.of(context).pop(croppedImage);
              case CropFailure(:final cause):
                setState(() => _cropping = false);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Could not crop image: $cause')),
                );
            }
          },
        ),
      );
}
