import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../settings/settings_controller.dart';
import 'photo_preview_page.dart';

class ImageSelectionPage extends StatefulWidget {
  const ImageSelectionPage(
      {required this.settings, required this.captures, super.key});

  final SettingsController settings;
  final List<XFile> captures;

  @override
  State<ImageSelectionPage> createState() => _ImageSelectionPageState();
}

class _ImageSelectionPageState extends State<ImageSelectionPage> {
  int _layoutCount = 4;
  String _theme = 'Classic';
  final Set<int> _selectedIndexes = {};

  void _setLayout(int count) {
    setState(() {
      _layoutCount = count;
      while (_selectedIndexes.length > count) {
        _selectedIndexes.remove(_selectedIndexes.last);
      }
    });
  }

  void _toggleImage(int index) {
    setState(() {
      if (_selectedIndexes.contains(index)) {
        _selectedIndexes.remove(index);
      } else if (_selectedIndexes.length < _layoutCount) {
        _selectedIndexes.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedPhotos =
        _selectedIndexes.map((index) => widget.captures[index]).toList();
    final ready = selectedPhotos.length == _layoutCount;
    return Scaffold(
      appBar: AppBar(title: const Text('Choose your favourites')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Choose your layout',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('1 shot')),
                ButtonSegment(value: 2, label: Text('2 shots')),
                ButtonSegment(value: 3, label: Text('3 shots')),
                ButtonSegment(value: 4, label: Text('4 shots')),
              ],
              selected: {_layoutCount},
              onSelectionChanged: (selection) => _setLayout(selection.first),
            ),
            const SizedBox(height: 20),
            Text(
              'Select $_layoutCount photos — ${_selectedIndexes.length} of $_layoutCount selected',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              itemCount: widget.captures.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: MediaQuery.sizeOf(context).width > 600 ? 4 : 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final selected = _selectedIndexes.contains(index);
                return InkWell(
                  onTap: () => _toggleImage(index),
                  borderRadius: BorderRadius.circular(16),
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected
                            ? Theme.of(context).colorScheme.primary
                            : Colors.black12,
                        width: selected ? 4 : 1,
                      ),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(File(widget.captures[index].path),
                              fit: BoxFit.cover),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: CircleAvatar(
                            radius: 15,
                            backgroundColor: selected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.white,
                            child: Text(
                              selected
                                  ? '${_selectedIndexes.toList().indexOf(index) + 1}'
                                  : '${index + 1}',
                              style: TextStyle(
                                  color:
                                      selected ? Colors.white : Colors.black87),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Text('Choose a template and effects',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['Classic', 'Party', 'Lavender', 'Midnight']
                  .map((theme) => ChoiceChip(
                        label: Text(theme),
                        selected: _theme == theme,
                        onSelected: (_) => setState(() => _theme = theme),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: ready
                  ? () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PhotoPreviewPage(
                            settings: widget.settings,
                            photos: selectedPhotos,
                            themeName: _theme,
                          ),
                        ),
                      )
                  : null,
              icon: const Icon(Icons.preview_rounded),
              label: const Text('VIEW FINAL PREVIEW'),
            ),
          ],
        ),
      ),
    );
  }
}
