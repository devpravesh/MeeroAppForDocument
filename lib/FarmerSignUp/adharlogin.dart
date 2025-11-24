// import 'dart:async';
// import 'dart:developer';

// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:meerolink/FPO/widgets/formtextfield.dart';
// import 'package:meerolink/FarmerSignUp/controller/controller.dart';
// import 'package:meerolink/FarmerSignUp/registrationform.dart';
// import 'package:meerolink/FarmerSignUp/registrationformwithoutaadhardetail.dart';
// import 'package:meerolink/utils/Widget/dialog_utils.dart';
// import 'package:meerolink/utils/Widget/loading.dart';
// import 'package:meerolink/utils/constants.dart';
// import 'package:meerolink/utils/routes.dart';
// import 'package:url_launcher/url_launcher.dart';

// import '../../utils/Widget/button.dart';
// import '../../utils/colors.dart';
// import '../utils/Widget/tooltipwidget.dart';
// import 'Services/services.dart';

// class AadharSignUpPage extends StatefulWidget {
//   const AadharSignUpPage({super.key});

//   @override
//   State<AadharSignUpPage> createState() => _AadharSignUpPageState();
// }

// class _AadharSignUpPageState extends State<AadharSignUpPage> {
//   bool _isTimerInitialized = false;
//   @override
//   void dispose() {
//     super.dispose();
//     if (_isTimerInitialized) {
//       _timer.cancel();
//       errorController!.close();
//     }
//   }

//   RxBool isAPILoading = false.obs;
//   RxBool connectus = true.obs;

//   TextEditingController textEditingController = TextEditingController();
//   TextEditingController otpController = TextEditingController();
//   final RegisterController _controller = Get.find<RegisterController>();
//   StreamController? errorController;
//   late Timer _timer;
//   RxInt _start = 30.obs;
//   RxBool isLoading = true.obs;

//   void startTimer() {
//     isLoading(true);
//     _isTimerInitialized = true;
//     _start.value = 30;
//     const oneSec = Duration(seconds: 1);
//     _timer = Timer.periodic(
//       oneSec,
//       (Timer timer) {
//         if (_start.value == 0) {
//           setState(() {
//             timer.cancel();
//             isLoading(false);
//           });
//         } else {
//           setState(() {
//             _start--;
//           });
//         }
//       },
//     );
//   }

