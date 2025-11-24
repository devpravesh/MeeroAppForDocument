import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/FPO/widgets/formtextfield.dart';
import 'package:meerolink/utils/Widget/appbarbottomtext.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../FPO/Services/services.dart';

class SendReferLink extends StatefulWidget {
  const SendReferLink({super.key});

  @override
  State<SendReferLink> createState() => _SendReferLinkState();
}

class _SendReferLinkState extends State<SendReferLink> {
  final TextEditingController _editingController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  RxBool isRequestVisible = false.obs;
  RxString errormsg = "".obs;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: customAppBar("Send Link".tr),
        body: Obx(() => Form(
              key: _formKey,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AppBarBottomText(
                      text: "Send link to farmer".tr,
                      height: 40,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(
                            height: 10,
                          ),
                          Formtextfield(
                            "Farmer Mobile No.".tr,
                            inputType: InputType.number,
                            isMobileNumber: true,
                            maxlength: 10,
                            _editingController,
                            isRequired: true,
                            specialCharacterNotAllow: true,
                            showPlaceholder: true,
                            onChanged: (value) {
                              if (isRequestVisible.value) {
                                isRequestVisible(false);
                                errormsg("");
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    Visibility(
                      visible: !isRequestVisible.value,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        width: Get.width,
                        height: 50,
                        child: MLButton(
                          onTap: () async {
                            if (_formKey.currentState!.validate()) {
                              await FPOServices()
                                  .sendLinkToFarmer(
                                      _editingController.text,
                                      Get.find<DashboardController>().companyId,
                                      "FPO")
                                  .then((value) {
                                if (value == true) {
                                  isRequestVisible(value);
                                }
                              });
                            }
                          },
                          text: "Submit".tr,
                        ),
                      ),
                    ),
                    Visibility(
                      visible: isRequestVisible.value,
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              errormsg.trim().isNotEmpty
                                  ? errormsg.value
                                  : "The farmer has already become a member of another FPO. Kindly ask the farmer to consider joining your organization."
                                      .tr,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          errormsg.trim().isEmpty
                              ? MLButton(
                                  onTap: () async {
                                    if (_formKey.currentState!.validate()) {
                                      await FPOServices()
                                          .sentJoinRequestToFarmer(
                                              _editingController.text,
                                              Get.find<DashboardController>()
                                                  .companyId)
                                          .then((value) {
                                        errormsg(value);
                                      });
                                    }
                                  },
                                  text: "Request".tr,
                                )
                              : const SizedBox()
                        ],
                      ),
                    )
                  ]),
            )));
  }
}
