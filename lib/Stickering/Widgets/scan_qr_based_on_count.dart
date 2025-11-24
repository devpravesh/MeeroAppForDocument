import 'dart:async';
import 'dart:developer';

import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_qr_reader/flutter_qr_reader.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../utils/Widget/qrreaderview.dart';
import '../controller/controller.dart';

class ScanQRBasedOnCount extends StatefulWidget {
  final int scanCount;
  const ScanQRBasedOnCount({super.key, required this.scanCount});

  @override
  State<ScanQRBasedOnCount> createState() => _ScanQRBasedOnCountState();
}

class _ScanQRBasedOnCountState extends State<ScanQRBasedOnCount>
    with SingleTickerProviderStateMixin {
  final StickeringController _controller = Get.find<StickeringController>();

  int currentScanCount = 0;
  // QrReaderViewController? controller;
  bool scanningEnabled = true;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  MobileScannerController cameraController = MobileScannerController();
  void _upState() {
    setState(() {});
  }

  late Timer _timer;

  void _initAnimation() {
    setState(() {
      _animationController = AnimationController(
          vsync: this, duration: const Duration(milliseconds: 1000));
    });
    _animationController
      ..addListener(_upState)
      ..addStatusListener((state) {
        if (state == AnimationStatus.completed) {
          _timer = Timer(const Duration(seconds: 1), () {
            _animationController.reverse(from: 1.0);
          });
        } else if (state == AnimationStatus.dismissed) {
          _timer = Timer(const Duration(seconds: 1), () {
            _animationController.forward(from: 0.0);
          });
        }
      });
    _animationController.forward(from: 0.0);
  }

  @override
  void initState() {
    super.initState();
    _initAnimation();

    // _animationController = AnimationController(
    //   vsync: this,
    //   duration: Duration(seconds: 1),
    // );

    // _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
    //   CurvedAnimation(
    //     parent: _animationController,
    //     curve: Curves.easeInOut,
    //   ),
    // );

    // // Start the animation when the widget is first built
    // _animationController.forward();
  }

  @override
  void dispose() {
    _timer.cancel();
    if (_animationController.isAnimating) {
      _animationController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(
        'Scan meeTAG',
        action: [
          IconButton(
            color: Colors.white,
            icon: ValueListenableBuilder(
              valueListenable: cameraController,
              builder: (context, state, child) {
                switch (state.torchState) {
                  case TorchState.off:
                    return const Icon(Icons.flashlight_off_outlined,
                        color: Colors.grey);
                  case TorchState.on:
                    return const Icon(Icons.flashlight_on_outlined,
                        color: Colors.yellow);
                  case TorchState.auto:
                    return const Icon(Icons.flashlight_off_outlined,
                        color: Colors.grey);

                  case TorchState.unavailable:
                    return const Icon(Icons.flashlight_off_outlined,
                        color: Colors.grey);
                }
              },
            ),
            iconSize: 32.0,
            onPressed: () => cameraController.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            // fit: BoxFit.contain,
            controller: cameraController,
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              // final Uint8List? image = capture.image;

              for (final barcode in barcodes) {
                if (scanningEnabled &&
                    _controller.totalsubmeeTags.length < widget.scanCount) {
                  log("Scanned QR Code: $barcode");
                  _controller.getTotalScannedQr(barcode.rawValue.toString());

                  setState(() {});
                  if (_controller.totalsubmeeTags.length == widget.scanCount) {
                    Get.back();
                  }
                } else {
                  // Stop scanning after reaching the scan limit
                  setState(() {
                    scanningEnabled = false;
                  });
                  // Get.back();
                  // print("Scan limit reached. Scanning stopped.");
                }
                // Fluttertoast.showToast(msg: 'Barcode found! ${barcode.rawValue}');
              }
            },
          ),
          Positioned(
            left: (Get.width - 300) / 2,
            top: (Get.height - 200) * 0.333333,
            child: CustomPaint(
              // painter: QrScanBoxPainter(
              //   boxLineColor: Colors.white,
              //   animationValue: _animationController.value,
              //   isForward:
              //       _animationController.status == AnimationStatus.forward,
              // ),
              child: const SizedBox(
                width: 300,
                height: 300,
              ),
            ),
          ),
          // AnimatedBuilder(
          //   animation: _fadeAnimation,
          //   builder: (context, child) {
          //     return Opacity(
          //       opacity: _fadeAnimation.value,
          //       child: Container(
          //         color: Colors.white, // Adjust color as needed
          //       ),
          //     );
          //   },
          // ),
          Positioned(
            bottom: 20,
            right: 20,
            child: Row(
              children: [
                Text(
                  "meeTAG Scanned Count: ${_controller.totalsubmeeTags.length} / ${widget.scanCount}",
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // void handleScanResult(String result) {
  //   if (currentScanCount < scanCount) {
  //     print("Scanned QR Code: $result");
  //     setState(() {
  //       currentScanCount++;
  //     });
  //   } else {
  //     controller?.stopCamera();
  //     print("Scan limit reached. Scanning stopped.");
  //   }
  // }
}