//   final _formkey = GlobalKey<FormState>();
//   final _otpformkey = GlobalKey<FormState>();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         // appBar: AppBar(),
//         body: Obx(
//       () => Stack(children: [
//         Form(
//           key: _formkey,
//           child: Center(
//             child: SingleChildScrollView(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.spaceAround,
//                 children: [
//                   Hero(
//                     tag: "logo",
//                     child: SizedBox(
//                         height: Get.height * 0.15,
//                         child: Image.asset(
//                           MLconst.clogo,
//                         )),
//                   ),
//                   Column(
//                     children: [
//                       Padding(
//                         padding: const EdgeInsets.only(left: 25),
//                         child: Align(
//                           heightFactor: 2,
//                           alignment: Alignment.centerLeft,
//                           child: Text(
//                             "Let's start with your Aadhaar No.".tr,
//                             style: const TextStyle(fontWeight: FontWeight.bold),
//                           ),
//                         ),
//                       ),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           SizedBox(
//                             width: Get.width * 0.9,
//                             // height: 50,
//                             child: TextFormField(
//                                 onChanged: (value) {
//                                   setState(() {});
//                                 },
//                                 cursorColor: MLColors.green,
//                                 maxLength: 12,
//                                 keyboardType: TextInputType.number,
//                                 controller: textEditingController,
//                                 validator: (value) {
//                                   if (value!.isEmpty) {
//                                     return "Please enter Aadhaar No.".tr;
//                                   } else if (value.length < 12) {
//                                     return "Please enter valid 12 digit aadhaar no."
//                                         .tr;
//                                   } else if (!RegExp(r'^\d{12}$')
//                                       .hasMatch(value)) {
//                                     return "Please enter valid aadhaar no.".tr;
//                                   }
//                                   return null;
//                                 },
//                                 decoration: InputDecoration(
//                                   suffixIcon: toolTipsForNumber,
//                                   contentPadding: const EdgeInsets.all(8),
//                                   counterText: "",
//                                   focusedBorder: const OutlineInputBorder(
//                                       borderRadius:
//                                           BorderRadius.all(Radius.circular(10)),
//                                       borderSide:
//                                           BorderSide(color: MLColors.green)),
//                                   focusColor: MLColors.green,
//                                   enabledBorder: const OutlineInputBorder(
//                                     borderRadius:
//                                         BorderRadius.all(Radius.circular(10)),
//                                     borderSide:
//                                         BorderSide(color: MLColors.blue),
//                                   ),
//                                   border: const OutlineInputBorder(
//                                       borderRadius: BorderRadius.all(
//                                           Radius.circular(10))),
//                                   hintText: "Enter your Aadhaar No.".tr,
//                                 )),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceAround,
//                     children: [
//                       TextButton(
//                           onPressed: () {
//                             if (Get.previousRoute == Routes.login) {
//                               Get.back();
//                             } else {
//                               Get.offNamedUntil(Routes.login, (route) => false);
//                             }
//                           },
//                           style: TextButton.styleFrom(
//                             foregroundColor: MLColors.green,
//                           ),
//                           child: Text(
//                             "Already registered ?".tr,
//                             style: const TextStyle(fontWeight: FontWeight.bold),
//                           )),
//                       Flexible(
//                         child: TextButton(
//                           onPressed: () {
//                             Get.to(() =>
//                                 const RegistrationFormWithoutAadharDetails(
//                                   aadhaarisRequired: false,
//                                 ));
//                           },
//                           style: TextButton.styleFrom(
//                             foregroundColor: MLColors.green,
//                           ),
//                           child: Text(
//                             "Continue Without Aaadhaar".tr,
//                             textAlign: TextAlign.center,
//                             style: const TextStyle(fontWeight: FontWeight.bold),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(
//                     height: 10,
//                   ),
//                   Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text.rich(TextSpan(children: [
//                         WidgetSpan(
//                             child: Padding(
//                           padding: const EdgeInsets.only(right: 5),
//                           child: Image.asset(
//                             "assets/images/shield.png",
//                             scale: 8,
//                           ),
//                         )),
//                         TextSpan(
//                           // style: TextStyle(fontSize: 12),
//                           text: "Meero Digital Labs Private Limited".tr,
//                         ),
//                       ])),
//                       Text(
//                         "Protects Your Data".tr,
//                       ),
//                       const SizedBox(
//                         height: 20,
//                       ),
//                       const SizedBox(
//                         height: 40,
//                       ),
//                       MLButton(
//                         onTap: () async {
//                           _controller.onInit();
//                           if (_formkey.currentState!.validate()) {
//                             _formkey.currentState!.save();
//                             isAPILoading(true);
//                             errorController = StreamController();
//                             startTimer();
//                             _controller.aadharno(textEditingController.text);
//                             //! This is For When our app is in Debug Mode
//                             // if (kDebugMode) {
//                             //   isAPILoading(false);
//                             //   await aadhaarOtpSubmit().whenComplete(() {
//                             //     log("Closed");
//                             //     _timer.cancel();
//                             //     errorController!.close();
//                             //   });
//                             // } else {
//                             RegistrationServices()
//                                 .sendOTPonAadhar(textEditingController.text)
//                                 .then((value) async {
//                               isAPILoading(false);
//                               if (value != "success") {
//                                 DialogUtils.getwarningsnack(value);
//                               } else {
//                                 await aadhaarOtpSubmit().whenComplete(() {
//                                   log("Closed");
//                                   _timer.cancel();
//                                   errorController!.close();
//                                 });
//                               }
//                             });
//                           }
//                           // }
//                         },
//                         text: "Proceed".tr,
//                       ),
//                       const SizedBox(
//                         height: 20,
//                       ),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Text(
//                             "Read Our ".tr,
//                             // style: const TextStyle(color: Colors.grey),
//                           ),
//                           InkWell(
//                             onTap: () => _launchUrl(),
//                             child: Text(
//                               "Privacy Policy".tr,
//                               style: const TextStyle(
//                                   color: MLColors.blue,
//                                   decoration: TextDecoration.underline),
//                             ),
//                           ),
//                           if (Get.locale?.languageCode != "en")
//                             Text(
//                               "view".tr,
//                               style: const TextStyle(color: Colors.black),
//                             ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//         if (isAPILoading.value) const LoadingBackgroungBox()
//       ]),
//     ));
//   }

