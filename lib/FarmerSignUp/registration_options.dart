import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meerolink/DigiLocker/digilocker_controller.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/Widget/button.dart';
import '../FPO/widgets/formtextfield.dart';
import '../utils/colors.dart';
import 'controller/controller.dart';
import 'register_farmer.dart';

class AddFarmerPage extends StatefulWidget {
  const AddFarmerPage({super.key});

  @override
  State<AddFarmerPage> createState() => _AddFarmerPageState();
}

class _AddFarmerPageState extends State<AddFarmerPage> {
  final AadhaarController controller = Get.put(AadhaarController());
  final RegisterController _controller = Get.put(RegisterController());

  bool _isTimerInitialized = false;
  TextEditingController textEditingController = TextEditingController();
  TextEditingController otpController = TextEditingController();
  DigilockerController digilockerController = Get.put(DigilockerController());

  StreamController? errorController;
  late Timer _timer;
  RxBool isLoading = true.obs;
  RxInt _start = 30.obs;
  @override
  void dispose() {
    super.dispose();
    if (_isTimerInitialized) {
      _timer.cancel();
      errorController!.close();
    }
  }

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
            // debugPrint(_start.value.toString());
          });
        }
      },
    );
  }

  final _formkey = GlobalKey<FormState>();
  final _otpformkey = GlobalKey<FormState>();

  RxBool isAPILoading = false.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('registerFarmer'.tr),
      ),
      drawer: Drawer(
        child: MLDrawer(),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'chooseMethodforFarmerReg'.tr,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              OptionCard(
                icon: Icons.credit_card,
                title: 'registerWithAadhar'.tr,
                description: 'quickSeamlessUsingAdhar'.tr,
                onPressed: () {
                  controller.showAadhaarField(true);
                },
              ),
              const SizedBox(height: 16),
              OptionCard(
                icon: Icons.person_add_alt_1,
                title: 'registerWithoutAdhar'.tr,
                description: 'registerFarmerDetailsMaually'.tr,
                onPressed: () {
                  controller.showAadhaarField(false);
                  Get.to(() => FarmerRegistration(
                        aadhaarisRequired: false,
                      ));
                },
              ),
              const SizedBox(height: 16),
              Obx(() {
                if (!controller.isAadhaarFieldVisible.value) {
                  return const SizedBox();
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mobile Number : '.tr,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Form(
                      key: _formkey,
                      child:
                          // Formtextfield(
                          //   "aadharNumber".tr,
                          //   labelvisible: true,
                          //   controller.editingController,
                          //   isRequired: true,
                          //   inputType: InputType.number,
                          //   isNumberInput: true,
                          //   onChanged: (value) {
                          //     controller.aadhaarNumber.value = value;
                          //   },
                          // ),
                          Formtextfield(
                        "Mobile Number : ".tr,
                        controller.editingController,
                        isMobileNumber: true,
                        isRequired: true,
                        labelBold: true,
                        inputType: InputType.number,
                        labelvisible: false,
                        showPlaceholder: true,
                        maxlength: 10,
                        isNumberInput: true,
                        specialCharacterNotAllow: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: MLButton(
                        onTap: () async {
                          _controller.onInit();
                          if (_formkey.currentState!.validate()) {
                            _formkey.currentState!.save();
                            isAPILoading(true);
                            errorController = StreamController();
                            startTimer();
                            _controller
                                .mobileno(controller.editingController.text);
                            //! This is For When our app is in Debug Mode
                            digilockerController.initializeDigilocker(
                                mobileNo: textEditingController.text,
                                pageName: FarmerRegistration(
                                  aadhaarisRequired: true,
                                )
                                // Get.to(() => FarmerRegistration(
                                //                 aadhaarisRequired: true,
                                //               ));
                                );
                            // if (kDebugMode) {
                            // isAPILoading(false);
                            // await aadhaarOtpSubmit().whenComplete(() {
                            //   log("Closed");
                            //   _timer.cancel();
                            //   errorController!.close();
                            // });
                            // } else {

                            // RegistrationServices()
                            //     .sendOTPonAadhar(
                            //         companyId: Get.find<DashboardController>()
                            //             .companyId,
                            //         controller.editingController.text)
                            //     .then((value) async {
                            //   isAPILoading(false);
                            //   if (value != "success") {
                            //     DialogUtils.getwarningsnack(value);
                            //   } else {
                            //     await aadhaarOtpSubmit().whenComplete(() {
                            //       log("Closed");
                            //       _timer.cancel();
                            //       errorController!.close();
                            //     });
                            //   }
                            // });
                            // }
                          }
                        },
                        text: "Proceed".tr,
                      ),
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  // Future<dynamic> aadhaarOtpSubmit() {
  //   return Get.bottomSheet(
  //       backgroundColor: Colors.white,
  //       SingleChildScrollView(
  //         primary: true,
  //         child: SafeArea(
  //           child: Container(
  //             decoration: const BoxDecoration(
  //               borderRadius: BorderRadius.only(
  //                 topLeft: Radius.circular(20.0),
  //                 topRight: Radius.circular(20.0),
  //               ),
  //             ),
  //             child: Form(
  //               key: _otpformkey,
  //               child: Column(
  //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                 children: [
  //                   const SizedBox(
  //                     height: 10,
  //                   ),
  //                   Container(
  //                     height: 3,
  //                     width: 48,
  //                     decoration: BoxDecoration(
  //                       color: MLColors.blue,
  //                       borderRadius: BorderRadius.circular(16),
  //                     ),
  //                   ),
  //                   const SizedBox(
  //                     height: 20,
  //                   ),
  //                   Padding(
  //                     padding: const EdgeInsets.all(8.0),
  //                     child: Text(
  //                       "Enter the Six-digit OTP which we have sent to your aadhaar registered mobile number"
  //                           .tr,
  //                       textAlign: TextAlign.center,
  //                     ),
  //                   ),
  //                   Padding(
  //                     padding: const EdgeInsets.all(8.0),
  //                     child: Formtextfield(
  //                       "OTP".tr,
  //                       otpController,
  //                       inputType: InputType.number,
  //                       maxlength: 6,
  //                       showPlaceholder: true,
  //                     ),
  //                   ),
  //                   Obx(() => Padding(
  //                         padding: const EdgeInsets.all(8.0),
  //                         child: Row(
  //                           mainAxisAlignment: MainAxisAlignment.spaceAround,
  //                           children: [
  //                             RichText(
  //                                 text: TextSpan(
  //                                     text: "${"Did not receive OTP ? ".tr} ",
  //                                     style:
  //                                         const TextStyle(color: Colors.black),
  //                                     children: [
  //                                   TextSpan(
  //                                       recognizer: TapGestureRecognizer()
  //                                         ..onTap = () {
  //                                           if (!isLoading.value) {
  //                                             errorController =
  //                                                 StreamController();
  //                                             startTimer();
  //                                             RegistrationServices()
  //                                                 .sendOTPonAadhar(controller
  //                                                     .editingController.text)
  //                                                 .then((value) {
  //                                               if (value != "success") {
  //                                                 // DialogUtils.getwarningsnack(value);
  //                                               } else {
  //                                                 // DialogUtils.getsuccesssnack(value);
  //                                               }
  //                                             });
  //                                           }
  //                                         },
  //                                       text: "Resend".tr,
  //                                       style: TextStyle(
  //                                           fontWeight: FontWeight.bold,
  //                                           color: isLoading.value
  //                                               ? Colors.grey
  //                                               : MLColors.blue)),
  //                                 ])),
  //                             if (_start.value != 0)
  //                               Text("${_start.value.toString()} sec".tr,
  //                                   style: const TextStyle(color: Colors.black))
  //                           ],
  //                         ),
  //                       )),
  //                   Obx(
  //                     () => isAPILoading.value
  //                         ? const CircularProgressIndicator()
  //                         : Row(
  //                             mainAxisAlignment: MainAxisAlignment.spaceAround,
  //                             children: [
  //                               RoundedButton(
  //                                 text: "Mobile no. is not linked?".tr,
  //                                 backgroundColor: Colors.grey,
  //                                 onPressed: () {
  //                                   Get.back();
  //                                   Get.to(() => FarmerRegistration(
  //                                         aadhaarisRequired: false,
  //                                       ));
  //                                 },
  //                               ),
  //                               const SizedBox(
  //                                   height: 16.0), // Add some spacing
  //                               RoundedButton(
  //                                 text: "Proceed".tr,
  //                                 backgroundColor: Colors.green,
  //                                 onPressed: () async {
  //                                   if (_otpformkey.currentState!.validate()) {
  //                                     isAPILoading(true);
  //                                     await _controller
  //                                         .verifyOTP(
  //                                             otpController.text,
  //                                             _controller.mobileno.value,
  //                                             controller.editingController.text)
  //                                         .then((value) async {
  //                                       await Future.delayed(
  //                                           const Duration(seconds: 1));
  //                                       isAPILoading(false);
  //                                       logger.d(value);
  //                                       if (value == "success") {
  //                                         Get.back();
  //                                         Get.to(() => FarmerRegistration(
  //                                               aadhaarisRequired: true,
  //                                             ));
  //                                       }
  //                                     });
  //                                   }
  //                                 },
  //                               ),
  //                             ],
  //                           ),
  //                   )
  //                 ],
  //               ),
  //             ),
  //           ),
  //         ),
  //       ));
  // }
}

class OptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onPressed;

  const OptionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Icon(icon, size: 40, color: MLColors.newBlueColor),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(description, style: const TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AadhaarController extends GetxController {
  final TextEditingController editingController = TextEditingController();
  var aadhaarNumber = ''.obs;
  var otp = ''.obs;
  var isAadhaarFieldVisible = false.obs;

  void showAadhaarField(bool show) {
    isAadhaarFieldVisible.value = show;
    if (!show) {
      aadhaarNumber.value = '';
      otp.value = '';
    }
  }

  void showOtpField() {
    otp.value = '';
  }
}
