import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

import 'colors.dart';

class MLconst {
  static final String digilockerToken =
      "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJmcmVzaCI6ZmFsc2UsImlhdCI6MTY4OTMyNTk2NSwianRpIjoiNmIxOGJiYWEtNjdmZC00MmE0LTlmOWUtZmE3YWE3ZmFlNmFmIiwidHlwZSI6ImFjY2VzcyIsImlkZW50aXR5IjoiZGV2Lm1lZXJvbGFic0BzdXJlcGFzcy5pbyIsIm5iZiI6MTY4OTMyNTk2NSwiZXhwIjoyMDA0Njg1OTY1LCJ1c2VyX2NsYWltcyI6eyJzY29wZXMiOlsid2FsbGV0Il19fQ.XMgxA4mI1Syz-MPbqgj9bc3eu8aCOkvYQSQESS14OYA";
  static final String digilockerSandBoxToken =
      "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJmcmVzaCI6ZmFsc2UsImlhdCI6MTc1Mzg1NTgyOSwianRpIjoiNDUxY2EzNWMtOTQyNC00NjllLTljODctNzI5NzViYWVmZjk4IiwidHlwZSI6ImFjY2VzcyIsImlkZW50aXR5IjoiZGV2LnVzZXJuYW1lXzJ6eDJ4dDJkdGw4bjM0anllNHc3OHR2M3JqckBzdXJlcGFzcy5pbyIsIm5iZiI6MTc1Mzg1NTgyOSwiZXhwIjoxNzU2NDQ3ODI5LCJlbWFpbCI6InVzZXJuYW1lXzJ6eDJ4dDJkdGw4bjM0anllNHc3OHR2M3JqckBzdXJlcGFzcy5pbyIsInRlbmFudF9pZCI6Im1haW4iLCJ1c2VyX2NsYWltcyI6eyJzY29wZXMiOlsidXNlciJdfX0.x6hJT8kN0OiW17fut3gbTvOXu9I8pZ_CZjMls5YThqQ";
  static final String digilockerUrlDev =
      "https://sandbox.surepass.app/api/v1/digilocker/initialize";
  static final String digilockerUrlLive =
      "https://kyc-api.surepass.app/api/v1/digilocker/initialize";
  static const contactUsImage = "assets/images/contact_us.png";
  static const addPerson = "assets/icons/add-user.png";

  static final String crophealthsimplifiedScale =
      "https://spectralimaging.s3.ap-south-1.amazonaws.com/temp/images/crophealthsimplified.jpg";
  static final String crophealthScale =
      "https://spectralimaging.s3.ap-south-1.amazonaws.com/temp/images/crophealth.jpg";
  static final String cropVitalityScale =
      "https://spectralimaging.s3.ap-south-1.amazonaws.com/temp/images/cropvitality.jpg";

  static const onBoardingImage1 = "assets/images/onboarding_image1.png";
  static const onBoardingImage2 = "assets/images/onboarding_image2.png";
  static const onBoardingImage3 = "assets/images/onboarding_image3.png";

  static const farmerImage = "assets/images/farmer_english.png";
  static const farmerHindiImage = "assets/images/farmer_hindi.png";
  static const farmerEnglishImage = "assets/images/new_farmer.png";
  static const websiteEnquiries = "assets/images/ask.png";
  static const meeTAGIcon = "assets/icons/meeTAGIcon.png";
  static const companyname = "Meero Digital Labs Private Limited";
  static const clogo = "assets/images/meerolinklogo.png";
  static const noInternet = "assets/images/No-connection.png";
  // static const apiUrl = "https://stagingapi.meerolink.com";
  static const apiUrl = "https://devapi.meerolink.com";
  // static const apiUrl = "https://api.meerolink.com";
  static const chaturl = 'http://13.234.44.1:8000/chat/query';
  static const apiToken = "api_token";
  static const userId = "userId";
  static const userName = "userName";
  static const gatewayID = "gatewayId";
  static const invalidToken = "INVALIDTOKEN";
  static const salutation = "salutation";
  static const firstName = "firstName";
  static const lastName = "lastName";
  static const role = "role";
  static const companyId = "companyId";
  static const farmerId = "farmerId";
  static const moistureSensorsGateways = "moistureSensorsGateways";
  static const errorMessage = '';
  static const language = 'language';
  // ignore: constant_identifier_names
// ! New URL Of AWS Video Upload just change meerosure to meerosuredev after live
  // https://ukwyb92768.execute-api.ap-south-1.amazonaws.com/Live/meerolinkdev/Uploads/Attachments/masters.farmblock.video/{farmblockid}/{filename}
  static const farmblockVideo_S3_URL =
      "https://ukwyb92768.execute-api.ap-south-1.amazonaws.com/Live/${apiUrl == "https://devapi.meerolink.com" ? "meerosuredev" : "meerosure"}/Uploads/Attachments/masters.farmblock.video";
  static const cropLevelUrl =
      "https://ukwyb92768.execute-api.ap-south-1.amazonaws.com/Live/${apiUrl == "https://devapi.meerolink.com" ? "meerosuredev" : "meerosure"}/Uploads/Attachments/masters.crop.video";

