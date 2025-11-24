import 'package:meerolink/utils/Widget/appbarbottomtext.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../utils/Widget/button.dart';
import '../Controller/farmer_controller.dart';
import '../services/farmer_services.dart';

class AddPlantation extends StatefulWidget {
  final farmblockId;
  final acerage;
  bool isEdit;
  String? crop;
  String? cropId;
  AddPlantation(
      {super.key,
      required this.farmblockId,
      this.acerage,
      required this.isEdit,
      this.crop,
      this.cropId});

  @override
  State<AddPlantation> createState() => _AddPlantationState();
}

class _AddPlantationState extends State<AddPlantation> {
  @override
  void initState() {
    if (widget.isEdit) {
      _controller.cropVarietyList.clear();
      _controller.getcropvariety(widget.cropId);
      setState(() {});
    } else {
      _controller.getPlantationCrops().then((val) {
        setState(() {});
      });
    }

    super.initState();
    farmblockId = widget.farmblockId;
  }

  @override
  void dispose() {
    widget.crop = "";
    widget.cropId = "";
    selectedvariety = null;
    _controller.cropVarietyList.clear();
    _controller.plantationCropList.clear();
    super.dispose();
  }

  var farmblockId;
  final FarmerController _controller = Get.find<FarmerController>();
  TextEditingController noofplants = TextEditingController();
  TextEditingController plantationarea = TextEditingController();
  TextEditingController plantationdate = TextEditingController();
  TextEditingController cropController = TextEditingController();
  var cropid;
  var cropvarietyid;
  final _formKey = GlobalKey<FormState>();

  /// for visible on ui
  var selectedvariety;

