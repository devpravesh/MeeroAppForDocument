// // import 'dart:developer';

// // import 'package:get/get.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:meerolink/utils/network_service/network_client.dart';

// // import '../../Dashboard/controller/dashboardcontroller.dart';
// // import '../../utils/network_service/api_endpoints.dart';

// // // class CPPController extends NetworkClient {}

// // // Future<void> storePitData({
// // //   required int userId,
// // //   required String lang,
// // //   required String title,
// // //   required int farmerId,
// // //   required String type,
// // //   required double latitude,
// // //   required double longitude,
// // //   required String createIP,
// // // }) async {
// // //   final uri = Uri.parse(
// // //     'http://localhost:180/storePitData'
// // //     '?userId=$userId'
// // //     '&lang=$lang'
// // //     '&title=${Uri.encodeComponent(title)}'
// // //     '&farmerId=$farmerId'
// // //     '&type=$type'
// // //     '&latitude=$latitude'
// // //     '&longitude=$longitude'
// // //     '&createIP=$createIP',
// // //   );

// // //   final response = await http.post(
// // //     uri,
// // //     headers: {
// // //       'api-token': 'nmPrRUxnLJ2G2MzaHrKBXZKM5UtnWUadCO94aNdj',
// // //     },
// // //   );

// // //   if (response.statusCode == 200) {
// // //     print('✅ Data submitted successfully');
// // //     print(response.body);
// // //   } else {
// // //     print('❌ Failed: ${response.statusCode}');
// // //     print(response.body);
// // //   }
// // // }

// // class CppController extends NetworkClient {
// //   var cppCompostPitList = [];
// //   var isLoading = true.obs;
// //   Future<void> storePitData({
// //     required int userId,
// //     required String lang,
// //     required String title,
// //     required int farmerId,
// //     required String type,
// //     required double latitude,
// //     required double longitude,
// //     required String createIP,
// //   }) async {
// //     final uri = Uri.parse(
// //       'http://localhost:180/storePitData'
// //       '?userId=$userId'
// //       '&lang=$lang'
// //       '&title=${Uri.encodeComponent(title)}'
// //       '&farmerId=$farmerId'
// //       '&type=$type'
// //       '&latitude=$latitude'
// //       '&longitude=$longitude'
// //       '&createIP=$createIP',
// //     );

// //     final response = await http.post(
// //       uri,
// //       headers: {
// //         'api-token': 'nmPrRUxnLJ2G2MzaHrKBXZKM5UtnWUadCO94aNdj',
// //       },
// //     );

// //     if (response.statusCode == 200) {
// //       print('✅ Data submitted successfully');
// //       print(response.body);
// //     } else {
// //       print('❌ Failed: ${response.statusCode}');
// //       print(response.body);
// //     }
// //   }

// //   Future<void> getCPPCompostPitList() async {
// //     try {
// //       cppCompostPitList.clear();
// //       isLoading(true);
// //       await get(
// //         url: ApiEndPoints.getCPPCompostPitList,
// //         params: {
// //           "farmerId": Get.find<DashboardController>().farmerId.toString(),
// //           "lang": Get.find<DashboardController>().language,
// //           "userId": Get.find<DashboardController>().userId.toString(),
// //           'ccType': 'CPP'
// //         },
// //         isCompanyId: false,
// //       ).then((value) {
// //         log('CPP API REsponse----${value.data}');
// //         if (value.statusCode == 200) {
// //           log('API REsponse----${value.data}');
// //           cppCompostPitList.addAll(value.data['pendingPayments']);
// //         }
// //       });
// //     } finally {
// //       isLoading(false);
// //     }
// //   }
// // }

// import 'package:get/get.dart';
// import 'package:logger/logger.dart';
// import 'package:meerolink/utils/network_service/network_client.dart';

// import '../../Dashboard/controller/dashboardcontroller.dart';
// import '../../utils/network_service/api_endpoints.dart';

// final logger = Logger();

// class CppController extends NetworkClient {
//   var cppCompostPitList = [].obs;
//   var isLoading = false.obs;

//   Future<void> getCPPCompostPitList() async {
//     try {
//       cppCompostPitList.clear();
//       isLoading(true);

