import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../models/booth_settings.dart';
import '../shared/app_theme.dart';
import 'crop_image_page.dart';
import 'settings_controller.dart';

/// Owner-only landing screen (bottom-nav "Home" destination): booth
/// branding — background, hero image, print header image, and app font.
/// Printer pairing and print layout live on their own nav destinations.
class HomePage extends StatefulWidget {
  const HomePage({required this.settings, super.key});

  final SettingsController settings;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Landing background fills a portrait tablet screen; hero image sits in a
  // roomier portrait block (icon/headline/subtext today). Keep in sync with
  // the crop step below and with landing_page.dart's rendering.
  static const _backgroundAspectRatio = 9 / 16;
  static const _heroAspectRatio = 3 / 4;
  static const _printHeaderAspectRatio = 3 / 1;
  static const _printHeaderTextMaxLength = 40;

  late final TextEditingController _businessName;
  late final TextEditingController _landingHeadline;
  late final TextEditingController _landingSubtext;
  late final TextEditingController _printHeaderText;
  Object? _pickError;

  @override
  void initState() {
    super.initState();
    final value = widget.settings.value;
    _businessName = TextEditingController(text: value.businessName);
    _landingHeadline = TextEditingController(text: value.landingHeadline);
    _landingSubtext = TextEditingController(text: value.landingSubtext);
    _printHeaderText = TextEditingController(text: value.printHeaderText);
  }

  @override
  void dispose() {
    _businessName.dispose();
    _landingHeadline.dispose();
    _landingSubtext.dispose();
    _printHeaderText.dispose();
    super.dispose();
  }

  Future<void> _update(BoothSettings next) => widget.settings.update(next);

  /// Picks an image, walks the owner through cropping it to [aspectRatio],
  /// then copies the result into app-persistent storage under
  /// [fileNamePrefix] — the picker's own returned path is a temp location
  /// that isn't guaranteed to survive between app launches.
  Future<void> _pickCropAndPersistImage({
    required String fileNamePrefix,
    required double aspectRatio,
    required String cropTitle,
    required ValueChanged<String> onPersisted,
  }) async {
    setState(() => _pickError = null);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['png', 'jpg', 'jpeg'],
        withData: true,
      );
      if (result == null) return;
      final bytes = result.files.single.bytes;
      if (bytes == null) {
        throw StateError('Select a valid PNG or JPG image.');
      }
      if (!mounted) return;
      final cropped = await Navigator.of(context).push<Uint8List>(
        MaterialPageRoute(
          builder: (_) => CropImagePage(
            imageBytes: bytes,
            aspectRatio: aspectRatio,
            title: cropTitle,
          ),
        ),
      );
      if (cropped == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final destPath = '${dir.path}/$fileNamePrefix.png';
      await File(destPath).writeAsBytes(cropped);
      onPersisted(destPath);
    } catch (error) {
      if (mounted) setState(() => _pickError = error);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: widget.settings,
        builder: (context, _) => _buildScaffold(context),
      );