  RxBool isNoOfPlantsRequired = false.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(
          widget.isEdit ? "Update Plantation" : "Add Plantation".tr,
          isNote: true),
      bottomNavigationBar: SafeArea(
        child: SizedBox(
          height: 65,
          width: Get.width,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: MLButton(
              text: widget.isEdit ? "UPDATE" : "SUBMIT".tr,
              onTap: () async {
                if (_formKey.currentState!.validate()) {
                  if (widget.isEdit) {
                    await FarmerServices().updatePlantation(
                        farmblockId,
                        cropvarietyid,
                        noofplants.text,
                        plantationarea.text,
                        plantationdate.text,
                        cropid);
                  } else {
                    await FarmerServices().addplantation(
                        farmblockId,
                        cropvarietyid,
                        noofplants.text,
                        plantationarea.text,
                        plantationdate.text,
                        cropid);
                  }
                }
              },
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: SizedBox(
          height: Get.height -
              (AppBar().preferredSize.height +
                  MediaQuery.of(context).padding.top),
          width: Get.width,
          child: Column(
            children: [
              AppBarBottomText(text: "Enter Plantation Details".tr),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    // autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(
                              height: 10,
                            ),
                            widget.isEdit
                                ? SizedBox(
                                    // width: Get.width * 0.6,
                                    child: SizedBox(
                                      // height: 50,
                                      child: TextFormField(
                                        style: const TextStyle(
                                            color: Colors.black),
                                        enabled: false,
                                        controller: cropController,

                                        // controller: street1,
                                        decoration: InputDecoration(
                                          floatingLabelBehavior:
                                              FloatingLabelBehavior.always,
                                          errorBorder: blueOutlineinputborder(),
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
                                          border: blueOutlineinputborder(),
                                          labelText: 'Crop',
                                        ),
                                      ),
                                    ),
                                  )
                                : SizedBox(
                                    // height: 50,
                                    child: DropdownButtonHideUnderline(
                                    child: DropdownButtonFormField(
                                      icon: const Icon(
                                        Icons.keyboard_arrow_down_outlined,
                                      ),
                                      // value: ,
                                      validator: (value) {
                                        if (value == null) {
                                          return "Please Select Crop".tr;
                                        }
                                        return null;
                                      },

                                      decoration: InputDecoration(
                                        floatingLabelBehavior:
                                            FloatingLabelBehavior.always,
                                        labelText: "Select Crop".tr,
                                        hintStyle: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 15,
                                            fontFamily: "Quicksand"),
                                        contentPadding: const EdgeInsets.all(8),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        border: blueOutlineinputborder(),
                                      ),
                                      iconEnabledColor: Colors.black,
                                      style: const TextStyle(
                                          color: Colors.black,
                                          fontFamily: "Quicksand"),
                                      items: _controller
                                              .plantationCropList.isNotEmpty
                                          ? _controller
                                              .plantationCropList[0].crop!
                                              .map<DropdownMenuItem>((value) {
                                              return DropdownMenuItem(
                                                value: value,
                                                child: Text(
                                                  value.cropName.toString(),
                                                ),
                                              );
                                            }).toList()
                                          : _controller.stateResp
                                              .map<DropdownMenuItem>((value) {
                                              return DropdownMenuItem(
                                                value: value,
                                                child: Text(
                                                  value.toString(),
                                                ),
                                              );
                                            }).toList(),
                                      onChanged: (value) async {
                                        selectedvariety = null;
                                        _controller.cropVarietyList.clear();
                                        cropid = value.cropId;
                                        debugPrint('crop Id is $cropid');
                                        isNoOfPlantsRequired.value =
                                            value.isNumberOfPlant == 1
                                                ? true
                                                : false;
                                        await _controller
                                            .getcropvariety(value.cropId);
                                        setState(() {});

                                        
                                      },
                                    ),
                                  )),
                          ],
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DropdownButtonHideUnderline(
                              child: DropdownButtonFormField(
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_outlined,
                                ),
                                decoration: InputDecoration(
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                  labelText:
                                      "Select Crop Variety".tr.toString(),
                                  hintStyle: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 15,
                                      fontFamily: "Quicksand"),
                                  contentPadding: const EdgeInsets.all(8),
                                  enabledBorder: blueOutlineinputborder(),
                                  focusedBorder: blueOutlineinputborder(),
                                  border: blueOutlineinputborder(),
                                ),
                                iconEnabledColor: Colors.black,
                                style: const TextStyle(
                                    color: Colors.black,
                                    fontFamily: "Quicksand"),
                                items: _controller.cropVarietyList.isNotEmpty
                                    ? _controller
                                        .cropVarietyList[0].cropVariety!
                                        .map<DropdownMenuItem>((value) {
                                        return DropdownMenuItem(
                                          value: value,
                                          child: Text(
                                            value.cropVarietyName.toString(),
                                          ),
                                        );
                                      }).toList()
                                    : _controller.stateResp
                                        .map<DropdownMenuItem>((value) {
                                        return DropdownMenuItem(
                                          value: value,
                                          child: Text(
                                            value.toString(),
                                          ),
                                        );
                                      }).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    selectedvariety = value.cropVarietyName;
                                  });
                                  cropvarietyid = value.cropVarietyId;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              // width: Get.width * 0.6,
                              child: SizedBox(
                                // height: 50,
                                child: TextFormField(
                                  controller: noofplants,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                        RegExp(r'^\d+\.?\d{0,3}')),
                                  ],
                                  keyboardType: TextInputType.number,
                                  // readOnly: readOnly.value,
                                  validator: (value) {
                                    if (isNoOfPlantsRequired.value) {
                                      return "Please enter no. of Plants".tr;
                                    } else if (value == null || value.isEmpty) {
                                      return null;
                                    } else {
                                      if (!value.isNumericOnly) {
                                        return "It should be number only".tr;
                                      }
                                    }
                                    return null;
                                  },
                                  // controller: street1,
                                  decoration: InputDecoration(
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                    errorBorder: blueOutlineinputborder(),
                                    disabledBorder: blueOutlineinputborder(),
                                    focusedErrorBorder:
                                        blueOutlineinputborder(),
                                    enabledBorder: blueOutlineinputborder(),
                                    focusedBorder: blueOutlineinputborder(),
                                    contentPadding: const EdgeInsets.all(10),
                                    border: blueOutlineinputborder(),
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              // width: Get.width * 0.6,
                              child: SizedBox(
                                // height: 50,
                                child: TextFormField(
                                  readOnly: true,
                                  validator: (value) {
                                    if (value!.isEmpty) {
                                      return "Please select date".tr;
                                    }
                                    return null;
                                  },
                                  onTap: () async {
                                    DateTime? pickedDate = await showDatePicker(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime(1940),
                                        //DateTime.now() - not to allow to choose before today.
                                        lastDate: DateTime.now());

                                    if (pickedDate != null) {
                                      //pickedDate output format => 2021-03-10 00:00:00.000
                                      String formattedDate =
                                          DateFormat('dd-MMM-yyyy')
                                              .format(pickedDate);

                                      plantationdate.text = formattedDate;
                                    }
                                  },
                                  controller: plantationdate,
                                  decoration: InputDecoration(
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                    errorBorder: blueOutlineinputborder(),
                                    disabledBorder: blueOutlineinputborder(),
                                    focusedErrorBorder:
                                        blueOutlineinputborder(),
                                    suffixIcon:
                                        const Icon(Icons.calendar_month),
                                    enabledBorder: blueOutlineinputborder(),
                                    focusedBorder: blueOutlineinputborder(),
                                    contentPadding: const EdgeInsets.all(10),
                                    border: blueOutlineinputborder(),
                                    labelText: 'Plantation Date'.tr,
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              // width: Get.width * 0.6,
                              child: SizedBox(
                                // height: 50,
                                child: TextFormField(
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                        RegExp(r'^\d+\.?\d{0,3}')),
                                  ],
                                  controller: plantationarea,
                                  keyboardType: TextInputType.number,
                                  // readOnly: readOnly.value,
                                  validator: (value) {
                                    // if (value!.isEmpty) {
                                    //   return Get.locale?.languageCode == "en"
                                    //       ? "${"Please enter".tr} ${"Plantation Area".tr}"
                                    //       : "${"Please".tr} ${"Plantation Area".tr} ${"Enter".tr}";
                                    // }
                                    if (value == null || value.isEmpty) {
                                      debugPrint('I am here');
                                      return null;
                                    } else {
                                      if (!RegExp(r'^\d+(\.\d+)?$')
                                          .hasMatch(value)) {
                                        return "It should be numbers only".tr;
                                      } else if (double.tryParse(value)! >
                                          double.tryParse(widget.acerage)!) {
                                        return "Area should not be greater then actual farmblock area"
                                            .tr;
                                      }
                                    }

                                    return null;
                                  },
                                  decoration: InputDecoration(
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                    errorBorder: blueOutlineinputborder(),
                                    disabledBorder: blueOutlineinputborder(),
                                    focusedErrorBorder:
                                        blueOutlineinputborder(),
                                    enabledBorder: blueOutlineinputborder(),
                                    focusedBorder: blueOutlineinputborder(),
                                    contentPadding: const EdgeInsets.all(10),
                                    border: blueOutlineinputborder(),
                                    labelText: 'Plantation Area'.tr,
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
        ),
      ),
    );
  }
}