//       await get(
//         url: ApiEndPoints.getCPPCompostPitList,
//         params: {
//           "farmerId":
//               '47', //Get.find<DashboardController>().farmerId.toString(),
//           "lang": Get.find<DashboardController>().language,
//           "userId": Get.find<DashboardController>().userId.toString(),
//           "ccType": "CPP"
//         },
//         isCompanyId: false,
//       ).then((value) {
//         logger.d('CPP API Response: ${value.data}');
//         if (value.statusCode == 200) {
//           final list = value.data['cppc'] ?? [];
//           cppCompostPitList.addAll(list);
//         } else {
//           logger.e("Failed with status: ${value.statusCode}");
//         }
//       });
//     } catch (e) {
//       logger.e("Error fetching compost pit list: $e");
//     } finally {
//       isLoading(false);
//     }
//   }

//   Future<void> storePitData({
//     required String title,
//     required String type,
//     required dynamic farmerId,
//     required double latitude,
//     required double longitude,
//   }) async {
//     // final uri = Uri.parse(
//     //   'http://localhost:180/storePitData'
//     //   '?userId=$userId'
//     //   '&lang=$lang'
//     //   '&title=${Uri.encodeComponent(title)}'
//     //   '&farmerId=$farmerId'
//     //   '&type=$type'
//     //   '&latitude=$latitude'
//     //   '&longitude=$longitude'
//     //   '&createIP=$createIP',
//     // );

//     // final response =
//     var response = await post(
//         url: ApiEndPoints.storePitData,
//         params: {
//           //   '?userId=$userId'
//           //  '&lang=$lang'
//           'title': title,
//           'farmerId':
//               farmerId, // Get.find<DashboardController>().farmerId.toString(),
//           'type': type,
//           'latitude': '$latitude',
//           'longitude': '$longitude',
//           'createIP': '-',
//         },
//         isCompanyId: false);

//     if (response.statusCode == 200) {
//       logger.d('✅ Data submitted successfully: ${response.data['msg']}');
//     } else {
//       logger.e('❌ Failed: ${response.statusCode} → ${response.data['msg']}');
//     }
//   }
// }

import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart' show TextEditingController;
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:meerolink/Utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/network_service/network_client.dart';

import '../../Dashboard/controller/dashboardcontroller.dart';
import '../../Farmer/Model/farmlistmodel.dart';
import '../../utils/network_service/api_endpoints.dart';
import '../models/compost_cycle_response_model.dart';
import '../models/cpp_composit_pit_model.dart';

final logger = Logger();

class CppController extends NetworkClient {
  void resetForm() {
    imageFile = null;
    remarksController.clear();
  }

  @override
  void onClose() {
    resetForm();
    super.onClose();
  }

  var cppCompostPitList = <CPPCompositPitModel>[].obs; // now model list
  var isLoading = false.obs;
  var selectedCcType = 'CPP'.obs;
//  var compostCycleDetails = <CppCycleDetailModel>[].obs;
  var cppCompostCycleDetails = {}.obs; // raw response for cycle details
  final remarksController = TextEditingController();
  File? imageFile;
  // Future<void> getCPPCompostPitList() async {
  //   try {
  //     cppCompostPitList.clear();
  //     isLoading(true);

  //     await get(
  //       url: ApiEndPoints.getCPPCompostPitList,
  //       params: {
  //         "farmerId": '47', // or Get.find<DashboardController>().farmerId.toString()
  //         "lang": Get.find<DashboardController>().language,
  //         "userId": Get.find<DashboardController>().userId.toString(),
  //         "ccType":selectedCcType.value,  //"CPP"
  //       },
  //       isCompanyId: false,
  //     ).then((value) {
  //       logger.d('CPP API Response: ${value.data}');
  //       if (value.statusCode == 200) {
  //         final list = value.data['cppc'] ?? [];
  //         final models = List<CPPCompositPitModel>.from(
  //           list.map((e) => CPPCompositPitModel.fromJson(e)),
  //         );
  //         cppCompostPitList.addAll(models);
  //       } else {
  //         logger.e("Failed with status: ${value.statusCode}");
  //       }
  //     });
  //   } catch (e) {
  //     logger.e("Error fetching compost pit list: $e");
  //   } finally {
  //     isLoading(false);
  //   }
  // }

