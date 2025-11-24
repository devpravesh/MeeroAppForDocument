import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../colors.dart';

class QrcodeReaderView extends StatefulWidget {
  final Widget? headerWidget;
  final Future Function(String)? onScan;
  final double? scanBoxRatio;
  final Color boxLineColor;
  final Widget? helpWidget;

  const QrcodeReaderView({
    Key? key,
    this.onScan,
    this.headerWidget,
    this.boxLineColor = MSColors.msg,
    this.helpWidget,
    this.scanBoxRatio = 0.85,
  }) : super(key: key);

  @override
  State<QrcodeReaderView> createState() => _QrcodeReaderViewState();
}

class _QrcodeReaderViewState extends State<QrcodeReaderView>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool openFlashlight = false;
  final MobileScannerController _scannerController = MobileScannerController();

  @override
  void initState() {
    super.initState();
    _initAnimation();
  }

  void _initAnimation() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  void _onScan(BarcodeCapture capture) async {
    if (capture.barcodes.isEmpty) return;
    final code = capture.barcodes.first.rawValue;
    if (code == null) return;
    log("Scanned QR: $code");
    _scannerController.stop();
    await widget.onScan?.call(code);
    _scannerController.start();
  }

  Future<void> _toggleFlashlight() async {
    await _scannerController.toggleTorch();
    openFlashlight = _scannerController == TorchState.on;
    setState(() {});
  }

  Future<void> _scanImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    final barcodeCapture = await _scannerController.analyzeImage(pickedFile.path);
    if (barcodeCapture != null && barcodeCapture.barcodes.isNotEmpty) {
      await widget.onScan?.call(barcodeCapture.barcodes.first.rawValue ?? '');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final qrScanSize = MediaQuery.of(context).size.width * (widget.scanBoxRatio ?? 0.85);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: MSColors.msg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _scannerController,
            onDetect: _onScan,
          ),
          if (widget.headerWidget != null) widget.headerWidget!,
          Center(
            child: CustomPaint(
              // painter: QrScanBoxPainter(
              //   boxLineColor: widget.boxLineColor,
              //   animationValue: _animationController.value,
              //   isForward: _animationController.status == AnimationStatus.forward,
              // ),
              child: SizedBox(
                width: qrScanSize,
                height: qrScanSize,
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height * 0.7,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: Icon(
                    openFlashlight ? Icons.flash_on : Icons.flash_off,
                    color: Colors.white,
                    size: 32,
                  ),
                  onPressed: _toggleFlashlight,
                ),
                IconButton(
                  icon: const Icon(Icons.image, color: Colors.white, size: 32),
                  onPressed: _scanImage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
