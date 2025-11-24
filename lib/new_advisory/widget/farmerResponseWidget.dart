// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/new_advisory/controller/advisory_controller_farmer.dart';
import 'package:meerolink/new_advisory/controller/advisory_details_controller.dart';
import 'package:meerolink/new_advisory/widget/s3LoadingWidget.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';

import 'language_dropdown.dart';

class FarmerResponse extends StatefulWidget {
  var id;
  FarmerResponse({
    super.key,
    required this.id,
  });

  @override
  State<FarmerResponse> createState() => _FarmerResponseState();
}

class _FarmerResponseState extends State<FarmerResponse> {
  final _controller = Get.find<AdvisoryDetailsController>();
  final _advisoryController = Get.find<AdvisoryController>();

  @override
  void initState() {
    _controller.initVariablesForCreateResponse();

    super.initState();
  }

  @override
  void dispose() {
    _controller.initVariablesForCreateResponse();
    _controller.selectedRecordingLanguage("");
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: customAppBar('createResponse'.tr),
        bottomNavigationBar: SizedBox(
          height: Get.height * 0.125,
          width: Get.width,
          child: Column(
            children: [
              const Divider(
                color: Colors.grey,
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: MLButton(
                  color: Colors.red.shade400,
                  onTap: () {
                    Get.dialog(
                      AlertDialog(
                        title: Text('Confirmation'.tr),
                        content: Text('Are you sure you want to close?'.tr),
                        actions: [
                          TextButton(
                            onPressed: () {
                              _controller.validateData(widget.id, true);
                              Get.back();
                            },
                            child: Text('Yes'.tr),
                          ),
                          TextButton(
                            onPressed: () {
                              // Perform action when "No" is pressed
                              Get.back(result: false);
                            },
                            child: Text('No'.tr),
                          ),
                        ],
                      ),
                    );

                    // _controller.pickImages();
                  },
                  text: 'closeCommunication'.tr,
                ),
              ),
            ],
          ),
        ),
        body: Obx(() => _advisoryController.isDataUploadingOnS3.value
            ? const S3UploadingWidget()
            : Form(
                key: _controller.detailsKey,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  height: Get.height,
                  width: Get.width,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(0, 10, 10, 10),
                          child: Label(
                            label: 'imageNote'.tr,
                            color: Colors.red,
                          ),
                        ),
                        Align(
                            alignment: Alignment.centerLeft,
                            child: Label(
                              label: 'capturePhotos'.tr,
                              fontSize: 18,
                            )),
                        const SizedBox(
                          height: 10,
                        ),
                        SizedBox(
                          height: Get.height * 0.15,
                          child: Row(
                            children: [
                              Expanded(
                                  child: _controller
                                          .isUploadImage1Selected.value
                                      ? Stack(
                                          children: [
                                            Image.file(
                                              File(_controller
                                                  .uploadFarmerImage1!
                                                  .imageFile
                                                  .path),
                                              fit: BoxFit.fill,
                                            ),
                                            Positioned(
                                              top: 0,
                                              right: 15,
                                              child: GestureDetector(
                                                onTap: () {
                                                  _controller
                                                      .isUploadImage1Selected
                                                      .value = false;
                                                  _controller
                                                          .uploadFarmerImage1 =
                                                      null;
                                                },
                                                child: const Icon(
                                                  Icons.cancel,
                                                  color: MLColors.newBlueColor,
                                                ),
                                              ),
                                            ),
                                          ],
                                        )
                                      : GestureDetector(
                                          onTap: () {
                                            _controller.pickImage(1);
                                          },
                                          child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.grey.shade100,
                                                border: Border.all(
                                                    color: MLColors
                                                        .newAppBarColor),
                                                borderRadius:
                                                    const BorderRadius.all(
                                                        Radius.circular(15)),
                                              ),
                                              padding: const EdgeInsets.all(45),
                                              child: const Icon(
                                                  Icons.add_a_photo)),
                                        )),
                              const SizedBox(
                                width: 10,
                              ),
                              Expanded(
                                  child: _controller
                                          .isUploadImage2Selected.value
                                      ? Stack(
                                          children: [
                                            Image.file(
                                              File(_controller
                                                  .uploadFarmerImage2!
                                                  .imageFile
                                                  .path),
                                              fit: BoxFit.fill,
                                            ),
                                            Positioned(
                                              top: 0,
                                              right: 0,
                                              child: GestureDetector(
                                                onTap: () {
                                                  _controller
                                                      .isUploadImage2Selected
                                                      .value = false;
                                                  _controller
                                                          .uploadFarmerImage2 =
                                                      null;
                                                },
                                                child: const Icon(
                                                  Icons.cancel,
                                                  color: MLColors.newBlueColor,
                                                ),
                                              ),
                                            ),
                                          ],
                                        )
                                      : GestureDetector(
                                          onTap: () {
                                            // _controller.image2 = null;
                                            // _controller.isImage2Selected.value =
                                            //     false;
                                            _controller.pickImage(2);
                                          },
                                          child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.grey.shade100,
                                                border: Border.all(
                                                    color: MLColors
                                                        .newAppBarColor),
                                                borderRadius:
                                                    const BorderRadius.all(
                                                        Radius.circular(15)),
                                              ),
                                              padding: const EdgeInsets.all(45),
                                              child: const Icon(
                                                  Icons.add_a_photo)),
                                        )),
                              const SizedBox(
                                width: 10,
                              ),
                              Expanded(
                                  child: _controller
                                          .isUploadImage3Selected.value
                                      ? Stack(
                                          children: [
                                            Image.file(
                                              File(_controller
                                                  .uploadFarmerImage3!
                                                  .imageFile
                                                  .path),
                                              fit: BoxFit.fill,
                                            ),
                                            Positioned(
                                              top: 0,
                                              right: 0,
                                              child: GestureDetector(
                                                onTap: () {
                                                  _controller
                                                      .isUploadImage3Selected
                                                      .value = false;
                                                  _controller
                                                          .uploadFarmerImage3 =
                                                      null;
                                                },
                                                child: const Icon(
                                                  Icons.cancel,
                                                  color: MLColors.newBlueColor,
                                                ),
                                              ),
                                            ),
                                          ],
                                        )
                                      : GestureDetector(
                                          onTap: () {
                                            // _controller.image3 = null;
                                            // _controller.isImage3Selected.value =
                                            //     false;
                                            _controller.pickImage(3);
                                          },
                                          child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.grey.shade100,
                                                border: Border.all(
                                                    color: MLColors
                                                        .newAppBarColor),
                                                borderRadius:
                                                    const BorderRadius.all(
                                                        Radius.circular(15)),
                                              ),
                                              padding: const EdgeInsets.all(45),
                                              child: const Icon(
                                                  Icons.add_a_photo)),
                                        )),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 15,
                        ),
                        Row(
                          children: [
                            Label(
                              label: 'remarks'.tr,
                              fontSize: 18,
                            ),
                            const Spacer(),
                            GestureDetector(
                                onTap: () {
                                  _controller.isAudioSelected.value = false;
                                  _controller.audioFile = null;
                                  _controller.audioPath = '';
                                  _controller.isAudioNotPickedError.value =
                                      false;
                                },
                                child: Label(
                                  label: 'text'.tr,
                                  fontSize: 18,
                                )),
                            CupertinoSwitch(
                              thumbColor: knewTextColor,
                              trackColor:
                                  const Color.fromRGBO(214, 227, 255, 1),
                              activeColor:
                                  const Color.fromRGBO(214, 227, 255, 1),
                              value: _controller.isAudioSelected.value,
                              onChanged: (value) {
                                _controller.isAudioSelected.value = value;

                                if (_controller.isAudioSelected.value == true) {
                                  _controller.farmerResponseController.clear();
                                } else {
                                  _controller.audioFile = null;
                                  _controller.audioPath = '';
                                  _controller.isAudioRecordingStarted.value =
                                      false;
                                }
                              },
                            ),
                            GestureDetector(
                                onTap: () {
                                  _controller.isAudioSelected.value = true;
                                  _controller.farmerResponseController.clear();
                                  _controller.isAudioRecordingNow.value = true;
                                },
                                child: Label(
                                  label: 'audio'.tr,
                                  fontSize: 18,
                                )),
                          ],
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        _controller.isAudioSelected.value
                            ? Column(
                                children: [
                                  LanguageDropdown(
                                    onLanguageChanged: (value) {
                                      _controller
                                          .selectedRecordingLanguage(value);
                                    },
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      _controller.isAudioRecordingNow.value
                                          ? IconButton(
                                              icon: !(_controller
                                                      .isAudioRecordingStarted
                                                      .value)
                                                  ? Column(
                                                      children: [
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(10),
                                                          decoration:
                                                              BoxDecoration(
                                                                  shape: BoxShape
                                                                      .circle,
                                                                  color: Colors
                                                                      .grey
                                                                      .shade200),
                                                          child: const Icon(
                                                            Icons.mic_none,
                                                            color: MLColors
                                                                .newAppBarColor,
                                                            size: 40,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          height: 10,
                                                        ),
                                                        Label(
                                                            label:
                                                                'micInstruction'
                                                                    .tr),
                                                        _controller
                                                                .isAudioNotPickedError
                                                                .value
                                                            ? const SizedBox(
                                                                height: 10,
                                                              )
                                                            : const SizedBox(),
                                                        _controller
                                                                .isAudioNotPickedError
                                                                .value
                                                            ? Label(
                                                                label:
                                                                    'pleaseRecord'
                                                                        .tr,
                                                                color:
                                                                    Colors.red,
                                                              )
                                                            : const SizedBox()
                                                      ],
                                                    )
                                                  : Column(
                                                      children: [
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(10),
                                                          decoration:
                                                              BoxDecoration(
                                                                  shape: BoxShape
                                                                      .circle,
                                                                  color: Colors
                                                                      .grey
                                                                      .shade200),
                                                          child: const Icon(
                                                              Icons
                                                                  .fiber_manual_record,
                                                              color: Colors.red,
                                                              size: 40),
                                                        ),
                                                        const SizedBox(
                                                          height: 10,
                                                        ),
                                                        Label(
                                                            label:
                                                                'clickStop'.tr)
                                                      ],
                                                    ),
                                              onPressed: () {
                                                if (_controller
                                                    .isAudioRecordingStarted
                                                    .value) {
                                                  _controller
                                                      .stopAudioRecording();
                                                } else {
                                                  _controller
                                                      .startAudioRecording();
                                                }
                                              })
                                          : Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Label(
                                                    label: 'playRecording'.tr),
                                                //Spacer(),
                                                Row(
                                                  children: [
                                                    IconButton(
                                                        icon: !(_controller
                                                                .isAudioRecordingPlaying
                                                                .value)
                                                            ? const Icon(
                                                                Icons
                                                                    .play_circle,
                                                                color: Colors
                                                                    .green,
                                                                size: 30)
                                                            : const Icon(
                                                                Icons
                                                                    .pause_circle,
                                                                color: Colors
                                                                    .green,
                                                                size: 30),
                                                        onPressed: () {
                                                          if (!(_controller
                                                              .isAudioRecordingPlaying
                                                              .value)) {
                                                            _controller
                                                                .playAudioRecording(
                                                                    _controller
                                                                        .audioPath);
                                                          } else {
                                                            _controller
                                                                .pauseAudioRecording();
                                                          }
                                                        }),
                                                  ],
                                                ),
                                                const SizedBox(
                                                  width: 20,
                                                ),
                                                IconButton(
                                                    icon: const Icon(
                                                        Icons.delete,
                                                        color: Colors.black,
                                                        size: 30),
                                                    onPressed: () {
                                                      _controller
                                                          .deleteAudioRecording();
                                                    }),
                                              ],
                                            ),
                                    ],
                                  ),
                                  Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(0, 0, 10, 10),
                                    child: Label(
                                      label: 'audioNote'.tr,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              )
                            : TextFormField(
                                validator: (value) {
                                  if (value!.isEmpty &&
                                      _controller.isAudioSelected.value ==
                                          false) {
                                    return 'enterResponse'.tr;
                                  } else if (value.length > 1000) {
                                    return 'above5KAlert'.tr;
                                  }
                                  return null;
                                },
                                maxLines: 3,
                                maxLength: 1000,
                                controller:
                                    _controller.farmerResponseController,
                                decoration: InputDecoration(
                                    hintText: 'typingHint'.tr,
                                    hintStyle: const TextStyle(fontSize: 14),
                                    labelText: 'EnterText'.tr,
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                    border: blueOutlineinputborder(),
                                    errorBorder: blueOutlineinputborder(),
                                    enabledBorder: blueOutlineinputborder(),
                                    focusedBorder: blueOutlineinputborder(),
                                    disabledBorder: blueOutlineinputborder(),
                                    focusedErrorBorder:
                                        blueOutlineinputborder(),
                                    counterText: ''),
                              ),
                        const SizedBox(
                          height: 15,
                        ),
                        const SizedBox(
                          height: 15,
                        ),
                        ((_controller.isAdvisoryClosed.value) ||
                                (_controller
                                    .isFarmerResponseSubmitting.value) ||
                                (_controller.isSubmitingForm.value))
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: MLColors.newAppBarColor,
                                ),
                              )
                            : Column(
                                children: [
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: SizedBox(
                                      width: Get.width * 0.4,
                                      child: MLButton(
                                        onTap: () {
                                          // _controller.pickImages();
                                          _controller.validateData(
                                              widget.id, false);
                                        },
                                        text: 'sendBack'.tr,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                      ],
                    ),
                  ),
                ),
              )));
  }
}