  Future<void> getCPPCompostPitListWithType(
      String ccType, dynamic farmerId) async {
    try {
      cppCompostPitList.clear();
      isLoading(true);

      await get(
        url: ApiEndPoints.getCPPCompostPitList,
        params: {
          "farmerId": farmerId?.toString() ?? '0',
          // "lang": Get.find<DashboardController>().language,
          "userId": Get.find<DashboardController>().userId.toString(),
          "ccType": ccType
        },
        isCompanyId: false,
      ).then((value) {
        logger.d('CPP API Response: ${value.data}');
        log('CPP API Response: ${value.data}');
        if (value.statusCode == 200) {
          cppCompostPitList.clear();
          final list = value.data['cppc'] ?? [];
          final models = List<CPPCompositPitModel>.from(
            list.map((e) => CPPCompositPitModel.fromJson(e)),
          );
          cppCompostPitList.addAll(models);
        } else {
          logger.e("Failed with status: ${value.statusCode}");
        }
      });
    } catch (e) {
      logger.e("Error fetching compost pit list: $e");
    } finally {
      isLoading(false);
    }
  }

  /// Fetch compost cycle details for a specific pit (dynamic id + type)
  // Future<void> getCPPCompostCycleDetailsForPit({
  //   required dynamic cppCompostId,
  //   required dynamic ccType,
  // }) async {
  //   try {
  //     cppCompostCycleDetails.clear();
  //     isLoading(true);

  //     await get(
  //       url: ApiEndPoints.getCPPCompostCycleDetailsForPit,
  //       params: {
  //         "lang": "en",
  //         "userId": Get.find<DashboardController>().userId.toString(),
  //         "cppCompostId": cppCompostId,
  //         "ccType": ccType,
  //       },
  //       // headers: {
  //       //   "api-token": "BifTDwQW6wx5xKpMyOULbLtQEfA4TEljRCSYTY1n"
  //       // },
  //       isCompanyId: false,
  //     ).then((value) {
  //       logger.d('CPP Compost Cycle Details API Response: ${value.data}');
  //       if (value.statusCode == 200) {
  //         cppCompostCycleDetails.addAll(value.data ?? {});
  //       } else {
  //         logger.e("Failed with status: ${value.statusCode}");
  //       }
  //     });
  //   } catch (e) {
  //     logger.e("Error fetching compost cycle details: $e");
  //   } finally {
  //     isLoading(false);
  //   }
  // }

  // ✅ Now store model
  var compostCycleResponse = Rxn<CompostCycleResponseModel>();

  Future<void> getCPPCompostCycleDetailsForPit({
    required dynamic cppCompostId,
    required dynamic ccType,
  }) async {
    try {
      isLoading(true);
      compostCycleResponse.value = null;

      await get(
        url: ApiEndPoints.getCPPCompostCycleDetailsForPit,
        params: {
          // "lang": "en",
          "userId": Get.find<DashboardController>().userId.toString(),
          "cppCompostId": cppCompostId,
          "ccType": ccType,
        },
        isCompanyId: false,
      ).then((value) {
        logger.d('CPP Compost Cycle Details API Response: ${value.data}');
        log('CPP Compost Cycle Details API Response: ${value.data}');
        if (value.statusCode == 200 && value.data != null) {
          compostCycleResponse.value =
              CompostCycleResponseModel.fromJson(value.data);
        } else {
          logger.e("Failed with status: ${value.statusCode}");
        }
      });
    } catch (e) {
      logger.e("Error fetching compost cycle details: $e");
    } finally {
      isLoading(false);
    }
  }

