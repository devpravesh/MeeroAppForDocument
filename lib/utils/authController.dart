import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_jailbreak_detection/flutter_jailbreak_detection.dart';
import 'package:get/get.dart';
import '../frida_server_detection.dart';
import 'Analytics/analytics.dart';
import 'constants.dart';
import 'routes.dart';
import 'Packages/storage.dart';

class AuthController extends GetxController {
  final SecureStorage secureStorage = SecureStorage();
  bool? _jailbroken;

  @override
  void onInit() async {
    super.onInit();
    AnalyticsService().trackAppOpen();
    // First, check for jailbreak/root detection
    await initPlatformState();

    // After jailbreak/root detection, proceed with normal app flow
    checkUserAndNavigate();
  }

  /// Jailbreak/Root detection logic
  Future<void> initPlatformState() async {
    bool jailbroken = false;
    bool developerMode = false;
    bool suspiciousServer = false;

    try {
      // Check if the device is jailbroken/rooted
      jailbroken = await FlutterJailbreakDetection.jailbroken;

      // Check if developer mode is enabled
      developerMode = await FlutterJailbreakDetection.developerMode;

      // Check for suspicious server running
      suspiciousServer = await ServerDetection.isSuspiciousServerRunning();
    } on PlatformException catch (e) {
      // If there's a platform exception, log it and assume potential issues
      debugPrint('Error while detecting root/server status: $e');
      jailbroken = true;
      developerMode = true;
      suspiciousServer = true;
    }

    // Combine results for final device status
    _jailbroken = jailbroken || suspiciousServer;

    // Log the results for debugging
    debugPrint('Device Jailbroken: $jailbroken');
    debugPrint('Developer Mode: $developerMode');
    debugPrint('Suspicious Server Running: $suspiciousServer');

    // Show an alert if the device is rooted/jailbroken or a suspicious server is detected
    if (_jailbroken ?? false) {
      await _showRootedDeviceAlert();
    }
  }

  /// Show alert dialog if the device is rooted/jailbroken
  Future<void> _showRootedDeviceAlert() async {
    await Get.dialog(
      PopScope(
          canPop: false,
          child: AlertDialog(
            title: const Text("Warning"),
            content: const Text(
                "Your device is rooted/jailbroken. This can affect the security of the app."),
            actions: <Widget>[
              TextButton(
                child: const Text("OK"),
                onPressed: () {
                  if (kDebugMode) {
                    Get.back();
                  } else {
                    SystemNavigator.pop();
                  }
                },
              ),
            ],
          )),
      barrierDismissible:
          false, // Prevent dismissing the dialog until acknowledged
    );
  }

  /// Check if user is logged in and navigate accordingly
  void checkUserAndNavigate() async {
    // Checking if the user is logged in or not
    var isexist = await secureStorage.readSecureStorage(key: MLconst.apiToken);

    // Checking if the user came through a dynamic link
    final PendingDynamicLinkData? initialLink =
        // ignore: deprecated_member_use
        await FirebaseDynamicLinks.instance.getInitialLink();

    if (initialLink != null && isexist == null) {
      final Uri deepLink = initialLink.link;
      signupQuery = deepLink.queryParameters;

      if (deepLink.path == "register" ||
          deepLink.path == "/register/" ||
          deepLink.path == "/register") {
        Get.offAllNamed(Routes.mobileRegister);
      } else {
        Get.offAllNamed(Routes.pageNotFount);
      }
    } else {
      // Delay to simulate a splash screen or loading time
      Future.delayed(const Duration(seconds: 2), () async {
        if (isexist != null) {
          Get.offAllNamed(Routes.dashboard);
        } else {
          Get.offAllNamed(Routes.onBoarding);
        }
      });
    }
  }
}