//   Future<dynamic> aadhaarOtpSubmit() {
//     return Get.bottomSheet(
//         // isDismissible: false,
//         // enableDrag: false,
//         backgroundColor: Colors.white,
//         SingleChildScrollView(
//           primary: true,
//           child: SafeArea(
//             child: Container(
//               decoration: const BoxDecoration(
//                 borderRadius: BorderRadius.only(
//                   topLeft: Radius.circular(20.0),
//                   topRight: Radius.circular(20.0),
//                 ),
//               ),
//               child: Form(
//                 key: _otpformkey,
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const SizedBox(
//                       height: 10,
//                     ),
//                     Container(
//                       height: 3,
//                       width: 48,
//                       decoration: BoxDecoration(
//                         color: MLColors.blue,
//                         borderRadius: BorderRadius.circular(16),
//                       ),
//                     ),
//                     const SizedBox(
//                       height: 20,
//                     ),
//                     Padding(
//                       padding: const EdgeInsets.all(8.0),
//                       child: Text(
//                         "Enter the Six-digit OTP which we have sent to your aadhaar registered mobile number"
//                             .tr,
//                         textAlign: TextAlign.center,
//                       ),
//                     ),
//                     Padding(
//                       padding: const EdgeInsets.all(8.0),
//                       child: Formtextfield(
//                         "OTP".tr,
//                         otpController,
//                         inputType: InputType.number,
//                         maxlength: 6,
//                         showPlaceholder: true,
//                       ),
//                     ),
//                     Obx(() => Padding(
//                           padding: const EdgeInsets.all(8.0),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceAround,
//                             children: [
//                               RichText(
//                                   text: TextSpan(
//                                       text: "${"Did not receive OTP ? ".tr} ",
//                                       style:
//                                           const TextStyle(color: Colors.black),
//                                       children: [
//                                     TextSpan(
//                                         recognizer: TapGestureRecognizer()
//                                           ..onTap = () {
//                                             if (!isLoading.value) {
//                                               errorController =
//                                                   StreamController();
//                                               startTimer();
//                                               RegistrationServices()
//                                                   .sendOTPonAadhar(
//                                                       textEditingController
//                                                           .text)
//                                                   .then((value) {
//                                                 if (value != "success") {
//                                                   // DialogUtils.getwarningsnack(value);
//                                                 } else {
//                                                   // DialogUtils.getsuccesssnack(value);
//                                                 }
//                                               });
//                                             }
//                                           },
//                                         text: "Resend".tr,
//                                         style: TextStyle(
//                                             fontWeight: FontWeight.bold,
//                                             color: isLoading.value
//                                                 ? Colors.grey
//                                                 : MLColors.blue)),
//                                   ])),
//                               if (_start.value != 0)
//                                 Text("${_start.value.toString()} sec".tr,
//                                     style: const TextStyle(color: Colors.black))
//                             ],
//                           ),
//                         )),
//                     Obx(
//                       () => isAPILoading.value
//                           ? const CircularProgressIndicator()
//                           : Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceAround,
//                               children: [
//                                 RoundedButton(
//                                   text: "Mobile no. is not linked?".tr,
//                                   backgroundColor: Colors.grey,
//                                   onPressed: () {
//                                     Get.back();
//                                     Get.to(() =>
//                                         const RegistrationFormWithoutAadharDetails());
//                                   },
//                                 ),
//                                 const SizedBox(
//                                     height: 16.0), // Add some spacing
//                                 RoundedButton(
//                                   text: "Proceed".tr,
//                                   backgroundColor: Colors.green,
//                                   onPressed: () async {
//                                     if (_otpformkey.currentState!.validate()) {
//                                       isAPILoading(true);
//                                       await _controller
//                                           .verifyOTP(
//                                               otpController.text,
//                                               _controller.mobileno.value,
//                                               textEditingController.text)
//                                           .then((value) async {
//                                         await Future.delayed(
//                                             const Duration(seconds: 1));
//                                         isAPILoading(false);
//                                         logger.d(value);
//                                         if (value == "success") {
//                                           Get.back();
//                                           Get.to(
//                                               () => const RegistrationForm());
//                                         }
//                                       });
//                                     }
//                                   },
//                                 ),
//                               ],
//                             ),
//                     )
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ));
//   }

//   Future<void> _launchUrl() async {
//     if (!await launchUrl(
//         Uri.parse("https://meerolabs.com/privacy-policy.html"))) {
//       throw Exception('Could not launch ');
//     }
//   }
// }