  Future<void> storePitData({
    required String title,
    required String type,
    required dynamic farmerId,
    required double latitude,
    required double longitude,
    required File? imageFile,
  }) async {
    String? imageName;
    if (imageFile != null) {
      imageName = imageFile.path.split('/').last; // ✅ extract file name
    }

    var response = await post(
      url: ApiEndPoints.storePitData,
      params: {
        'title': title,
        'farmerId': farmerId,
        'type': type,
        'latitude': '$latitude',
        'longitude': '$longitude',
        'createIP': '-',
        'fileName': imageName,
      },
      isCompanyId: false,
    );

    if (response.statusCode == 200 && response.data['status'] == 'success') {
      Get.back();
      DialogUtils.getsuccesssnack(response.data['msg']);
      logger.d('✅ Data submitted : ${response.data['msg']}');

      // 🟢 Step 2: Get the follow-up record ID from API response
      final int pitBedId = response.data['id'];
      logger.d('📦 Follow-up Record ID: $pitBedId');

      // 🟢 Step 3: Upload image to S3 if exists
      if (imageFile != null) {
        // final now = DateTime.now();
        // final String s3BucketMonth = now.month.toString().padLeft(2, '0');
        // final String s3BucketYear = now.year.toString();

        final String s3UploadPath =
            'Uploads/Attachments/cppcompost/pitbed/$pitBedId/$imageName';

        logger.i('🚀 Uploading image to: $s3UploadPath');

        await postS3(
          url: s3UploadPath,
          file: imageFile,
          isAudio: false,
        ).then((value) {
          if (value.statusCode == 200) {
            logger.i('✅ Image uploaded successfully to S3');
            imageFile = null;
          } else {
            logger.e('❌ Failed to upload image to S3: ${value.statusCode}');
            imageFile = null;
          }
        }).catchError((err) {
          logger.e('⚠️ Error uploading image to S3: $err');
        });
      }
      imageFile = null;
      // Get.back(); // Navigate back after success
      // logger.d('✅ Data submitted successfully: ${response.data['msg']}');
    } else {
      DialogUtils.getwarningsnack(response.data['msg']);
      logger.e('❌ Failed: ${response.statusCode} → ${response.data['msg']}');
      // logger.e('❌ Failed: ${response.statusCode} → ${response.data['msg']}');
    }
  }

  final startDateController = TextEditingController();

  Future<void> addCPPCompostNewCycle({
    required String type,
    required dynamic farmerId,
    required dynamic cppCompostId,
    required String startDate,
  }) async {
    // final String formattedDate =
    //     DateFormat('yyyy-MM-dd').format(DateTime.now());
    var response = await post(
      url: ApiEndPoints.addCPPCompostNewCycle,
      params: {
        'farmerId': farmerId,
        'ccType': type,
        'cppCompostId': '$cppCompostId',
        'startDate': startDate,
        'createIP': '-',
      },
      isCompanyId: false,
    );

    if (response.statusCode == 200 && response.data['status'] == 'success') {
      // Get.back();
      DialogUtils.getsuccesssnack(response.data['msg']);
      logger.d('✅ Data submitted successfully: ${response.data['msg']}');
    } else {
      DialogUtils.getwarningsnack(response.data['msg']);
      logger.e('❌ Failed: ${response.statusCode} → ${response.data['msg']}');
    }
  }

  Future<void> updateCPPCompostCycleEndDate({
    // required String type,
    // required dynamic farmerId,
    required dynamic cycleId,
    required String endDate,
  }) async {
    // final String formattedDate =
    //     DateFormat('yyyy-MM-dd').format(DateTime.now());
    var response = await post(
      url: ApiEndPoints.updateCPPCompostCycleEndDate,
      params: {
        // 'farmerId': farmerId,
        // 'ccType': type,
        'id': '$cycleId',
        'endDate': endDate,
        'createIP': '-',
      },
      isCompanyId: false,
    );

    if (response.statusCode == 200 && response.data['status'] == 'success') {
      DialogUtils.getsuccesssnack(response.data['msg']);
      logger.d('✅ Data submitted successfully: ${response.data['msg']}');
    } else {
      DialogUtils.getwarningsnack(response.data['msg']);
      logger.e('❌ Failed: ${response.statusCode} → ${response.data['msg']}');
    }
  }

  ///*********WORKING CODE**************///
  // Future<void> addCPPCompostFollowupDetails({
  //   var ccHeaderId,
  //   required String remarks,
  //   required String followupDate,
  //   required File? imageFile,
  // }) async {
  //   String? imageName;

