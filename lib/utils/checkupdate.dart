// import 'dart:developer';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:package_info_plus/package_info_plus.dart';
// import 'package:satisfied_version/satisfied_version.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:url_launcher/url_launcher_string.dart';
// import 'constants.dart';

// class CheckUpdate extends GetConnect {
//   static String? serverAppVersionAndroid;
//   static String? serverAppVersionIOS;
//   static String? appStoreUrl;
//   static bool requiresUpdate = false;
//   static Future<void> checkForUpdate() async {
//     // logger.d(serverAppVersionAndroid.toString());
//     PackageInfo packageInfo = await PackageInfo.fromPlatform();
//     String currentAppVersion = packageInfo.version;
//     log("Checking Update");
//     log('$currentAppVersion,$serverAppVersionIOS');
//     if (Platform.isAndroid &&
//         serverAppVersionAndroid != null &&
//         SatisfiedVersion.string(
//             currentAppVersion, "<$serverAppVersionAndroid")) {
//       requiresUpdate = true;
//     } else if (Platform.isIOS &&
//         serverAppVersionIOS != null &&
//         SatisfiedVersion.string(currentAppVersion, "<$serverAppVersionIOS")) {
//       requiresUpdate = true;
//     }

//     if (requiresUpdate) {
//       Get.defaultDialog(
//         onWillPop: () async {
//           return false;
//         },
//         title: "Update Required".tr,
//         content: Text(
//             "A new version of the app is available. Please update to continue using the app."
//                 .tr),
//         barrierDismissible: false,
//         textConfirm: "Update Now".tr,
//         confirmTextColor: Colors.white,
//         onConfirm: () async {
//           if (Platform.isIOS) {
//             appStoreUrl =
//                 'https://apps.apple.com/in/app/meerolink/id6449595550';
//           } else if (Platform.isAndroid) {
//             appStoreUrl =
//                 'https://play.google.com/store/apps/details?id=com.meerolink.app';
//           }

//           if (appStoreUrl != null && await canLaunchUrlString(appStoreUrl!)) {
//             final Uri url = Uri.parse(appStoreUrl!);
//             await launchUrl(url);
//           }
//         },
//       );
//     }
//   }

//   Future<Response> checkAppVersionFromAPI() async {
//     final response = await get(
//       '${MLconst.apiUrl}/getAppVersion',
//     );
//     return response;
//   }
// }

// class CheckVersionController extends GetxController {
//   final CheckUpdate service = CheckUpdate();
//   @override
//   void onInit() {
//     fetchData();
//     super.onInit();
//   }

//   final RxList<AppVersionModel> appVersions = <AppVersionModel>[].obs;
//   void fetchData() async {
//     final response = await service.checkAppVersionFromAPI();
//     if (response.status.hasError) {
//       logger.d(response.body);
//     } else {
//       appVersions.assign(AppVersionModel.fromJson(response.body));
//       log(double.tryParse(appVersions[0].version![0].iosVersion!).toString());
//       CheckUpdate.serverAppVersionAndroid =
//           appVersions[0].version![0].androidVersion!;
//       CheckUpdate.serverAppVersionIOS = appVersions[0].version![0].iosVersion!;
//       // log(CheckUpdate.serverAppVersionIOS, name: "IOS Version Name");
//       CheckUpdate.checkForUpdate();
//     }
//   }
// }
// //

// //
// //
// //
// //

// class AppVersionModel {
//   String? status;
//   List<Version>? version;

//   AppVersionModel({
//     this.status,
//     this.version,
//   });

//   factory AppVersionModel.fromJson(Map<String, dynamic> json) =>
//       AppVersionModel(
//         status: json["status"],
//         version: json["version"] == null
//             ? []
//             : List<Version>.from(
//                 json["version"]!.map((x) => Version.fromJson(x))),
//       );

//   Map<String, dynamic> toJson() => {
//         "status": status,
//         "version": version == null
//             ? []
//             : List<dynamic>.from(version!.map((x) => x.toJson())),
//       };
// }

// class Version {
//   String? androidVersion;
//   String? iosVersion;

//   Version({
//     this.androidVersion,
//     this.iosVersion,
//   });

//   factory Version.fromJson(Map<String, dynamic> json) => Version(
//         androidVersion: json["androidVersion"],
//         iosVersion: json["iosVersion"],
//       );

//   Map<String, dynamic> toJson() => {
//         "androidVersion": androidVersion,
//         "iosVersion": iosVersion,
//       };
// }
