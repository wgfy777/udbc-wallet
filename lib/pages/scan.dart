import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../widgets/appbar.dart';
import '../widgets/scan_code_animation.dart';

class ScanCode extends StatefulWidget {
  final void Function(String result) onScanCompleted;
  const ScanCode({super.key, required this.onScanCompleted});

  @override
  State<ScanCode> createState() => _ScanCode();
}

class _ScanCode extends State<ScanCode> {
  Barcode? _barcode;
  final MobileScannerController controller = MobileScannerController();

  void _handleBarcode(BarcodeCapture barcodes) async {
    if (mounted) {
      final barcode = barcodes.barcodes.firstOrNull;
      if (barcode != null) {
        // 更新状态
        setState(() {
          _barcode = barcode;
        });

        // 调用回调函数
        widget.onScanCompleted(barcode.displayValue ?? '');

        // 停止扫描并返回
        await controller.stop();
        // ignore: use_build_context_synchronously
        Navigator.pop(context);
      }
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Appbar(
        title: "扫码",
        showLeading: true,
      ).init(context),
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: controller,
            onDetect: _handleBarcode,
          ),
          // 条形码扫描动画
          QrCodeScanAnimation(),
        ],
      ),
    );
  }
}