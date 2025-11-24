import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_qr_reader/flutter_qr_reader.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';

import 'qrreaderview.dart';
import '../constants.dart';

class MLQRReader extends StatefulWidget {
  const MLQRReader({Key? key, required this.onScan}) : super(key: key);
  final Function onScan;

  @override
  State<MLQRReader> createState() => _MLQRReaderState();
}

class _MLQRReaderState extends State<MLQRReader>
    with SingleTickerProviderStateMixin {
  int currentScanCount = 0;
  // QrReaderViewController? controller;
  bool scanningEnabled = true;
  late AnimationController _animationController;
  MobileScannerController cameraController = MobileScannerController();
  late Timer _timer;
  final ImagePicker _picker = ImagePicker();

  void _upState() {
    setState(() {});
  }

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
  }

  @override
  void dispose() {
    _timer.cancel();
    if (_animationController.isAnimating) {
      _animationController.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final File file = File(pickedFile.path);
      cameraController.analyzeImage(file.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(
        'Scan meeTAG',
        //
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              Fluttertoast.showToast(msg: barcodes[0].rawValue.toString());
              if (barcodes.isNotEmpty) {
                widget.onScan(barcodes[0].rawValue);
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
          Positioned(
            bottom: 50,
            left: 50,
            child: InkWell(
              onTap: _pickImage,
              child: const Icon(
                CupertinoIcons.photo,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            bottom: 50,
            right: 50,
            child: InkWell(
              onTap: () => cameraController.toggleTorch(),
              child: ValueListenableBuilder(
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
            ),
          ),
        ],
      ),
    );
  }
}
