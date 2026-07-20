import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../settings/settings_controller.dart';

/// A theme with a fixed number of photo windows composited over background
/// artwork, instead of the generic full-width strip layout.
class WindowedTemplate {
  const WindowedTemplate({
    required this.shotCount,
    required this.asset,
    required this.aspectRatio,
    required this.photoRects,
  });

  /// Only offered as a theme choice when the capture count matches exactly.
  final int shotCount;
  final String asset;
  final double aspectRatio;

  /// One rect per photo window, in capture order, as fractions of the
  /// artwork's width/height.
  final List<Rect> photoRects;
}

/// The plain header-image/photos/date/QR strip with no template artwork.
/// Always offered as a theme choice, for every layout, regardless of shot
/// count — it's the [PrintPreviewCard] fallback path used whenever
/// `windowedTemplates[themeName]` doesn't match.
const defaultTheme = 'Default';

/// A solo-shot-only template: a One Piece style "WANTED" bounty poster with
/// the guest's photo composited into the poster's photo window. The window
/// was measured from the 1086x1448 source image.
const onePieceTheme = 'Onepiece';

/// A trio-shot-only template: a Kodak-style 35mm filmstrip with three photo
/// windows, one per captured shot, measured from the 836x1881 source image.
const filmstripTheme = 'Filmstrip';

/// A trio-shot-only template: a minimalist "Happy Birthday!" card with three
/// photo windows, measured from the 860x1828 source image.
const birthday1Theme = 'Birthday1';

/// A solo-shot-only template: a minimalist "Happy Birthday!" card with one
/// photo window, measured from the 1024x1536 source image.
const birthday2Theme = 'Birthday2';

/// A four-shot-only template: a minimalist "Happy Birthday!" card with four
/// equal square photo windows in a 2x2 grid, measured from 1024x1536 artwork.
const birthday3Theme = 'Birthday3';

const windowedTemplates = {
  onePieceTheme: WindowedTemplate(
    shotCount: 1,
    asset: 'assets/images/templates/onepiece_wanted.png',
    aspectRatio: 1086 / 1448,
    photoRects: [Rect.fromLTRB(0.2247, 0.2341, 0.7680, 0.6285)],
  ),
  filmstripTheme: WindowedTemplate(
    shotCount: 3,
    asset: 'assets/images/templates/filmstrip_kodak.png',
    aspectRatio: 836 / 1881,
    photoRects: [
      Rect.fromLTRB(0.2368, 0.0553, 0.7668, 0.3296),
      Rect.fromLTRB(0.2368, 0.3519, 0.7668, 0.6225),
      Rect.fromLTRB(0.2368, 0.6454, 0.7668, 0.9133),
    ],
  ),
  birthday1Theme: WindowedTemplate(
    shotCount: 3,
    asset: 'assets/images/templates/birthday1.png',
    aspectRatio: 860 / 1828,
    photoRects: [
      Rect.fromLTRB(0.1442, 0.0323, 0.9093, 0.2910),
      Rect.fromLTRB(0.1442, 0.3020, 0.9093, 0.5646),
      Rect.fromLTRB(0.1442, 0.5744, 0.9093, 0.8299),
    ],
  ),
  birthday2Theme: WindowedTemplate(
    shotCount: 1,
    asset: 'assets/images/templates/birthday2.png',
    aspectRatio: 1024 / 1536,
    photoRects: [Rect.fromLTRB(0.1240, 0.0443, 0.9277, 0.7630)],
  ),
  birthday3Theme: WindowedTemplate(
    shotCount: 4,
    asset: 'assets/images/templates/birthday3.png',
    aspectRatio: 1024 / 1536,
    photoRects: [
      Rect.fromLTRB(0.1318, 0.1875, 0.5127, 0.4401),
      Rect.fromLTRB(0.5352, 0.1875, 0.9141, 0.4401),
      Rect.fromLTRB(0.1318, 0.4564, 0.5127, 0.7077),
      Rect.fromLTRB(0.5352, 0.4564, 0.9141, 0.7077),
    ],
  ),
};

/// A guest-adjustable pan/zoom layered on top of a photo's default
/// `BoxFit.cover` framing within its slot.
@immutable
class PhotoTransform {
  const PhotoTransform({this.offset = Offset.zero, this.scale = 1});

  static const identity = PhotoTransform();

  final Offset offset;
  final double scale;

  PhotoTransform copyWith({Offset? offset, double? scale}) => PhotoTransform(
        offset: offset ?? this.offset,
        scale: scale ?? this.scale,
      );
}

List<PhotoTransform> identityTransforms(int count) =>
    List.generate(count, (_) => PhotoTransform.identity);

/// The composed final print/strip: header, photos, footer, date, and QR icon
/// — shared by the theme-picker's live preview and the QR download page so
/// both render exactly the same design.
class PrintPreviewCard extends StatelessWidget {
  const PrintPreviewCard({
    required this.settings,
    required this.photos,
    required this.themeName,
    required this.photoTransforms,
    this.onTransformsChanged,
    super.key,
  });

  final SettingsController settings;
  final List<XFile> photos;
  final String themeName;

  /// One pan/zoom transform per photo, same order as [photos].
  final List<PhotoTransform> photoTransforms;

  /// Null renders every photo read-only (no drag/pinch gestures) — used for
  /// pages that only display the already-chosen composition.
  final ValueChanged<List<PhotoTransform>>? onTransformsChanged;

  void _updateTransform(int index, PhotoTransform next) {
    final updated = [...photoTransforms];
    updated[index] = next;
    onTransformsChanged!(updated);
  }

