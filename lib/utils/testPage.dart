// // import 'dart:typed_data';

// // import 'package:flutter/material.dart';
// // import 'package:fluttertoast/fluttertoast.dart';
// // import 'package:mobile_scanner/mobile_scanner.dart';

// // class TestPage extends StatefulWidget {
// //   const TestPage({super.key});

// //   @override
// //   State<TestPage> createState() => _TestPageState();
// // }

// // class _TestPageState extends State<TestPage> {
// //   MobileScannerController cameraController = MobileScannerController();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Mobile Scanner'),
//         actions: [
//           IconButton(
//             color: Colors.white,
//             icon: 
//             ValueListenableBuilder(
//               valueListenable: cameraController,
//               builder: (context, state, child) {
//                 switch (state.torchState) {
//                   case TorchState.off:
//                     return const Icon(Icons.flashlight_off_outlined,
//                         color: Colors.grey);
//                   case TorchState.on:
//                     return const Icon(Icons.flashlight_on_outlined,
//                         color: Colors.yellow);
//                   case TorchState.auto:
//                    return const Icon(Icons.flashlight_off_outlined,
//                         color: Colors.grey);
                   
//                   case TorchState.unavailable:
//                     return const Icon(Icons.flashlight_off_outlined,
//                         color: Colors.grey);
//                 }
//               },
//             ),
//             iconSize: 32.0,
//             onPressed: () => cameraController.toggleTorch(),
//           ),
//         ],
//       ),
//       body: MobileScanner(
//         // fit: BoxFit.contain,
//         controller: cameraController,
//         onDetect: (capture) {
//           final List<Barcode> barcodes = capture.barcodes;
//           final Uint8List? image = capture.image;
//           for (final barcode in barcodes) {
//             Fluttertoast.showToast(msg: 'Barcode found! ${barcode.rawValue}');
//           }
//         },
//       ),
//     );
//   }
// }
