import 'dart:convert';
import 'dart:developer';

// import 'package:connectivity/connectivity.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
// import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Utils {
  static Future<bool> checkInternet() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.mobile) {
      return true;
    } else if (connectivityResult == ConnectivityResult.wifi) {
      return true;
    }
    return false;
  }

  static Future<bool> hasInternetConnection() async {
    var connectivityResult = await Connectivity().checkConnectivity();

    // Check if connected to WiFi or Mobile Data
    if (connectivityResult == ConnectivityResult.none) {
      return false; // No internet at all
    }

    try {
      final dio = Dio();
      final response = await dio.get(
        'https://www.google.com',
        options: Options(
          receiveTimeout:
              const Duration(seconds: 5), // Timeout in case of slow network
          sendTimeout: const Duration(seconds: 5),
        ),
      );

      if (response.statusCode == 200) {
        return true; // Internet is stable
      } else {
        return false; // Internet is connected but not stable
      }
    } catch (e) {
      return false; // Exception means no stable internet
    }
  }

  ///! The function is for get id from url like below urls
  ///
  /// String url1 = "https://www.meetag.in/h-s/MjAyNDAzMQ==";
  ///
  /// String url2 = "https://www.meetag.in/h-s?id=MjAyNDAzMQ==";
  ///
  /// Return as MjAyNDAzMQ==
  static String? getIdFromUrl(String url) {
    Uri uri = Uri.parse(url);
    String? id = uri.queryParameters['id'];
    if (id != null) {
      // Check if id is valid Base64 encoded string
      try {
        String decodedId = utf8.decode(base64.decode(id));
        if (id == base64.encode(utf8.encode(decodedId))) {
          return id;
        }
      } catch (e) {
        return null;
      }
    }
    // If id is not found in query parameters, try to extract from path
    List<String> segments = uri.pathSegments;
    if (segments.isNotEmpty) {
      String lastSegment = segments.last;
      // Check if last segment is valid Base64 encoded string
      try {
        String decodedId = utf8.decode(base64.decode(lastSegment));
        if (lastSegment == base64.encode(utf8.encode(decodedId))) {
          return lastSegment;
        }
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  static String strTobase64(var result) {
    try {
      var value = getIdFromUrl(result);
      Codec<String, String> stringToBase64 = utf8.fuse(base64);
      if (value != null) {
        String decoded = stringToBase64.decode(value);
        return decoded;
      } else {
        Get.back();
        Get.snackbar("QR Not Valid".tr, "Please Scan Valid QR".tr,
            backgroundColor: Colors.red[400], colorText: Colors.white);
        return "";
      }
    } catch (e) {
      Get.back();
      log(e.toString());
      Get.snackbar("QR Not Valid".tr, "Please Scan Valid QR".tr,
          backgroundColor: Colors.red[400], colorText: Colors.white);
      return "";
    }
  }
}