  //   if (imageFile != null) {
  //     // ✅ Get the file name with extension (e.g., "photo.jpg")
  //     imageName = imageFile.path.split('/').last;
  //   }
  //   // final String formattedDate =
  //   //     DateFormat('yyyy-MM-dd').format(DateTime.now());
  //   var response = await post(
  //     url: ApiEndPoints.addCPPCompostFollowupDetails,
  //     params: {
  //       'ccHeaderId': ccHeaderId,
  //       'followupDate': followupDate,
  //       'remarks': remarksController.text,
  //       'createIP': '-',
  //       'fileName': imageName,
  //     },
  //     isCompanyId: false,
  //   );

  //   if (response.statusCode == 200 && response.data['status'] == 'success') {
  //     DialogUtils.getsuccesssnack(response.data['msg']);
  //     logger.d('✅ Data submitted : ${response.data['msg']}');
  //   } else {
  //     DialogUtils.getwarningsnack(response.data['msg']);
  //     logger.e('❌ Failed: ${response.statusCode} → ${response.data['msg']}');
  //   }
  // }

  Future<void> addCPPCompostFollowupDetails({
    var ccHeaderId,
    required String remarks,
    required String followupDate,
    required File? imageFile,
  }) async {
    String? imageName;
    if (imageFile != null) {
      imageName = imageFile.path.split('/').last; // ✅ extract file name
    }

    // 🟢 Step 1: Send data to API
    var response = await post(
      url: ApiEndPoints.addCPPCompostFollowupDetails,
      params: {
        'ccHeaderId': ccHeaderId,
        'followupDate': followupDate,
        'remarks': remarksController.text,
        'createIP': '-',
        'fileName': imageName,
      },
      isCompanyId: false,
    );

    if (response.statusCode == 200 && response.data['status'] == 'success') {
      DialogUtils.getsuccesssnack(response.data['msg']);
      logger.d('✅ Data submitted successfully: ${response.data['msg']}');

      // 🟢 Step 2: Get the follow-up record ID from API response
      final int followupId = response.data['id'];
      logger.d('📦 Follow-up Record ID: $followupId');

      // 🟢 Step 3: Upload image to S3 if exists
      if (imageFile != null) {
        // extract month & year from selected followupDate
        final DateTime parsedDate = DateTime.parse(followupDate);

        final String s3BucketMonth =
            parsedDate.month.toString().padLeft(2, '0');
        final String s3BucketYear = parsedDate.year.toString();
        // final now = DateTime.now();
        // final String s3BucketMonth = now.month.toString().padLeft(2, '0');
        // final String s3BucketYear = now.year.toString();

        final String s3UploadPath =
            'Uploads/Attachments/cppcompost/followup/$s3BucketMonth$s3BucketYear/$followupId/$imageName';

        logger.i('🚀 Uploading image to: $s3UploadPath');

        await postS3(
          url: s3UploadPath,
          file: imageFile,
          isAudio: false,
        ).then((value) {
          if (value.statusCode == 200) {
            logger.i('✅ Image uploaded successfully to S3');
          } else {
            logger.e('❌ Failed to upload image to S3: ${value.statusCode}');
          }
        }).catchError((err) {
          logger.e('⚠️ Error uploading image to S3: $err');
        });
      }
    } else {
      DialogUtils.getwarningsnack(response.data['msg']);
      logger.e('❌ Failed: ${response.statusCode} → ${response.data['msg']}');
    }
  }

  // Future<void> addCPPCompostFollowupDetails({
  //   var ccHeaderId,
  //   required String remarks,
  //   required String followupDate,
  //   required File? imageFile,
  // }) async {
  //   String? imageName;

  //   if (imageFile != null) {
  //     // ✅ Extract image name with extension (e.g. "photo.jpg")
  //     imageName = imageFile.path.split('/').last;
  //   }

  //   // 🔹 Step 1: Submit main data
  //   var response = await post(
  //     url: ApiEndPoints.addCPPCompostFollowupDetails,
  //     params: {
  //       'ccHeaderId': ccHeaderId,
  //       'followupDate': followupDate, // "2025-11-20"
  //       'remarks': remarksController.text,
  //       'createIP': '-',
  //       'fileName': imageName,
  //     },
  //     isCompanyId: false,
  //   );