  @override
  Widget build(BuildContext context) {
    final template = windowedTemplates[themeName];
    if (template != null && photos.length == template.shotCount) {
      return _WindowedPhotoTemplate(
        template: template,
        photos: photos,
        photoTransforms: photoTransforms,
        onTransformsChanged: onTransformsChanged == null
            ? null
            : (index, next) => _updateTransform(index, next),
      );
    }

    final value = settings.value;
    return AspectRatio(
      aspectRatio: .57,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
                color: Colors.black26, blurRadius: 14, offset: Offset(0, 5)),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              if (value.printHeaderImagePath != null) ...[
                SizedBox(
                  width: double.infinity,
                  child: Image.file(File(value.printHeaderImagePath!),
                      fit: BoxFit.fitWidth),
                ),
                const SizedBox(height: 8),
              ] else if (value.printHeaderText.isNotEmpty) ...[
                SizedBox(
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.center,
                    child: Text(
                      value.printHeaderText,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: const TextStyle(
                          fontSize: 32, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              ...List.generate(
                photos.length,
                (index) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: _TransformablePhoto(
                      path: photos[index].path,
                      transform: photoTransforms[index],
                      onChanged: onTransformsChanged == null
                          ? null
                          : (next) => _updateTransform(index, next),
                    ),
                  ),
                ),
              ),
              if (value.showDate)
                Text(DateTime.now().toLocal().toString().substring(0, 10),
                    style: const TextStyle(fontSize: 8)),
              if (value.showQrCode)
                const Padding(
                  padding: EdgeInsets.only(top: 5),
                  child: Icon(Icons.qr_code_2_rounded, size: 26),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Composites the guest's photos into a [WindowedTemplate]'s photo windows,
/// one per shot in capture order, each center-cropped to fill its window
/// without distorting the template artwork.
///
/// Wrapped in a white margin: an 80mm thermal roll can't reliably print all
/// the way to the paper's physical edge, so the artwork is inset instead of
/// bleeding edge-to-edge.
class _WindowedPhotoTemplate extends StatelessWidget {
  const _WindowedPhotoTemplate({
    required this.template,
    required this.photos,
    required this.photoTransforms,
    required this.onTransformsChanged,
  });

  final WindowedTemplate template;
  final List<XFile> photos;
  final List<PhotoTransform> photoTransforms;
  final void Function(int index, PhotoTransform next)? onTransformsChanged;

  static const _printMargin = 12.0;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
                color: Colors.black26, blurRadius: 14, offset: Offset(0, 5)),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(_printMargin),
          child: AspectRatio(
            aspectRatio: template.aspectRatio,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = constraints.maxHeight;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      template.asset,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.high,
                    ),
                    for (var index = 0; index < photos.length; index++)
                      Positioned(
                        left: template.photoRects[index].left * width,
                        top: template.photoRects[index].top * height,
                        width: template.photoRects[index].width * width,
                        height: template.photoRects[index].height * height,
                        child: _TransformablePhoto(
                          path: photos[index].path,
                          transform: photoTransforms[index],
                          onChanged: onTransformsChanged == null
                              ? null
                              : (next) => onTransformsChanged!(index, next),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      );
}

/// A photo slot the guest can drag to reposition and pinch to zoom, layered
/// on top of the default `BoxFit.cover` framing. Read-only (no gestures)
/// when [onChanged] is null.
class _TransformablePhoto extends StatefulWidget {
  const _TransformablePhoto({
    required this.path,
    required this.transform,
    required this.onChanged,
  });

  final String path;
  final PhotoTransform transform;
  final ValueChanged<PhotoTransform>? onChanged;

  @override
  State<_TransformablePhoto> createState() => _TransformablePhotoState();
}

class _TransformablePhotoState extends State<_TransformablePhoto> {
  static const _minScale = 1.0;
  static const _maxScale = 3.0;

  // Scale captured at gesture start: `ScaleUpdateDetails.scale` is
  // cumulative from the start of the gesture, not incremental, so the next
  // scale is this base multiplied by that cumulative factor.
  double _baseScale = 1;

  @override
  Widget build(BuildContext context) => ClipRect(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;
            final transform = widget.transform;
            final image = Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..translateByDouble(
                    transform.offset.dx, transform.offset.dy, 0, 1)
                ..scaleByDouble(
                    transform.scale, transform.scale, transform.scale, 1)
                // Mirror horizontally so the guest's photo matches the
                // mirror-like selfie view they saw during capture, instead
                // of the camera sensor's true (backwards-looking) output.
                // Applied last so it acts on the source content before
                // pan/zoom, leaving drag/pinch feeling unaffected.
                ..scaleByDouble(-1, 1, 1, 1),
              child: Image.file(
                File(widget.path),
                width: size.width,
                height: size.height,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
              ),
            );

            final onChanged = widget.onChanged;
            if (onChanged == null) {
              return image;
            }

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onScaleStart: (_) => _baseScale = transform.scale,
              onScaleUpdate: (details) {
                final nextScale =
                    (_baseScale * details.scale).clamp(_minScale, _maxScale);
                final maxDx = size.width * (nextScale - 1) / 2;
                final maxDy = size.height * (nextScale - 1) / 2;
                final nextOffset = Offset(
                  (transform.offset.dx + details.focalPointDelta.dx)
                      .clamp(-maxDx, maxDx),
                  (transform.offset.dy + details.focalPointDelta.dy)
                      .clamp(-maxDy, maxDy),
                );
                onChanged(PhotoTransform(offset: nextOffset, scale: nextScale));
              },
              child: image,
            );
          },
        ),
      );
}