  static const api_key_s3 = 'vvpN3hWjOK5XcW1LEsf355qMx4e2A2LV4ySxr0EQ';

  static const base_S3_URL =
      "https://ukwyb92768.execute-api.ap-south-1.amazonaws.com/Live/${apiUrl == "https://devapi.meerolink.com" ? "meerolinkdev" : "meerolink"}/";
}

/// All Constatnt Varibles
///
///
// var SignupQuery;

/// this must be signupQuery = { "mobile": 9898989898, "ref": "0" }; in this formate
Map<dynamic, dynamic>? _name;

// Getter method for _name
Map<dynamic, dynamic> get signupQuery {
  return _name ?? {};
}

// Setter method for _name
set signupQuery(Map<dynamic, dynamic> newName) {
  _name = newName;
}

const formlabelfontweight = FontWeight.w100;

//  this is for showing the field is required or not
const redstar = Text(
  "*",
  style: TextStyle(color: Colors.red, fontSize: 20),
);

//  this is for log the value
var logger = Logger();

// custom AppBarƒ
AppBar customAppBar(title,
        {List<Widget>? action,
        bool isNote = false,
        bool isMandiAppBar = false}) =>
    AppBar(
      iconTheme: const IconThemeData(color: Colors.white),
      backgroundColor: MLColors.newAppBarColor,
      //Color(0xff2050ac),
      centerTitle: true,
      title: Text(
        title,
        style: const TextStyle(color: Colors.white),
      ),
      actions: action,
      bottom: isMandiAppBar
          ? PreferredSize(
              preferredSize: Size(Get.width, Get.height * 0.05),
              child: Container(
                  color: const Color.fromARGB(255, 245, 235, 202),
                  width: Get.width,
                  child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 2, horizontal: 5),
                      child: Text(
                        "mandiDisclaimer".tr,
                        style: const TextStyle(
                            color: Colors.red, fontWeight: FontWeight.bold),
                      ))))
          : isNote
              ? PreferredSize(
                  preferredSize: Size(Get.width, Get.height * 0.05),
                  child: Container(
                      color: const Color.fromARGB(255, 245, 235, 202),
                      width: Get.width,
                      child: Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 2, horizontal: 5),
                          child: Text(
                            "FormNote".tr,
                            style: const TextStyle(
                                color: Colors.red, fontWeight: FontWeight.bold),
                          ))))
              : null,
    );

OutlineInputBorder greenOutlineinputborder() => OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: Colors.green),
    );

OutlineInputBorder blueOutlineinputborder() => OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: MLColors.newAppBarColor),
    );
List<FarmerStatus> farmerstatus = [
  FarmerStatus("Pending for FPO Approval".tr, 1),
  FarmerStatus("Pending for Admin Approval".tr, 2),
  FarmerStatus("Approved".tr, 3),
  FarmerStatus("Rejected".tr, -1)
];

class FarmerStatus {
  final String status;
  final int statusId;

  FarmerStatus(this.status, this.statusId);
}

Divider customDivider() => const Divider(
      thickness: 0.5,
      color: kSecondaryColor,
      endIndent: 20,
      indent: 20,
    );
