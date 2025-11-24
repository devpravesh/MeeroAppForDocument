import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:meerolink/DigiLocker/digilocker_webviewpage.dart';
import 'package:meerolink/FarmerSignUp/Model/aadhardetailsModel.dart';
import 'package:meerolink/FarmerSignUp/controller/controller.dart';
import 'package:meerolink/FarmerSignUp/registrationform.dart';
import 'package:meerolink/Utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/network_service/network_client.dart';

class DigilockerController extends NetworkClient {
  String? clientId;
  String? mobileNo;
  void initializeDigilocker({required String mobileNo, pageName}) async {
    await Dio()
        .post(
      MLconst.apiUrl == "https://devapi.meerolink.com"
          ? MLconst.digilockerUrlDev
          : MLconst.digilockerUrlLive,
      // MLconst.digilockerUrlLive,
      data: {
        "data": {
          "signup_flow": true,
          "logo_url": "https://www.meerolabs.com/img/logo-black.svg",
          "skip_main_screen": false
        }
      },
      options: Options(
        headers: {
          "Authorization":
              // "Bearer ${MLconst.digilockerToken}",
              "Bearer ${MLconst.apiUrl == "https://devapi.meerolink.com" ? MLconst.digilockerSandBoxToken : MLconst.digilockerToken}",
          "Content-Type": "application/json",
        },
      ),
      queryParameters: {},
    )
        .then((value) {
      logger.d(value.data);
      if (value.statusCode == 200) {
        // Handle successful response
        logger.d("DigiLocker initialized successfully");
        clientId = value.data['data']['client_id'];
        Get.to(
          DigilockerWebViewScreen(url: value.data['data']['url']),
          transition: Transition.rightToLeft,
        )?.then((value) {
          getAadharDetailsDigiLocker(clientId, mobileNo, pageName: pageName);
          logger.d("DigiLocker WebView closed");
        });
      } else {
        // Handle error response
        logger.d("Failed to initialize DigiLocker: ${value.statusCode}");
      }
    }).catchError((error) {
      logger.d("Error initializing DigiLocker: $error");
    });
  }

  RxBool isAPILoading = false.obs;
  Future<void> getAadharDetailsDigiLocker(String? clientId, String mobileNo,
      {companyId, pageName}) async {
    RegisterController rcontroller = Get.put(RegisterController());
    isAPILoading(true);
    try {
      if (clientId == null || clientId.isEmpty) {
        logger.d("Client ID is empty");
        Fluttertoast.showToast(msg: "Client ID Not Found");
        return;
      }
      final response = await get(
        url: ApiEndPoints.getAadharDetailsDigiLocker,
        isCompanyId: false,
        params: {
          "clientId": clientId,
          "mobileNo": mobileNo,
          "companyId": signupQuery['ref'] ?? "",
          "lang": rcontroller.lang
        },
      );
      logger.d(response.data);
      if (response.statusCode == 200) {
        if (response.data['status'] != "success") {
          Fluttertoast.showToast(msg: response.data['msg']);
          return;
        }

        rcontroller.detailsfromAadhar
            .assign(AadharDetailsModel.fromJson(response.data));

        if (pageName != null && pageName is Widget) {
          Get.to(() => pageName);
        } else {
          Get.to(() => const RegistrationForm());
        }
      } else {
        logger.d("Failed to fetch Aadhaar details: ${response.statusCode}");
      }
    } catch (error) {
      Fluttertoast.showToast(msg: error.toString());
      logger.d("Error fetching Aadhaar details: $error");
    } finally {
      isAPILoading(false);
    }
  }
}