  //   // 🔹 Step 2: Handle response
  //   if (response.statusCode == 200 && response.data['status'] == 'success') {
  //     int recordId = response.data['id'];
  //     DialogUtils.getsuccesssnack(response.data['msg']);
  //     logger.d('✅ Data submitted successfully, ID: $recordId');

  //     // ✅ Build file path (e.g. "258/photo.jpg")
  //     String filePath = "$recordId/$imageName";

  //     // 🔹 Step 3: Send file path to same API
  //     var updateResponse = await post(
  //       url: ApiEndPoints.addCPPCompostFollowupDetails,
  //       params: {
  //         'ccHeaderId': ccHeaderId,
  //         'filePath': filePath, // ✅ send only file path
  //       },
  //       isCompanyId: false,
  //     );

  //     if (updateResponse.statusCode == 200 &&
  //         updateResponse.data['status'] == 'success') {
  //       logger.d('✅ File path updated successfully: $filePath');
  //     } else {
  //       logger.e('❌ Failed to update file path: ${updateResponse.data}');
  //     }
  //   } else {
  //     DialogUtils.getwarningsnack(response.data['msg']);
  //     logger.e('❌ Failed: ${response.statusCode} → ${response.data['msg']}');
  //   }
  // }

  Future<void> updateCPPCompostUsageData({
    var ccHeaderId,
    required String remarks,
    required String followupDate,
    dynamic farmBlockId,
    dynamic cropId,
  }) async {
    // final String formattedDate =
    //     DateFormat('yyyy-MM-dd').format(DateTime.now());
    var response = await post(
      url: ApiEndPoints.updateCPPCompostUsageData,
      params: {
        'id': ccHeaderId,
        'usedDate': followupDate,
        'remarks': remarksController.text,
        'farmBlockId': farmBlockId,
        'cropId': cropId,
        'createIP': '-',
      },
      isCompanyId: false,
    );

    if (response.statusCode == 200 && response.data['status'] == 'success') {
      DialogUtils.getsuccesssnack(response.data['msg']);
      logger.d('✅ Data submitted : ${response.data['msg']}');
    } else {
      DialogUtils.getwarningsnack(response.data['msg']);
      logger.e('❌ Failed: ${response.statusCode} → ${response.data['msg']}');
    }
  }

  // class CppController extends GetxController {
  /// List to store farm blocks
  var farmBlockList = <FarmBlock>[].obs;

  /// Selected farm block ID
  var selectedFarmBlockId = RxnInt();

  /// Fetch FarmBlockList API call
  Future<FarmListResponse> getFarmBlockList(dynamic farmerId) async {
    try {
      final response = await NetworkClient().get(
        id: farmerId,
        url: "/getFarmBlockList",
        isCompanyId: false,
        params: {},
      );

      if (response.statusCode == 200) {
        if (response.data['status'] == "success") {
          final farmListModel = FarmListModel.fromJson(response.data);

          // ✅ Update the observable list
          farmBlockList.assignAll(farmListModel.farmBlock ?? []);

          return FarmListResponse(
            isSuccess: true,
            message: "Data fetched successfully".tr,
            data: farmListModel,
          );
        } else {
          log(response.data['msg'].toString(), name: "Status");
          DialogUtils.getwarningsnack(response.data['msg'].toString());
          return FarmListResponse(
            isSuccess: false,
            message: response.data['msg'].toString(),
          );
        }
      } else {
        throw Exception("Something went wrong!!!".tr);
      }
    } on SocketException {
      throw ("No Internet Connection".tr);
    } catch (e) {
      rethrow;
    }
  }

// Future<PlantationCropModel> getCropsForFarmer(dynamic farmerId) async {
//   final response = await NetworkClient().post(
//     url: "/getCropForFarmer",
//     params: {'farmerId': farmerId},
//     isCompanyId: false,
//   );

//   if (response.statusCode == 200) {
//     return PlantationCropModel.fromJson(response.data);
//   } else {
//     throw Exception("Failed to fetch crops for farmer");
//   }
// }