  Widget _buildScaffold(BuildContext context) {
    final value = widget.settings.value;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.home_rounded),
            SizedBox(width: 10),
            Text('Home'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _Section(
            title: 'Branding',
            children: [
              if (_pickError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text('$_pickError',
                      style: const TextStyle(color: AppColors.error)),
                ),
              Text('Landing background',
                  style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(height: 4),
              Text('Portrait image, cropped to fill the screen (9:16).',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.secondaryGray)),
              const SizedBox(height: 8),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    child: value.landingBackgroundPath == null
                        ? Image.asset(
                            'assets/images/landing_background.png',
                            width: 56,
                            height: 88,
                            fit: BoxFit.cover,
                          )
                        : Image.file(
                            File(value.landingBackgroundPath!),
                            width: 56,
                            height: 88,
                            fit: BoxFit.cover,
                          ),
                  ),
                  const Spacer(),
                  IntrinsicWidth(
                    child: OutlinedButton(
                      onPressed: () => _pickCropAndPersistImage(
                        fileNamePrefix: 'landing_background',
                        aspectRatio: _backgroundAspectRatio,
                        cropTitle: 'Crop background',
                        onPersisted: (path) => _update(
                            value.copyWith(landingBackgroundPath: path)),
                      ),
                      child: const Text('CHANGE'),
                    ),
                  ),
                  if (value.landingBackgroundPath != null) ...[
                    const SizedBox(width: 8),
                    IntrinsicWidth(
                      child: TextButton(
                        onPressed: () => _update(
                            value.copyWith(clearLandingBackground: true)),
                        child: const Text('RESET'),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              Text('Hero image', style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(height: 4),
              Text(
                'Replaces the icon, headline, and subtext on the landing '
                'page with your own image, cropped to 3:4.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.secondaryGray),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    child: value.heroImagePath == null
                        ? Container(
                            width: 66,
                            height: 88,
                            color: AppColors.backgroundLight,
                            alignment: Alignment.center,
                            child: Icon(logoStyleIcon(value.logoStyle),
                                color: AppColors.primaryPurple),
                          )
                        : Image.file(
                            File(value.heroImagePath!),
                            width: 66,
                            height: 88,
                            fit: BoxFit.cover,
                          ),
                  ),
                  const Spacer(),
                  IntrinsicWidth(
                    child: OutlinedButton(
                      onPressed: () => _pickCropAndPersistImage(
                        fileNamePrefix: 'hero',
                        aspectRatio: _heroAspectRatio,
                        cropTitle: 'Crop hero image',
                        onPersisted: (path) =>
                            _update(value.copyWith(heroImagePath: path)),
                      ),
                      child: const Text('CHANGE'),
                    ),
                  ),
                  if (value.heroImagePath != null) ...[
                    const SizedBox(width: 8),
                    IntrinsicWidth(
                      child: TextButton(
                        onPressed: () =>
                            _update(value.copyWith(clearHeroImage: true)),
                        child: const Text('RESET'),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Text('Or pick a suggested icon:',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.secondaryGray)),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final style in kSuggestedLogoStyles) ...[
                    _SuggestedLogo(
                      style: style,
                      selected: value.heroImagePath == null &&
                          value.logoStyle == style,
                      onTap: () => _update(value.copyWith(
                          logoStyle: style, clearHeroImage: true)),
                    ),
                    const SizedBox(width: 10),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _landingHeadline,
                decoration: const InputDecoration(
                  labelText: 'Landing headline',
                  hintText: 'Strike a pose, create a memory!',
                ),
                onChanged: (text) =>
                    _update(value.copyWith(landingHeadline: text)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _landingSubtext,
                decoration: const InputDecoration(
                  labelText: 'Landing description',
                  hintText:
                      'Take photos. Get prints. Scan. Download. Keep it forever.',
                ),
                onChanged: (text) =>
                    _update(value.copyWith(landingSubtext: text)),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: value.fontFamily,
                decoration: const InputDecoration(labelText: 'App font'),
                items: [
                  for (final family in kAvailableFontFamilies)
                    DropdownMenuItem(value: family, child: Text(family)),
                ],
                onChanged: (family) {
                  if (family != null) {
                    _update(value.copyWith(fontFamily: family));
                  }
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _businessName,
                decoration: const InputDecoration(labelText: 'Booth name'),
                onChanged: (text) =>
                    _update(value.copyWith(businessName: text)),
              ),
            ],
          ),
          _Section(
            title: 'Print header',
            children: [
              Text(
                'Shown full-width at the top of the print for every layout '
                '— solo, trio, classic 4, and six strip. If no image is set, '
                'the text below is shown instead, centered and auto-sized '
                'to fit.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.secondaryGray),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    child: Container(
                      width: 88,
                      height: 30,
                      color: AppColors.backgroundLight,
                      alignment: Alignment.center,
                      child: value.printHeaderImagePath == null
                          ? const Icon(Icons.image_outlined,
                              color: AppColors.secondaryGray)
                          : Image.file(
                              File(value.printHeaderImagePath!),
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  const Spacer(),
                  IntrinsicWidth(
                    child: OutlinedButton(
                      onPressed: () => _pickCropAndPersistImage(
                        fileNamePrefix: 'print_header',
                        aspectRatio: _printHeaderAspectRatio,
                        cropTitle: 'Crop header image',
                        onPersisted: (path) => _update(
                            value.copyWith(printHeaderImagePath: path)),
                      ),
                      child: const Text('CHANGE'),
                    ),
                  ),
                  if (value.printHeaderImagePath != null) ...[
                    const SizedBox(width: 8),
                    IntrinsicWidth(
                      child: TextButton(
                        onPressed: () => _update(
                            value.copyWith(clearPrintHeaderImage: true)),
                        child: const Text('RESET'),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _printHeaderText,
                maxLength: _printHeaderTextMaxLength,
                decoration: const InputDecoration(
                  labelText: 'Header text (used when no image is set)',
                  hintText: 'MAKE A MEMORY',
                ),
                onChanged: (text) =>
                    _update(value.copyWith(printHeaderText: text)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SuggestedLogo extends StatelessWidget {
  const _SuggestedLogo({
    required this.style,
    required this.selected,
    required this.onTap,
  });

  final String style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            shape: BoxShape.circle,
            border: selected
                ? Border.all(color: AppColors.secondaryDark, width: 2)
                : null,
          ),
          padding: const EdgeInsets.all(2),
          child: Icon(logoStyleIcon(style), color: Colors.white, size: 20),
        ),
      );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ...children,
            ],
          ),
        ),
      );
}
