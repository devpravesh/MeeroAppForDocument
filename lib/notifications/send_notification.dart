import 'dart:io';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/imagepicker.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' show extension;

import 'controller/notification_controller.dart';

class SendNotificationScreen extends StatefulWidget {
  const SendNotificationScreen({super.key});

  @override
  State<SendNotificationScreen> createState() => _SendNotificationScreenState();
}

class _SendNotificationScreenState extends State<SendNotificationScreen> {
  late TextEditingController subjectController;
  late TextEditingController bodyController;
  int? selectedCrop;
  File? selectedImage;
  final NotificationController _controller = Get.find<NotificationController>();

  @override
  void initState() {
    super.initState();
    subjectController = TextEditingController();
    bodyController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.getMapCompanyCropList();
    });
  }

  @override
  void dispose() {
    subjectController.dispose();
    bodyController.dispose();
    selectedImage = null;
    super.dispose();
  }

  clearValues() {
    subjectController.clear();
    bodyController.clear();
    selectedImage = null;
  }

  final RxBool isLoading = false.obs;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar("Send Notification".tr, isNote: true),
      bottomNavigationBar: SafeArea(
          child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SizedBox(
            height: 50,
            child: Obx(
                () => isLoading.value || _controller.isNotificationLoading.value
                    ? const Center(
                        child: CustomCircularProgressIndicator(),
                      )
                    : MLButton(
                        onTap: () async {
                          if (_formKey.currentState!.validate()) {
                            isLoading(true);
                            var value = await _controller
                                .sendNotification(
                              bodymsg: bodyController.text,
                              img: selectedImage != null
                                  ? await _controller
                                      .imageToBase64(selectedImage!.path)
                                  : "",
                              imgext: selectedImage != null
                                  ? extension(selectedImage!.path)
                                  : "",
                              subject: subjectController.text,
                              cropId: selectedCrop,
                            )
                                .whenComplete(() {
                              isLoading(false);
                            });
                            if (value == "success") {
                              clearValues();
                            }
                          }
                        },
                        text: "Send Notification".tr,
                      ))),
      )),
      body: Obx(() => Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField(
                        decoration: InputDecoration(
                          labelText: 'selectCrop'.tr,
                          border: blueOutlineinputborder(),
                          errorBorder: blueOutlineinputborder(),
                          enabledBorder: blueOutlineinputborder(),
                          focusedBorder: blueOutlineinputborder(),
                          disabledBorder: blueOutlineinputborder(),
                          focusedErrorBorder: blueOutlineinputborder(),
                        ),
                        items: _controller.cropList.map((crop) {
                          return DropdownMenuItem(
                            value: crop['cropId'],
                            child: Text(crop['cropName']),
                          );
                        }).toList(),
                        onChanged: (value) {
                          selectedCrop = value as int?;
                        },
                      ),
                      const SizedBox(height: 16.0),
                      TextFormField(
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please enter a subject'.tr;
                          }
                          return null;
                        },
                        controller: subjectController,
                        decoration: InputDecoration(
                            // contentPadding: EdgeInsets.zero,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            border: blueOutlineinputborder(),
                            errorBorder: blueOutlineinputborder(),
                            enabledBorder: blueOutlineinputborder(),
                            focusedBorder: blueOutlineinputborder(),
                            disabledBorder: blueOutlineinputborder(),
                            focusedErrorBorder: blueOutlineinputborder(),
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Subject'.tr),
                                const SizedBox(
                                  width: 5,
                                ),
                                redstar
                              ],
                            ),
                            // labelText: 'Subject'.tr +redstar,
                            hintStyle: const TextStyle(fontSize: 14),
                            hintText: 'enterSubject'.tr),
                      ),
                      const SizedBox(height: 16.0),
                      TextFormField(
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please enter a body'.tr;
                          }
                          return null;
                        },
                        controller: bodyController,
                        maxLines: 5,
                        decoration: InputDecoration(
                          hintText: 'enterBody'.tr,
                          hintStyle: const TextStyle(fontSize: 14),
                          // labelText: 'Body'.tr,
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Body'.tr),
                              const SizedBox(
                                width: 5,
                              ),
                              redstar
                            ],
                          ),
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          border: blueOutlineinputborder(),
                          errorBorder: blueOutlineinputborder(),
                          enabledBorder: blueOutlineinputborder(),
                          focusedBorder: blueOutlineinputborder(),
                          disabledBorder: blueOutlineinputborder(),
                          focusedErrorBorder: blueOutlineinputborder(),
                        ),
                      ),
                      const SizedBox(height: 16.0),
                      ImagePickerWidget(
                          title: "Select Image".tr,
                          image: selectedImage,
                          onImagePicked: (File? img) {
                            setState(() {
                              selectedImage = img;
                            });
                          }),
                    ],
                  ),
                ),
              ),
              isLoading.value || _controller.isNotificationLoading.value
                  ? const LoadingBackgroungBox()
                  : const SizedBox.shrink()
            ],
          )),
    );
  }
}