  var cropsForFarmer = <Map<String, dynamic>>[].obs; // store cropId + cropName

  Future<void> getCropsForFarmer(dynamic farmerId) async {
    final response = await NetworkClient().post(
      url: "/getCropForFarmer",
      params: {'farmerId': farmerId},
      isCompanyId: false,
    );

    if (response.statusCode == 200 && response.data['status'] == "success") {
      cropsForFarmer.assignAll(
        List<Map<String, dynamic>>.from(response.data['crop']),
      );
    } else {
      cropsForFarmer.clear();
      throw Exception("Failed to fetch crops for farmer");
    }
  }

  //   Future<void> getFarmersCrops() async {
  //   bool hasInternet = await Utils.hasInternetConnection();
  //   if (hasInternet) {
  //     var resp = await FarmerServices().getCropsForFarmer();
  //     if (resp != null) {
  //       farmersCropList.assign(resp);
  //     }
  //   } else {
  //     if (storedDataForOfflineAdvisory.isNotEmpty &&
  //         storedDataForOfflineAdvisory[0]['crop'] != null) {
  //       farmersCropList.assign(
  //           PlantationCropModel.fromJson(storedDataForOfflineAdvisory[0]));
  //     } else {
  //       await retrieveOfflineAdvisoryData(
  //           Get.find<DashboardController>().farmerId.toString());
  //       storedDataForOfflineAdvisory.isNotEmpty &&
  //               storedDataForOfflineAdvisory[0]['crop'] != null
  //           ? farmersCropList.assign(
  //               PlantationCropModel.fromJson(storedDataForOfflineAdvisory[0]))
  //           : logger.d(
  //               '$storedDataForOfflineAdvisory No offline data found for farmers crops.');
  //     }
  //   }
  // }

// }

  // Future<FarmListResponse> getFarmBlockList(dynamic farmerId) async {
  //   try {
  //     final response = await NetworkClient().get(
  //         id: farmerId,
  //         url: "/getFarmBlockList",
  //         isCompanyId: false,
  //         params: {});
  //     if (response.statusCode == 200) {
  //       if (response.data['status'] == "success") {
  //         final farmListModel = FarmListModel.fromJson(response.data);
  //         return FarmListResponse(
  //           isSuccess: true,
  //           message: "Data fetched successfully".tr,
  //           data: farmListModel,
  //         );
  //       } else {
  //         log(response.data['msg'].toString(), name: "Status");
  //         DialogUtils.getwarningsnack(response.data['msg'].toString());
  //         return FarmListResponse(
  //           isSuccess: false,
  //           message: response.data['msg'].toString(),
  //         );
  //       }
  //     } else {
  //       throw Exception("Something went wrong!!!".tr);
  //     }
  //   } on SocketException {
  //     throw ("No Internet Connection".tr);
  //   } catch (e) {
  //     rethrow;
  //   }
  // }

  // Future<void> updateCPPCompostUsageData(
  //     var farmBlockId, plantationDate, cropId) async {
  //   var queryParams = ({
  //     "farmBlockId": farmBlockId,
  //     // "cropVarietyId": cropVarietyId,
  //     // "noOfPlants": noOfPlants,
  //     // "plantationArea": plantationArea,
  //     "createIP": '-',
  //     // "createBy": _controller.userId,
  //     "usedDate": plantationDate,
  //     "cropId": cropId
  //   });
  //   try {
  //     // log(queryParams.toString(), name: "query");
  //     final response = await NetworkClient().post(
  //         url: "/updateCPPCompostUsageData",
  //         params: queryParams,
  //         isCompanyId: false);
  //     if (response.statusCode == 200) {
  //       if (response.data['status'] == "success") {
  //         Get.back();
  //         log(response.data['msg'].toString(), name: "Status");
  //         Fluttertoast.showToast(
  //           msg: response.data['msg'].toString(),
  //         );
  //       } else {
  //         Fluttertoast.showToast(
  //           msg: response.data['msg'].toString(),
  //         );
  //       }
  //     }
  //   } catch (e) {
  //     log(e.toString());
  //     Fluttertoast.showToast(msg: e.toString());
  //   }
  // }
}
