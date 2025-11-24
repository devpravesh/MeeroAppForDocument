import 'dart:async';
import 'dart:developer';

import 'package:meerolink/login/Views/verifyotp.dart';
import 'package:meerolink/login/controller/logincontroller.dart';
import 'package:meerolink/login/services/loginservices.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../FarmerSignUp/getmobilenumber.dart';
import '../../utils/Widget/button.dart';
import '../../utils/colors.dart';

class LoginPage extends StatefulWidget {
  final bool isEnglishFarmer;
  const LoginPage({super.key, required this.isEnglishFarmer});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  var controller = Get.put(LoginController());

  @override
  void initState() {
    controller.onInit();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    if (_isTimerInitialized) {
      _timer.cancel();
      errorController!.close();
    }
  }

  RxBool connectus = true.obs;
  _modalBottomsheet(BuildContext context) {
    return showModalBottomSheet(
      backgroundColor: const Color.fromRGBO(32, 42, 91, 1),
      shape: RoundedRectangleBorder(
        // <-- SEE HERE
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(Get.width * 0.46),
          topRight: Radius.circular(Get.width * 0.46),
        ),
      ),
      isScrollControlled: true,
      context: context,
      isDismissible: false,
      enableDrag: false,
      builder: (BuildContext context) {
        return Obx(() => Container(
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(Get.width * 0.40),
                    topRight: Radius.circular(Get.width * 0.40),
                  ),
                  gradient: const RadialGradient(
                    colors: [
                      Color.fromRGBO(46, 84, 164, 1),
                      Color.fromRGBO(32, 42, 91, 1),
                    ],
                    radius: 1,
                  )),
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom),
              child: SizedBox(
                height: 300,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: IconButton(
                                onPressed: () {
                                  _timer.cancel();
                                  errorController!.close();
                                  Get.back();
                                },
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                )),
                          )),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 25),
                        child: Text(
                          "${"Enter the four-digit code which we have sent to your mobile number".tr} ${Get.find<LoginController>().userMobile.value}",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14),
                        ),
                      ),

                      const SizedBox(
                        height: 10,
                      ),
                      VerifyOTP(mobilenumber: textEditingController.text),
                      const SizedBox(
                        height: 10,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          RichText(
                              text: TextSpan(
                                  text: "Did not receive OTP? ".tr,
                                  style: const TextStyle(color: Colors.white),
                                  children: [
                                TextSpan(
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        if (!isLoading.value) {
                                          LoginServices()
                                              .sendOTP(
                                                  mobilenumber:
                                                      textEditingController.text
                                                          .trim())
                                              .then((value) {
                                            if (value.toString() == "success") {
                                              errorController =
                                                  StreamController();
                                              startTimer();

                                              Fluttertoast.showToast(
                                                  msg: "OTP Resend".tr);
                                            }
                                          });
                                        }
                                      },
                                    text: "Resend".tr,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,

                                      // Color.fromRGBO(55, 83, 159, 1)
                                      // isLoading.value
                                      //     ? Colors.grey
                                      //     : MLColors.blue
                                    )),
                              ])),
                          if (_start.value != 0)
                            Text("${_start.value.toString()} ${'sec'.tr}",
                                style: const TextStyle(color: Colors.white))
                        ],
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      // MLButton(
                      //   text: "SUBMIT",
                      //   onTap: () {},
                      // ),
                      const SizedBox(
                        height: 20,
                      )
                    ],
                  ),
                ),
              ),
            ));
      },
    );
  }

  TextEditingController textEditingController = TextEditingController();
  bool _isTimerInitialized = false;

  StreamController? errorController;
  late Timer _timer;
  RxInt _start = 30.obs;
  RxBool isLoading = true.obs;
  Color buttonColor = MLColors.inactiveGreenColor;

  void startTimer() {
    isLoading(true);
    _isTimerInitialized = true;
    _start.value = 30;
    const oneSec = Duration(seconds: 1);
    _timer = Timer.periodic(
      oneSec,
      (Timer timer) {
        if (_start.value == 0) {
          setState(() {
            timer.cancel();
            isLoading(false);
          });
        } else {
          setState(() {
            _start--;
          });
        }
      },
    );
  }

  final _formkey = GlobalKey<FormState>();

  bool isNumeric(String s) {
    if (s == null) {
      return false;
    }
    return double.tryParse(s) !=
        null; // Check if the string can be parsed as a double
  }

  RxInt _maxLength = 10.obs;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Form(
        key: _formkey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Hero(
                tag: "farmerimg",
                child: SizedBox(
                  height: Get.height * .5,
                  width: Get.width,
                  child: Image.asset(
                    // controller.lang == 'en'
                    widget.isEnglishFarmer
                        ? MLconst.farmerImage
                        : MLconst.farmerHindiImage,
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
                        "Let's start with your Login Id".tr,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Visibility(
                        visible: textEditingController.text.isEmpty
                            ? true
                            : isNumeric(textEditingController.text),
                        child: SizedBox(
                          width: 60,
                          height: 50,
                          child: TextFormField(
                              textAlign: TextAlign.center,
                              readOnly: true,
                              decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.all(8),
                                  focusedBorder: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.all(Radius.circular(10)),
                                      borderSide: BorderSide(color: Colors.black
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
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(10)),
                                    borderSide: BorderSide(color: Colors.black
                                        // MLColors.blue
                                        ),
                                  ),
                                  hintStyle: TextStyle(
                                      color: Colors.black,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold))),
                        ),
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      SizedBox(
                        width: Get.width * 0.7,
                        // height: 50,
                        child: TextFormField(
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[@a-zA-Z0-9]')),
                            ],
                            onChanged: (value) {
                              setState(() {
                                if (value.isEmpty) {
                                  buttonColor = MLColors.inactiveGreenColor;
                                } else {
                                  buttonColor = MLColors.activeGreenColor;
                                }
                              });
                              _maxLength.value =
                                  value.toLowerCase().startsWith('ml')
                                      ? 17
                                      : 10;
                            },
                            cursorColor: MLColors.black,
                            maxLength: _maxLength.value,
                            controller: textEditingController,

                            // keyboardType: TextInputType.number,

                            validator: (value) {
                              if (value!.isEmpty) {
                                return "Please enter mobile number / Login Id"
                                    .tr;
                              }
                              return null;
                            },
                            style: const TextStyle(
                                color: MLColors.black,
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                            decoration: InputDecoration(
                                suffixIcon: textEditingController.text.isEmpty
                                    ? null
                                    : GestureDetector(
                                        onTap: () {
                                          textEditingController.clear();
                                          setState(() {
                                            buttonColor =
                                                MLColors.inactiveGreenColor;
                                          });
                                        },
                                        child: Container(
                                          margin: const EdgeInsets.all(10),
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: MLColors.greyColor,
                                          ),
                                          child: const Icon(
                                            Icons.clear,
                                            size: 15,
                                            color: MLColors.blue,
                                          ),
                                        ),
                                      ),
                                contentPadding: const EdgeInsets.all(8),
                                counterText: "",
                                focusedBorder: const OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(10)),
                                    borderSide:
                                        BorderSide(color: MLColors.black)),
                                focusColor: MLColors.black,
                                enabledBorder: const OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(10)),
                                  borderSide: BorderSide(color: MLColors.black),
                                ),
                                border: const OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(10))),
                                labelText: "Mobile Number / Login Id".tr,
                                labelStyle:
                                    const TextStyle(color: MLColors.black),
                                floatingLabelStyle:
                                    const TextStyle(color: MLColors.black)
                                // hintText: "Enter your mobile number",

                                )),
                      ),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                        vertical: 8, horizontal: Get.width * 0.1),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text("New User?".tr),
                        const SizedBox(
                          width: 10,
                        ),
                        InkWell(
                          onTap: () {
                            // Get.toNamed(Routes.register);
                            Get.to(() => GetMobileNumberForRegistration(
                                  isEng: widget.isEnglishFarmer ? true : false,
                                ));
                            // Get.toNamed(Routes.aadharsignupPage);
                          },
                          child: Text(
                            "Register".tr,
                            style: const TextStyle(
                                color: MLColors.blue,
                                decoration: TextDecoration.underline),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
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
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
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
                        // const SizedBox(
                        //   height: 20,
                        // ),
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(
                height: 20,
              ),
              MLButton(
                color: buttonColor,
                onTap: buttonColor == MLColors.inactiveGreenColor
                    ? null
                    : () {
                        if (kDebugMode) {
                          log("Debug Mode", name: "Debug");
                          if (_formkey.currentState!.validate()) {
                            _formkey.currentState!.save();
                            errorController = StreamController();
                            startTimer();
                            _modalBottomsheet(context);
                          }
                        } else {
                          if (_formkey.currentState!.validate()) {
                            _formkey.currentState!.save();
                            LoginServices()
                                .sendOTP(
                                    mobilenumber:
                                        textEditingController.text.trim())
                                .then((value) {
                              if (value.toString() == "success") {
                                if (mounted) {
                                  errorController = StreamController();
                                  startTimer();
                                }
                                _modalBottomsheet(context);
                              }
                            });
                          }
                        }
                      },
                text: "PROCEED".tr,
              ),
              const SizedBox(
                height: 50,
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
              const SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "BlockChain Powered - MSR".tr,
                    style: const TextStyle(color: Colors.black),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _launchUrl() async {
    if (!await launchUrl(
        Uri.parse("https://meerolabs.com/privacy-policy.html"))) {
      throw Exception('Could not launch ');
    }
  }
}
