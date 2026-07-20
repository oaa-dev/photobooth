import 'package:flutter/material.dart';

import '../printing/bluetooth_printer_controller.dart';
import '../settings/settings_controller.dart';
import '../shared/app_theme.dart';
import '../shared/layout_options.dart';
import '../shared/route_names.dart';
import 'camera_capture_page.dart';

class ChooseLayoutPage extends StatefulWidget {
  const ChooseLayoutPage(
      {required this.settings, required this.printer, super.key});

  final SettingsController settings;
  final BluetoothPrinterController printer;

  @override
  State<ChooseLayoutPage> createState() => _ChooseLayoutPageState();
}

class _ChooseLayoutPageState extends State<ChooseLayoutPage> {
  LayoutTemplate _selected = layoutTemplates.last;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: Navigator.of(context).pop),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Choose photo layout',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text('Select your preferred edition',
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 20),
                Expanded(
                  child: GridView.builder(
                    itemCount: layoutTemplates.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: .78,
                    ),
                    itemBuilder: (context, index) {
                      final template = layoutTemplates[index];
                      final selected = template.id == _selected.id;
                      return _LayoutCard(
                        template: template,
                        selected: selected,
                        onTap: () => setState(() => _selected = template),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        settings: const RouteSettings(
                            name: GuestRoutes.cameraCapture),
                        builder: (_) => CameraCapturePage(
                          settings: widget.settings,
                          printer: widget.printer,
                          layoutShots: _selected.shots,
                        ),
                      ),
                    ),
                    child: const Text('CONTINUE'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _LayoutCard extends StatelessWidget {
  const _LayoutCard({
    required this.template,
    required this.selected,
    required this.onTap,
  });

  final LayoutTemplate template;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 2 / 3,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(AppRadius.control),
                            border: Border.all(
                              color: selected
                                  ? AppColors.primaryPurple
                                  : Colors.black12,
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: _LayoutSlots(shots: template.shots),
                        ),
                      ),
                      if (selected)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: AppColors.secondaryDark,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check_rounded,
                                size: 14, color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              template.label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            Text(
              template.sublabel,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.secondaryGray, fontSize: 11),
            ),
          ],
        ),
      );
}

/// Small mock-up of the print layout's photo slots: a single frame for solo,
/// stacked for trio, a 2x2 grid for classic 4, a 3x2 grid for six strip.
class _LayoutSlots extends StatelessWidget {
  const _LayoutSlots({required this.shots});

  final int shots;

  @override
  Widget build(BuildContext context) {
    Widget slot() => Expanded(
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        );

    Widget row() => Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [slot(), slot()],
        );

    switch (shots) {
      case 1:
        return Padding(
          padding: const EdgeInsets.all(2),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      case 3:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [slot(), slot(), slot()],
        );
      case 4:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: row()),
            Expanded(child: row()),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: row()),
            Expanded(child: row()),
            Expanded(child: row()),
          ],
        );
    }
  }
}
