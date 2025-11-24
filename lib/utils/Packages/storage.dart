import 'dart:convert';
import 'dart:isolate';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecureStorage {
  final _storage = const FlutterSecureStorage();

  Future writeSecureData({required String key, required String value}) async {
    var writeData = await _storage.write(key: key, value: value);
    return writeData;
  }

  Future readSecureStorage({required String key}) async {
    var readData = await _storage.read(key: key);
    return readData;
  }

  Future deleteSecureData({required String key}) async {
    var deleteData = await _storage.delete(
        key: key, iOptions: getIOSOptions(), aOptions: getAndroidOptions());
    return deleteData;
  }

  Future deleteAllData() async {
    var deleteAllData = await _storage.deleteAll();
    return deleteAllData;
  }

  static IOSOptions getIOSOptions() => const IOSOptions(
      accountName: "MeeroLink",
      accessibility: KeychainAccessibility.first_unlock);

  static AndroidOptions getAndroidOptions() => const AndroidOptions(
      encryptedSharedPreferences: true,
      keyCipherAlgorithm:
          KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
      storageCipherAlgorithm: StorageCipherAlgorithm.AES_CBC_PKCS7Padding,
      sharedPreferencesName: "MeeroLink");

  ///
  ///
  ///
  ///
  ///
  ///
  ///
//?  Below code is for storing offline advisory data in secure storage to be used in case of no internet connection or slow internet connection
  ///
  ///
  ///
  ///
  ///
  ///
  ///

  // Future storeFarmerId(String farmerId) async {
  //   final prefs = await SharedPreferences.getInstance();
  //   List<String> storedKeys = prefs.getStringList('storedFarmerIds') ?? [];
  //   if (!storedKeys.contains(farmerId)) {
  //     storedKeys.add(farmerId);
  //     await prefs.setStringList('storedFarmerIds', storedKeys);
  //   }
  // }

  // Future<void> cleanOldOfflineAdvisoryData(SendPort sendPort) async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();

  //   List<String> storedKeys = prefs.getStringList('storedFarmerIds') ?? [];

  //   for (String key in storedKeys) {
  //     String? jsonData = await readSecureStorage(key: key);
  //     if (jsonData != null) {
  //       Map<String, dynamic> storedData = jsonDecode(jsonData);
  //       int storedTime = storedData['timestamp'] ?? 0;
  //       int currentTime = DateTime.now().millisecondsSinceEpoch;

  //       if (currentTime - storedTime > 604800000) {
  //         // If data is older than 24 hrs
  //         await deleteOfflineAdvisoryData(key);
  //       }
  //     }
  //   }
  //   sendPort.send(true);
  // }

  // Future<void> deleteOfflineAdvisoryData(String farmerId) async {
  //   try {
  //     SharedPreferences prefs = await SharedPreferences.getInstance();

  //     await deleteSecureData(key: farmerId);
  //     // Remove farmerId from SharedPreferences list
  //     List<String> storedKeys = prefs.getStringList('storedFarmerIds') ?? [];
  //     storedKeys.remove(farmerId);
  //     await prefs.setStringList('storedFarmerIds', storedKeys);

  //     logger.i('Deleted stored data for Farmer ID: $farmerId');
  //   } catch (e) {
  //     logger.i('Error deleting offline advisory data: $e');
  //   }
  // }

  // Future<void> runCleanOldOfflineData() async {
  //   ReceivePort receivePort = ReceivePort();

  //   await Isolate.spawn(cleanOldOfflineAdvisoryData, receivePort.sendPort);

  //   receivePort.listen((message) {
  //     if (message == true) {
  //       logger.d("✅ Old advisory data cleanup completed!");
  //     }
  //   });
  // }
}
