import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ServerDetection {
  static const platform = MethodChannel('serverdetection/detection');

  /// Checks for suspicious servers running on the device.
  static Future<bool> isSuspiciousServerRunning() async {
    try {
      final bool result =
          await platform.invokeMethod('isSuspiciousServerRunning');
      return result;
    } catch (e) {
      debugPrint("Error detecting suspicious servers: $e");
      return false;
    }
  }
}

void checkForSuspiciousServers() async {
  final isServerRunning = await ServerDetection.isSuspiciousServerRunning();
  if (isServerRunning) {
    Fluttertoast.showToast(msg: "Suspicious server detected!");
    // Take appropriate actions (e.g., show an alert, terminate the app)
  } else {
    Fluttertoast.showToast(msg: "No suspicious server detected.");
  }
}
