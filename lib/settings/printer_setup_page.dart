import 'package:flutter/material.dart';

import '../printing/bluetooth_printer_controller.dart';
import '../shared/app_theme.dart';
import 'settings_controller.dart';

/// Owner-only screen for pairing/selecting the thermal printer, over either
/// Bluetooth or wired USB. Bluetooth pairing itself still happens in the
/// device's OS Bluetooth settings (this package only talks to already-paired
/// devices); USB devices just need to be physically plugged in (via an OTG
/// cable) and granted the OS's one-time USB permission prompt. Either way,
/// this page lists the available devices, lets the owner pick which one the
/// booth prints to, and offers a test print to confirm the connection
/// actually works.
class PrinterSetupPage extends StatefulWidget {
  const PrinterSetupPage(
      {required this.settings, required this.printer, super.key});

  final SettingsController settings;
  final BluetoothPrinterController printer;

  @override
  State<PrinterSetupPage> createState() => _PrinterSetupPageState();
}

class _PrinterSetupPageState extends State<PrinterSetupPage> {
  late String _connectionMode = widget.settings.value.printerConnectionType;
  List<PrinterDevice>? _devices;
  List<UsbPrinterDevice>? _usbDevices;
  Object? _loadError;
  Object? _actionError;

  @override
  void initState() {
    super.initState();
    widget.printer.refreshConnectionStatus();
    if (_connectionMode == 'usb') {
      _loadUsbDevices();
    } else {
      _loadDevices();
    }
  }

  void _refresh() =>
      _connectionMode == 'usb' ? _loadUsbDevices() : _loadDevices();

