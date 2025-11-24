// ignore_for_file: must_be_immutable

import 'dart:async';

import 'package:meerolink/DigiLocker/digilocker_controller.dart';
import 'package:meerolink/FarmerSignUp/Services/services.dart';
import 'package:meerolink/FarmerSignUp/controller/controller.dart';
import 'package:meerolink/FarmerSignUp/registrationformwithoutaadhardetail.dart';
import 'package:meerolink/login/controller/logincontroller.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../utils/Widget/button.dart';
import '../../utils/colors.dart';
import '../utils/Widget/tooltipwidget.dart';

class GetMobileNumberForRegistration extends StatefulWidget {
  bool isEng;
  GetMobileNumberForRegistration({super.key, required this.isEng});

  @override
  State<GetMobileNumberForRegistration> createState() =>
      _GetMobileNumberForRegistrationState();
}

class _GetMobileNumberForRegistrationState
    extends State<GetMobileNumberForRegistration> {
  RxBool isAPILoading = false.obs;
  RxBool connectus = true.obs;

  TextEditingController textEditingController = TextEditingController();
  TextEditingController otpController = TextEditingController();
  DigilockerController digilockerController = Get.put(DigilockerController());

  final _formkey = GlobalKey<FormState>();
  var controller = Get.find<LoginController>();
  @override
  void initState() {
    textEditingController.text = signupQuery['mobile'] ?? '';
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    print(signupQuery['mobile'] ?? '');
    return Scaffold(
        backgroundColor: Colors.white,
        // appBar: AppBar(),
        body: Obx(
          () => Stack(children: [
            Form(
              key: _formkey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Hero(
                      tag: "farmerimg",
                      child: SizedBox(
                        height: Get.height * .5,
                        width: Get.width,
                        child: Image.asset(
                          widget.isEng
                              ? MLconst.farmerImage
                              : MLconst.farmerHindiImage,
                          //  MLconst.farmerImage,
                          fit: BoxFit.fill,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                    ),

                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 25),
                          child: Align(
                            heightFactor: 2,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Let's start with your mobile number.".tr,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 60,
                                height: 50,
                                child: TextFormField(
                                    textAlign: TextAlign.center,
                                    readOnly: true,
                                    decoration: const InputDecoration(
                                        contentPadding: EdgeInsets.all(8),
                                        focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.all(
                                                Radius.circular(10)),
                                            borderSide:
                                                BorderSide(color: MLColors.blue
                                                    //MLColors.green
                                                    )),
                                        focusColor: Colors.black,
                                        // MLColors.black,
                                        floatingLabelBehavior:
                                            FloatingLabelBehavior.never,
                                        border: OutlineInputBorder(
                                            borderRadius: BorderRadius.all(
                                                Radius.circular(10))),
                                        hintText: "+91",
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(10)),
                                          borderSide:
                                              BorderSide(color: MLColors.blue
                                                  // MLColors.blue
                                                  ),
                                        ),
                                        hintStyle: TextStyle(
                                            color: Colors.black,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold))),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              Flexible(
                                // width: Get.width * 0.9,
                                // height: 50,
                                child: TextFormField(
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                          RegExp(r'^[0-9]+$')),
                                    ],
                                    onChanged: (value) {
                                      setState(() {});
                                    },
                                    cursorColor: MLColors.green,
                                    maxLength: 10,
                                    controller: textEditingController,
                                    keyboardType: TextInputType.phone,
                                    validator: (value) {
                                      if (value!.isEmpty) {
                                        return "Please enter mobile No".tr;
                                      } else if (value.length < 10) {
                                        return "Please enter valid mobile no."
                                            .tr;
                                      } else if (!RegExp(r'^\d{10}$')
                                          .hasMatch(value)) {
                                        return "Please enter valid mobile no."
                                            .tr;
                                      }
                                      return null;
                                    },
                                    style: const TextStyle(
                                        color: MLColors.black,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                    decoration: InputDecoration(
                                      suffixIcon: toolTipsForNumber,
                                      contentPadding: const EdgeInsets.all(8),
                                      counterText: "",
                                      focusedBorder: const OutlineInputBorder(
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(10)),
                                          borderSide: BorderSide(
                                              color: MLColors.green)),
                                      focusColor: MLColors.green,
                                      enabledBorder: const OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(10)),
                                        borderSide:
                                            BorderSide(color: MLColors.blue),
                                      ),
                                      border: const OutlineInputBorder(
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(10))),
                                      hintText: "Enter your mobile no.".tr,
                                    )),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                        onPressed: () {
                          if (Get.previousRoute == Routes.login) {
                            Get.back();
                          } else {
                            Get.offNamedUntil(Routes.login, (route) => false);
                          }
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: MLColors.green,
                        ),
                        child: Text(
                          "Already registered ?".tr,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        )),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Hero(
                          tag: "logo",
                          child: SizedBox(
                              height: Get.height * 0.06,
                              width: Get.width * 0.25,
                              child: Image.asset(
                                MLconst.clogo,
                              )),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text.rich(TextSpan(children: [
                              WidgetSpan(
                                  child: Padding(
                                padding: const EdgeInsets.only(right: 5),
                                child: Image.asset(
                                  "assets/images/shield.png",
                                  scale: 8,
                                ),
                              )),
                              TextSpan(
                                  // style: TextStyle(fontSize: 12),
                                  text: "Meero Digital Labs Private Limited".tr,
                                  style: const TextStyle(
                                      color: MLColors.black,
                                      fontWeight: FontWeight.w700)),
                            ])),
                            Text("Protects Your Data".tr,
                                style: const TextStyle(
                                    color: MLColors.black,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(
                              height: 20,
                            ),
                          ],
                        )
                      ],
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Obx(
                      () => digilockerController.isAPILoading.value
                          ? CircularProgressIndicator()
                          : MLButton(
                              onTap: () async {
                                if (_formkey.currentState!.validate()) {
                                  _formkey.currentState!.save();
                                  isAPILoading(true);

                                  // _controller.mobileno(textEditingController.text);
                                  signupQuery = {
                                    "mobile": textEditingController.text,
                                    "ref": "0"
                                  };
                                  // if (kDebugMode) {
                                  //   Get.toNamed(Routes.register);
                                  //   isAPILoading(false);
                                  // } else {
                                  RegistrationServices()
                                      .verifyMobileNumber(
                                          textEditingController.text)
                                      .then((value) {
                                    if (value != "success") {
                                      DialogUtils.getwarningsnack(value);
                                    } else {
                                      showModalBottomSheet(
                                        // ignore: use_build_context_synchronously
                                        context: context,
                                        shape: const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(20)),
                                        ),
                                        builder: (context) {
                                          return Padding(
                                            padding: const EdgeInsets.all(20.0),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        MLColors.green,
                                                    minimumSize:
                                                        const Size.fromHeight(
                                                            50),
                                                  ),
                                                  onPressed: () {
                                                    Navigator.pop(context);
                                                    digilockerController
                                                        .initializeDigilocker(
                                                            mobileNo:
                                                                textEditingController
                                                                    .text);
                                                  },
                                                  child: Text(
                                                    "Continue With Aaadhaar".tr,
                                                    style: const TextStyle(
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                                const SizedBox(height: 16),
                                                ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        MLColors.blue,
                                                    minimumSize:
                                                        const Size.fromHeight(
                                                            50),
                                                  ),
                                                  onPressed: () {
                                                    Navigator.pop(context);
                                                    Get.put(
                                                        RegisterController());
                                                    Get.to(() =>
                                                        const RegistrationFormWithoutAadharDetails(
                                                          aadhaarisRequired:
                                                              false,
                                                        ));
                                                  },
                                                  child: Text(
                                                    "Continue Without Aaadhaar"
                                                        .tr,
                                                    style: const TextStyle(
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      );

                                      // Get.toNamed(Routes.register);
                                    }
                                    isAPILoading(false);
                                  });
                                }
                                // }
                              },
                              text: "Proceed".tr,
                            ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),

                    const SizedBox(
                      height: 20,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Read Our ".tr,
                          style: const TextStyle(color: Colors.black),
                        ),
                        InkWell(
                          onTap: () => _launchUrl(),
                          child: Text(
                            "Privacy Policy".tr,
                            style: const TextStyle(
                                color: MLColors.blue,
                                decoration: TextDecoration.underline),
                          ),
                        ),
                        if (Get.locale?.languageCode != "en")
                          Text(
                            "view".tr,
                            style: const TextStyle(color: Colors.black),
                          ),
                      ],
                    ),
                    //       ],
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),
            if (isAPILoading.value) const LoadingBackgroungBox()
          ]),
        ));
  }

  Future<void> _launchUrl() async {
    if (!await launchUrl(
        Uri.parse("https://meerolabs.com/privacy-policy.html"))) {
      throw Exception('Could not launch ');
    }
  }
}
