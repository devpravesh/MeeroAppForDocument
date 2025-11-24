import 'package:meerolink/Farmer/Model/crop_variety_model.dart';
import 'package:meerolink/utils/Widget/appbarbottomtext.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../utils/Widget/button.dart';
import '../Controller/farmer_controller.dart';
import '../services/farmer_services.dart';

class UpdatePlantation extends StatefulWidget {
  var id;
  var acerage;
  var farmblockId;
  UpdatePlantation(
      {super.key,
      required this.id,
      required this.acerage,
      required this.farmblockId});

  @override
  State<UpdatePlantation> createState() => _UpdatePlantationState();
}

class _UpdatePlantationState extends State<UpdatePlantation> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.getPlantationDetails(widget.id);
    });

    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  var farmblockId;
  final FarmerController _controller = Get.find<FarmerController>();

  final _formKey = GlobalKey<FormState>();

  /// for visible on ui
  var selectedvariety;
  @override
  Widget build(BuildContext context) {
    debugPrint(_controller.cropVariety.toString());
    return Scaffold(
      appBar: customAppBar("updatePlantation".tr, isNote: true),
      bottomNavigationBar: Obx(() {
        return _controller.isPlantationDetailsLoading.value == false &&
                _controller.plantationDetails != null
            ? _controller.isPlantationUpdated.value
                ? const Center(child: CircularProgressIndicator())
                : SafeArea(
                    child: SizedBox(
                      height: 65,
                      width: Get.width,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: MLButton(
                          text: "UPDATE".tr,
                          onTap: () async {
                            if (_formKey.currentState!.validate()) {
                              _controller.updatePlantationDetails(
                                  id: widget.id,
                                  farmblockId: widget.farmblockId);
                            }
                          },
                        ),
                      ),
                    ),
                  )
            : const SizedBox();
      }),
      body: SingleChildScrollView(
        child: SizedBox(
            height: Get.height -
                (AppBar().preferredSize.height +
                    MediaQuery.of(context).padding.top),
            width: Get.width,
            child: Obx(
              () => _controller.isPlantationDetailsLoading.value
                  ? const Center(
                      child: LoadingBackgroungBox(),
                    )
                  : _controller.plantationDetails == null
                      ? const NoDataFound()
                      : Column(
                          children: [
                            AppBarBottomText(
                                text: "Enter Plantation Details".tr),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: SingleChildScrollView(
                                child: Form(
                                  key: _formKey,
                                  // autovalidateMode: AutovalidateMode.onUserInteraction,
                                  child: Column(
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const SizedBox(
                                            height: 10,
                                          ),
                                          SizedBox(
                                            // width: Get.width * 0.6,
                                            child: SizedBox(
                                              // height: 50,
                                              child: TextFormField(
                                                style: const TextStyle(
                                                    color: Colors.black),
                                                enabled: false,
                                                controller: _controller
                                                    .updateCropController,
                                                decoration: InputDecoration(
                                                  floatingLabelBehavior:
                                                      FloatingLabelBehavior
                                                          .always,
                                                  errorBorder:
                                                      blueOutlineinputborder(),
                                                  disabledBorder:
                                                      blueOutlineinputborder(),
                                                  focusedErrorBorder:
                                                      blueOutlineinputborder(),
                                                  enabledBorder:
                                                      blueOutlineinputborder(),
                                                  focusedBorder:
                                                      blueOutlineinputborder(),
                                                  contentPadding:
                                                      const EdgeInsets.all(10),
                                                  border:
                                                      blueOutlineinputborder(),
                                                  labelText: 'Crop'.tr,
                                                ),
                                              ),
                                            ),
                                          )
                                        ],
                                      ),
                                      const SizedBox(
                                        height: 20,
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          DropdownButtonHideUnderline(
                                            child: DropdownButtonFormField(
                                              icon: const Icon(
                                                Icons
                                                    .keyboard_arrow_down_outlined,
                                              ),

                                              value: _controller.cropVariety
                                                      .toString()
                                                      .isNotEmpty
                                                  ? _controller
                                                          .cropVarietyList[0]
                                                          .cropVariety![
                                                      _controller.index]
                                                  : null,

                                              decoration: InputDecoration(
                                                floatingLabelBehavior:
                                                    FloatingLabelBehavior
                                                        .always,
                                                labelText: _controller
                                                        .cropVariety.isEmpty
                                                    ? "Select Crop Variety"
                                                        .tr
                                                        .toString()
                                                    : "Crop Variety".tr,

                                                //  selectedvariety ??
                                                //     "Select Crop Variety".tr.toString(),
                                                hintStyle: const TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 15,
                                                    fontFamily: "Quicksand"),
                                                contentPadding:
                                                    const EdgeInsets.all(8),
                                                enabledBorder:
                                                    blueOutlineinputborder(),
                                                focusedBorder:
                                                    blueOutlineinputborder(),
                                                border:
                                                    blueOutlineinputborder(),
                                              ),
                                              iconEnabledColor: Colors.black,
                                              style: const TextStyle(
                                                  color: Colors.black,
                                                  fontFamily: "Quicksand"),
                                              items: _controller.cropVarietyList
                                                      .isNotEmpty
                                                  ? _controller
                                                      .cropVarietyList[0]
                                                      .cropVariety!
                                                      .map<DropdownMenuItem>(
                                                          (value) {
                                                      return DropdownMenuItem(
                                                        value: value,
                                                        child: Text(
                                                          value.cropVarietyName
                                                              .toString(),
                                                        ),
                                                      );
                                                    }).toList()
                                                  : [],
                                              // _controller.stateResp
                                              //     .map<DropdownMenuItem>((value) {
                                              //     return DropdownMenuItem(
                                              //       value: value,
                                              //       child: Text(
                                              //         value.toString(),
                                              //       ),
                                              //     );
                                              //   }).toList(),
                                              onChanged: (value) {
                                                var val = value as CropVariety;
                                                _controller.cropVariety =
                                                    value.cropVarietyName ?? '';
                                                _controller.cropVarietyId =
                                                    value.cropVarietyId;
                                                //  cropvarietyid = value.cropVarietyId;
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(
                                        height: 20,
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            // width: Get.width * 0.6,
                                            child: SizedBox(
                                              // height: 50,
                                              child: TextFormField(
                                                controller: _controller
                                                    .updatePlantationNumber,
                                                inputFormatters: [
                                                  FilteringTextInputFormatter
                                                      .allow(RegExp(
                                                          r'^\d+\.?\d{0,3}')),
                                                ],
                                                keyboardType:
                                                    TextInputType.number,
                                                // readOnly: readOnly.value,
                                                validator: (value) {
                                                  // if (value!.isEmpty) {
                                                  //   return "Please enter no. of Plants".tr;
                                                  // } else
                                                  if (value == null ||
                                                      value.isEmpty) {
                                                    return null;
                                                  } else {
                                                    if (!value.isNumericOnly) {
                                                      return "It should be number only"
                                                          .tr;
                                                    }
                                                  }
                                                  return null;
                                                },
                                                // controller: street1,
                                                decoration: InputDecoration(
                                                  floatingLabelBehavior:
                                                      FloatingLabelBehavior
                                                          .always,
                                                  errorBorder:
                                                      blueOutlineinputborder(),
                                                  disabledBorder:
                                                      blueOutlineinputborder(),
                                                  focusedErrorBorder:
                                                      blueOutlineinputborder(),
                                                  enabledBorder:
                                                      blueOutlineinputborder(),
                                                  focusedBorder:
                                                      blueOutlineinputborder(),
                                                  contentPadding:
                                                      const EdgeInsets.all(10),
                                                  border:
                                                      blueOutlineinputborder(),
                                                  labelText: 'No of plants'.tr,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(
                                        height: 20,
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            // width: Get.width * 0.6,
                                            child: SizedBox(
                                              // height: 50,
                                              child: TextFormField(
                                                readOnly: true,
                                                // validator: (value) {
                                                //   if (value!.isEmpty) {
                                                //     return "Please select date".tr;
                                                //   }
                                                //   return null;
                                                // },
                                                onTap: () async {
                                                  DateTime? pickedDate =
                                                      await showDatePicker(
                                                          context: context,
                                                          initialDate:
                                                              DateTime.now(),
                                                          firstDate:
                                                              DateTime(1940),
                                                          //DateTime.now() - not to allow to choose before today.
                                                          lastDate:
                                                              DateTime.now());

                                                  if (pickedDate != null) {
                                                    //pickedDate output format => 2021-03-10 00:00:00.000
                                                    String formattedDate =
                                                        DateFormat(
                                                                'dd-MMM-yyyy')
                                                            .format(pickedDate);

                                                    _controller
                                                        .updateDateController
                                                        .text = formattedDate;
                                                  }
                                                },
                                                controller: _controller
                                                    .updateDateController,
                                                decoration: InputDecoration(
                                                  floatingLabelBehavior:
                                                      FloatingLabelBehavior
                                                          .always,
                                                  errorBorder:
                                                      blueOutlineinputborder(),
                                                  disabledBorder:
                                                      blueOutlineinputborder(),
                                                  focusedErrorBorder:
                                                      blueOutlineinputborder(),
                                                  suffixIcon: const Icon(
                                                      Icons.calendar_month),
                                                  enabledBorder:
                                                      blueOutlineinputborder(),
                                                  focusedBorder:
                                                      blueOutlineinputborder(),
                                                  contentPadding:
                                                      const EdgeInsets.all(10),
                                                  border:
                                                      blueOutlineinputborder(),
                                                  labelText:
                                                      'Plantation Date'.tr,
                                                  // labelStyle: const TextStyle(
                                                  //     fontFamily: "Quicksand",
                                                  //     color: Colors.grey,
                                                  //     fontSize: 15)
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(
                                        height: 20,
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            // width: Get.width * 0.6,
                                            child: SizedBox(
                                              // height: 50,
                                              child: TextFormField(
                                                inputFormatters: [
                                                  FilteringTextInputFormatter
                                                      .allow(RegExp(
                                                          r'^\d+\.?\d{0,3}')),
                                                ],
                                                controller: _controller
                                                    .updatePlantationAreaController,
                                                keyboardType:
                                                    TextInputType.number,
                                                // readOnly: readOnly.value,
                                                validator: (value) {
                                                  if (value == null ||
                                                      value.isEmpty) {
                                                    return null;
                                                  } else {
                                                    if (!RegExp(
                                                            r'^\d+(\.\d+)?$')
                                                        .hasMatch(value)) {
                                                      return "It should be numbers only"
                                                          .tr;
                                                    } else if (double.tryParse(
                                                            value)! >
                                                        double.tryParse(
                                                            widget.acerage)!) {
                                                      return "Area should not be greater then actual farmblock area"
                                                          .tr;
                                                    }
                                                  }

                                                  return null;
                                                },
                                                decoration: InputDecoration(
                                                  floatingLabelBehavior:
                                                      FloatingLabelBehavior
                                                          .always,
                                                  errorBorder:
                                                      blueOutlineinputborder(),
                                                  disabledBorder:
                                                      blueOutlineinputborder(),
                                                  focusedErrorBorder:
                                                      blueOutlineinputborder(),
                                                  enabledBorder:
                                                      blueOutlineinputborder(),
                                                  focusedBorder:
                                                      blueOutlineinputborder(),
                                                  contentPadding:
                                                      const EdgeInsets.all(10),
                                                  border:
                                                      blueOutlineinputborder(),
                                                  labelText:
                                                      'Plantation Area'.tr,
                                                  // labelStyle: const TextStyle(
                                                  //     fontFamily: "Quicksand",
                                                  //     color: Colors.grey,
                                                  //     fontSize: 15)
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // Expanded(
                            //   child: SafeArea(
                            //     child:
                            //   ),
                            // ),
                          ],
                        ),
            )),
      ),
    );
  }
}