  Future<void> _loadDevices() async {
    setState(() {
      _devices = null;
      _loadError = null;
    });
    try {
      final devices = await widget.printer.pairedDevices();
      if (!mounted) return;
      setState(() => _devices = devices);
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error);
    }
  }

  Future<void> _loadUsbDevices() async {
    setState(() {
      _usbDevices = null;
      _loadError = null;
    });
    try {
      final devices = await widget.printer.usbPairedDevices();
      if (!mounted) return;
      setState(() => _usbDevices = devices);
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error);
    }
  }

  Future<void> _connect(PrinterDevice device) async {
    setState(() => _actionError = null);
    try {
      final connected = await widget.printer.connect(device.address);
      if (!connected) {
        setState(() => _actionError =
            'Could not connect to ${device.name}. Make sure it is powered on and in range.');
        return;
      }
      await widget.settings.update(widget.settings.value.copyWith(
        printerConnectionType: 'bluetooth',
        printerAddress: device.address,
        printerName: device.name,
      ));
      // MIUI/HyperOS and other OEM battery managers can silently kill the
      // Bluetooth socket while backgrounded even when Android's own Doze
      // wouldn't — see BluetoothPrinterController.requestIgnoreBatteryOptimizations.
      await widget.printer.requestIgnoreBatteryOptimizations();
    } catch (error) {
      if (!mounted) return;
      setState(() => _actionError = error);
    }
  }

  Future<void> _connectUsb(UsbPrinterDevice device) async {
    setState(() => _actionError = null);
    try {
      final connected = await widget.printer.connectUsb(device);
      if (!connected) {
        setState(() => _actionError =
            'Could not connect to ${device.name} over USB. Check the cable and that the printer is powered on.');
        return;
      }
      await widget.settings.update(widget.settings.value.copyWith(
        printerConnectionType: 'usb',
        printerName: device.name,
        printerUsbVendorId: device.vendorId,
        printerUsbProductId: device.productId,
      ));
    } catch (error) {
      if (!mounted) return;
      setState(() => _actionError = error);
    }
  }

  Future<void> _disconnect() async {
    await widget.printer.disconnect();
    await widget.settings
        .update(widget.settings.value.copyWith(clearPrinter: true));
  }

  Future<void> _testPrint() async {
    setState(() => _actionError = null);
    try {
      await widget.printer
          .printTestPage(paperWidthMm: widget.settings.value.paperWidth);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Test page sent to the printer.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _actionError = error);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.print_rounded),
              SizedBox(width: 10),
              Text('Printer setup'),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Refresh devices',
              onPressed: _refresh,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: AnimatedBuilder(
          animation: widget.printer,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _StatusCard(
                connected: widget.printer.isConnected,
                printerName: widget.settings.value.printerName,
                isUsb: widget.printer.isUsbConnected,
                onDisconnect: widget.printer.isConnected ? _disconnect : null,
              ),
              const SizedBox(height: 16),
              if (widget.printer.isConnected) ...[
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: widget.printer.isBusy ? null : _testPrint,
                    icon: const Icon(Icons.receipt_long_rounded),
                    label: const Text('SEND TEST PRINT'),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (_actionError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text('$_actionError',
                      style: const TextStyle(color: AppColors.error)),
                ),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                      value: 'bluetooth',
                      label: Text('Bluetooth'),
                      icon: Icon(Icons.bluetooth_rounded)),
                  ButtonSegment(
                      value: 'usb',
                      label: Text('USB'),
                      icon: Icon(Icons.usb_rounded)),
                ],
                selected: {_connectionMode},
                onSelectionChanged: (selection) {
                  setState(() => _connectionMode = selection.first);
                  if (selection.first == 'usb' && _usbDevices == null) {
                    _loadUsbDevices();
                  } else if (selection.first == 'bluetooth' &&
                      _devices == null) {
                    _loadDevices();
                  }
                },
              ),
              const SizedBox(height: 16),
              if (_connectionMode == 'bluetooth')
                ..._buildBluetoothList()
              else
                ..._buildUsbList(),
            ],
          ),
        ),
      );

  List<Widget> _buildBluetoothList() => [
        Text('PAIRED DEVICES',
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text(
          'Pair the printer in your device\'s Bluetooth settings first, '
          'then pick it here.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        if (_loadError != null)
          Text('Could not list paired devices: $_loadError',
              style: const TextStyle(color: AppColors.error))
        else if (_devices == null)
          const Center(
              child: Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(),
          ))
        else if (_devices!.isEmpty)
          const Text(
              'No paired Bluetooth devices found. Open your device\'s '
              'system Bluetooth settings, pair the printer there '
              'first, then tap refresh above.')
        else
          ..._devices!.map((device) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.bluetooth_rounded),
                  title: Text(device.name),
                  subtitle: Text(device.address),
                  trailing: widget.printer.isConnected &&
                          !widget.printer.isUsbConnected &&
                          widget.printer.connectedAddress == device.address
                      ? const Icon(Icons.check_circle_rounded,
                          color: AppColors.success)
                      : IntrinsicWidth(
                          child: TextButton(
                            onPressed: widget.printer.isBusy
                                ? null
                                : () => _connect(device),
                            child: const Text('CONNECT'),
                          ),
                        ),
                ),
              )),
      ];

  List<Widget> _buildUsbList() => [
        Text('USB PRINTERS',
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text(
          'Connect the printer with a USB OTG cable, then tap refresh — '
          'the OS may show a one-time USB permission prompt.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        if (_loadError != null)
          Text('Could not list USB devices: $_loadError',
              style: const TextStyle(color: AppColors.error))
        else if (_usbDevices == null)
          const Center(
              child: Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(),
          ))
        else if (_usbDevices!.isEmpty)
          const Text(
              'No USB printer detected. Connect it with an OTG cable and '
              'tap refresh above.')
        else
          ..._usbDevices!.map((device) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.usb_rounded),
                  title: Text(device.name),
                  subtitle: Text('${device.manufacturer} · '
                      '${device.vendorId}:${device.productId}'),
                  trailing: widget.printer.isConnected &&
                          widget.printer.isUsbConnected &&
                          widget.printer.connectedAddress ==
                              '${device.vendorId}:${device.productId}'
                      ? const Icon(Icons.check_circle_rounded,
                          color: AppColors.success)
                      : IntrinsicWidth(
                          child: TextButton(
                            onPressed: widget.printer.isBusy
                                ? null
                                : () => _connectUsb(device),
                            child: const Text('CONNECT'),
                          ),
                        ),
                ),
              )),
      ];
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.connected,
    required this.printerName,
    required this.isUsb,
    required this.onDisconnect,
  });

  final bool connected;
  final String? printerName;
  final bool isUsb;
  final VoidCallback? onDisconnect;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                connected ? Icons.print_rounded : Icons.print_disabled_rounded,
                color: connected ? AppColors.success : AppColors.secondaryGray,
                size: 32,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      connected
                          ? 'Connected (${isUsb ? 'USB' : 'Bluetooth'})'
                          : 'Not connected',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (printerName != null)
                      Text(printerName!,
                          style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              if (onDisconnect != null)
                IntrinsicWidth(
                  child: TextButton(
                      onPressed: onDisconnect,
                      child: const Text('DISCONNECT')),
                ),
            ],
          ),
        ),
      );
}
