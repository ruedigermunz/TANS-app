// The only file that imports mobile_scanner.
// Ported and adapted from OpenStrap Edge (AGPL-3.0, github.com/OpenStrap/edge
// lib/scan/barcode_reader.dart).

import 'package:flutter/widgets.dart';
import 'package:mobile_scanner/mobile_scanner.dart' as ms;

/// Product-barcode formats. A QR code is not a food.
enum BarcodeFormat { ean13, ean8, upcA, upcE }

/// Why the reader can't show a preview.
class BarcodeReaderError {
  const BarcodeReaderError({required this.permissionDenied});
  final bool permissionDenied;
}

typedef BarcodeReaderErrorBuilder = Widget Function(BuildContext, BarcodeReaderError);

/// Camera preview that reports the first detected code and stops.
class BarcodeReaderWidget extends StatefulWidget {
  const BarcodeReaderWidget({super.key, required this.formats, required this.onDetect, required this.errorBuilder});

  final List<BarcodeFormat> formats;
  final ValueChanged<String> onDetect;
  final BarcodeReaderErrorBuilder errorBuilder;

  @override
  State<BarcodeReaderWidget> createState() => _BarcodeReaderWidgetState();
}

class _BarcodeReaderWidgetState extends State<BarcodeReaderWidget> {
  late final ms.MobileScannerController _controller = ms.MobileScannerController(
    formats: widget.formats.map(_map).toList(),
  );
  bool _done = false;

  static ms.BarcodeFormat _map(BarcodeFormat f) => switch (f) {
    BarcodeFormat.ean13 => ms.BarcodeFormat.ean13,
    BarcodeFormat.ean8 => ms.BarcodeFormat.ean8,
    BarcodeFormat.upcA => ms.BarcodeFormat.upcA,
    BarcodeFormat.upcE => ms.BarcodeFormat.upcE,
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(ms.BarcodeCapture capture) {
    if (_done) return;
    String? code;
    for (final b in capture.barcodes) {
      final v = b.rawValue?.trim();
      if (v != null && v.isNotEmpty) {
        code = v;
        break;
      }
    }
    if (code == null) return;
    _done = true;
    widget.onDetect(code);
  }

  @override
  Widget build(BuildContext context) => ms.MobileScanner(
    controller: _controller,
    onDetect: _onDetect,
    errorBuilder: (_, e) => widget.errorBuilder(
      context,
      BarcodeReaderError(permissionDenied: e.errorCode == ms.MobileScannerErrorCode.permissionDenied),
    ),
  );
}
