import 'dart:developer';

import 'package:meerolink/Stickering/controller/controller.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../utils/colors.dart';

class AddstickeringPage extends StatefulWidget {
  const AddstickeringPage({super.key});

  @override
  State<AddstickeringPage> createState() => _AddstickeringPageState();
}

class _AddstickeringPageState extends State<AddstickeringPage> {
  var dropDownButtonStyle = const InputDecoration(
      fillColor: Colors.white,
      filled: true,
      suffixIconConstraints: BoxConstraints(),
      contentPadding: EdgeInsets.only(left: 5, top: 15, bottom: 15, right: 5),
      focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: MLColors.newAppBarColor)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: MLColors.newAppBarColor)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: MLColors.newAppBarColor)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: MLColors.newAppBarColor)));
  TextEditingController fromdate = TextEditingController();
  TextEditingController expirydate = TextEditingController();
  TextEditingController ripeningDateController = TextEditingController();
  TextEditingController batchOrSlotNoController = TextEditingController();

  var selectedFarmerIndex = [].obs;
  var selectedcrops = [].obs;
  final StickeringController _controller = Get.find<StickeringController>();
  var cropId;
  var farmerId;
  var farmblockid;
  var selectedfield;
  var selectedcropvariery;
  var selectedcropvarieryid;
  var selectedpackhouseid;
  var formatedExpirydateforapi;
  var formatedripeningDateforapi;
  var formateddateforapi;
  var selectedfieldindex = 0.obs;

  final formGlobalKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.fromscansrnoencodedvalue.clear();
    _controller.toscansrnoencodedvalue.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        // resizeToAvoidBottomInset: false,
        appBar: customAppBar("Add Stickering".tr, isNote: true),
        body: Obx(
          () => _controller.farmerCropAndPackhouseResponse[0].farmers.isEmpty
              ? Center(
                  child: Text(
                      "Basic Data Not Available So You cannot Add Stickering"
                          .tr),
                )
              : Form(
                  key: formGlobalKey,
                  child: SingleChildScrollView(
                      child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 15, vertical: 15),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          DropdownButtonHideUnderline(
                            child: DropdownButtonFormField(
                              validator: (value) {
                                if (value == null) {
                                  return "${"Please".tr} ${"Select Farmer".tr}";
                                } else {
                                  return null;
                                }
                              },
                              decoration: InputDecoration(
                                  hoverColor: Colors.red,
                                  prefixIcon: const Icon(Icons.person_outlined),
                                  labelText: "Farmer".tr,
                                  border: blueOutlineinputborder(),
                                  focusedErrorBorder: blueOutlineinputborder(),
                                  errorBorder: blueOutlineinputborder(),
                                  enabledBorder: blueOutlineinputborder(),
                                  focusedBorder: blueOutlineinputborder(),
                                  hintText: "Select Farmer".tr,
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                  alignLabelWithHint: true),
                              // value: selectedfarmer,
                              items: _controller
                                  .farmerCropAndPackhouseResponse[0].farmers
                                  .map((map) {
                                return DropdownMenuItem(
                                  value: map,
                                  child: Text(
                                      '${map.salutation} ${map.firstName} ${map.middleName} ${map.lastName}'
                                          .toString()),
                                );
                              }).toList(),
                              onChanged: (newValue) {
                                // fielditems.assign(newValue);
                                farmerId = newValue!.farmerId;
                                selectedfield = null;
                                // setState(() {
                                selectedFarmerIndex.value = [];
                                selectedfieldindex.value = _controller
                                    .farmerCropAndPackhouseResponse[0].farmers
                                    .indexOf(newValue);
                                setState(() {});
                                selectedFarmerIndex.value = newValue.farmblocks;

                                log(selectedFarmerIndex.toString(),
                                    name: "farmblock");
                                // });
                              },
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          SizedBox(
                            child: DropdownButtonHideUnderline(
                              child: DropdownButtonFormField(
                                validator: (value) {
                                  if (value == null) {
                                    return "${"Please".tr} ${"Select Field".tr}";
                                  } else {
                                    return null;
                                  }
                                },
                                decoration: InputDecoration(
                                    labelText: "Field".tr,
                                    prefixIcon: const Icon(Icons.solar_power),
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                    hintText: "Select Field".tr,
                                    border: blueOutlineinputborder(),
                                    focusedErrorBorder:
                                        blueOutlineinputborder(),
                                    errorBorder: blueOutlineinputborder(),
                                    enabledBorder: blueOutlineinputborder(),
                                    focusedBorder: blueOutlineinputborder(),
                                    alignLabelWithHint: true),

                                value: selectedfield,
                                //
                                items: _controller
                                    .farmerCropAndPackhouseResponse[0]
                                    .farmers[selectedfieldindex.value]
                                    .farmblocks
                                    .map<DropdownMenuItem>((map) {
                                  return DropdownMenuItem(
                                    value: map.farmBlockId,
                                    child:
                                        Text(map.farmBlockExtension.toString()),
                                  );
                                }).toList(),
                                onChanged: (var newValue) {
                                  setState(() {
                                    farmblockid = newValue;
                                    selectedfield = newValue;
                                  });
                                  // selectedfieldindex
                                  // log(newValue!['farmBlockId'].toString());
                                },
                                style: const TextStyle(color: Colors.black),
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          DropdownButtonHideUnderline(
                            child: DropdownButtonFormField(
                              validator: (value) {
                                if (value == null) {
                                  return "${"Please".tr} ${"Select Crop".tr}";
                                } else {
                                  return null;
                                }
                              },
                              decoration: InputDecoration(
                                  labelText: "Crop".tr,
                                  hintText: "Select Crop".tr,
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                  prefixIcon: const Icon(Icons.grass_sharp),
                                  border: blueOutlineinputborder(),
                                  focusedErrorBorder: blueOutlineinputborder(),
                                  errorBorder: blueOutlineinputborder(),
                                  enabledBorder: blueOutlineinputborder(),
                                  focusedBorder: blueOutlineinputborder(),
                                  alignLabelWithHint: true),
                              // value: selectedcrop,
                              items: _controller
                                  .farmerCropAndPackhouseResponse[0].crops
                                  .map((map) {
                                return DropdownMenuItem(
                                  value: map,
                                  child: Text(map.cropName.toString()),
                                );
                              }).toList(),
                              onChanged: (newValue) {
                                selectedcropvariery = null;
                                cropId = newValue!.cropId;
                                selectedcrops.value = newValue.cropvariety;
                              },
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          SizedBox(
                            // height: 60,
                            child: DropdownButtonHideUnderline(
                              child: DropdownButtonFormField(
                                validator: (value) {
                                  if (value == null) {
                                    return "Select Crop Variety".tr;
                                  } else {
                                    return null;
                                  }
                                },
                                decoration: InputDecoration(
                                    hintText: "Crop Variety".tr,
                                    prefixIcon: const Icon(Icons.spa_outlined),
                                    labelText: "Crop Variety".tr,
                                    border: blueOutlineinputborder(),
                                    focusedErrorBorder:
                                        blueOutlineinputborder(),
                                    errorBorder: blueOutlineinputborder(),
                                    enabledBorder: blueOutlineinputborder(),
                                    focusedBorder: blueOutlineinputborder(),
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                    alignLabelWithHint: true),
                                value: selectedcropvariery,
                                items: selectedcrops
                                    .map<DropdownMenuItem>((items) {
                                  return DropdownMenuItem(
                                    value: items.cropVarietyId,
                                    child:
                                        Text(items.cropVarietyName.toString()),
                                  );
                                }).toList(),
                                onChanged: (newValue) {
                                  setState(() {
                                    selectedcropvarieryid = newValue;
                                    selectedcropvariery = newValue;
                                  });
                                },
                                style: const TextStyle(color: Colors.black),
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          DropdownButtonHideUnderline(
                            child: DropdownButtonFormField(
                              validator: (value) {
                                if (value == null) {
                                  return "${"Please".tr} ${"Select Packhouse".tr}";
                                } else {
                                  return null;
                                }
                              },
                              decoration: InputDecoration(
                                  prefixIcon:
                                      const Icon(Icons.warehouse_outlined),
                                  labelText: "Packhouse".tr,
                                  border: blueOutlineinputborder(),
                                  focusedErrorBorder: blueOutlineinputborder(),
                                  errorBorder: blueOutlineinputborder(),
                                  enabledBorder: blueOutlineinputborder(),
                                  focusedBorder: blueOutlineinputborder(),
                                  hintText: "Select Packhouse".tr,
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                  alignLabelWithHint: true),
                              value: selectedpackhouseid,
                              items: _controller
                                  .farmerCropAndPackhouseResponse[0].packhouses
                                  .map((map) {
                                return DropdownMenuItem(
                                  value: map.packhouseId,
                                  child: Text(map.packhouseName.toString()),
                                );
                              }).toList(),
                              onChanged: (newValue) {
                                selectedpackhouseid = newValue;
                              },
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            controller: fromdate,
                            validator: (value) {
                              if (fromdate.text == '') {
                                return "${"Please".tr} ${"Select Date".tr}";
                              } else {
                                return null;
                              }
                            },
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(2023),
                                  //DateTime.now() - not to allow to choose before today.
                                  lastDate: DateTime(2025));

                              if (pickedDate != null) {
                                print(
                                    pickedDate); //pickedDate output format => 2021-03-10 00:00:00.000
                                String formattedDate = DateFormat('dd-MMM-yyyy')
                                    .format(pickedDate);
                                String formattedDateforapi =
                                    DateFormat('yyyy-MM-dd').format(pickedDate);
                                print(formattedDateforapi);
                                formateddateforapi = formattedDateforapi;
                                //formatted date output using intl package =>  2021-03-16
                                fromdate.text = formattedDate;
                              }
                            },
                            readOnly: true,
                            decoration: InputDecoration(
                                // enabled: false,
                                prefixIcon:
                                    const Icon(Icons.date_range_outlined),
                                labelText: "Package Date".tr,
                                hintText: "Select Date".tr,
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                                border: blueOutlineinputborder(),
                                focusedErrorBorder: blueOutlineinputborder(),
                                errorBorder: blueOutlineinputborder(),
                                enabledBorder: blueOutlineinputborder(),
                                focusedBorder: blueOutlineinputborder(),
                                alignLabelWithHint: true),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            controller: ripeningDateController,
                            validator: (value) {
                              if (ripeningDateController.text == '') {
                                return "${"Please".tr} ${"Select Date".tr}";
                              } else {
                                return null;
                              }
                            },
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(2023),
                                  //DateTime.now() - not to allow to choose before today.
                                  lastDate: DateTime(2025));

                              if (pickedDate != null) {
                                print(
                                    pickedDate); //pickedDate output format => 2021-03-10 00:00:00.000
                                String formattedDate = DateFormat('dd-MMM-yyyy')
                                    .format(pickedDate);
                                String formattedDateforapi =
                                    DateFormat('yyyy-MM-dd').format(pickedDate);
                                print(formattedDateforapi);
                                formatedripeningDateforapi =
                                    formattedDateforapi;
                                //formatted date output using intl package =>  2021-03-16
                                ripeningDateController.text = formattedDate;
                              }
                            },
                            readOnly: true,
                            decoration: InputDecoration(
                                // enabled: false,
                                prefixIcon:
                                    const Icon(Icons.date_range_outlined),
                                labelText: "ExpectedRipeningDate".tr,
                                hintText: "Select Date".tr,
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                                border: blueOutlineinputborder(),
                                focusedErrorBorder: blueOutlineinputborder(),
                                errorBorder: blueOutlineinputborder(),
                                enabledBorder: blueOutlineinputborder(),
                                focusedBorder: blueOutlineinputborder(),
                                alignLabelWithHint: true),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            controller: batchOrSlotNoController,
                            maxLength: 15,
                            decoration: InputDecoration(
                                counterText: "",
                                hoverColor: Colors.red,
                                prefixIcon:
                                    const Icon(Icons.confirmation_num_outlined),
                                labelText: "Batch/Slot No.".tr,
                                border: blueOutlineinputborder(),
                                focusedErrorBorder: blueOutlineinputborder(),
                                errorBorder: blueOutlineinputborder(),
                                enabledBorder: blueOutlineinputborder(),
                                focusedBorder: blueOutlineinputborder(),
                                hintText:
                                    "${"Enter".tr} ${"Batch/Slot No.".tr}",
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                                alignLabelWithHint: true),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            controller: expirydate,
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now()
                                      .add(const Duration(days: 1)),
                                  firstDate: DateTime.now()
                                      .add(const Duration(days: 1)),
                                  //DateTime.now() - not to allow to choose before today.
                                  lastDate: DateTime(2040));

                              if (pickedDate != null) {
                                //pickedDate output format => 2021-03-10 00:00:00.000
                                String formattedDate = DateFormat('dd-MMM-yyyy')
                                    .format(pickedDate);
                                String formattedDateforapi =
                                    DateFormat('yyyy-MM-dd').format(pickedDate);
                                // print(formattedDateforapi);
                                formatedExpirydateforapi = formattedDateforapi;
                                //formatted date output using intl package =>  2021-03-16
                                expirydate.text = formattedDate;
                              }
                            },
                            readOnly: true,
                            decoration: InputDecoration(
                                // enabled: false,
                                prefixIcon:
                                    const Icon(Icons.date_range_outlined),
                                labelText: "ExpiryDate".tr,
                                hintText: "Select Date".tr,
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                                border: blueOutlineinputborder(),
                                focusedErrorBorder: blueOutlineinputborder(),
                                errorBorder: blueOutlineinputborder(),
                                enabledBorder: blueOutlineinputborder(),
                                focusedBorder: blueOutlineinputborder(),
                                alignLabelWithHint: true),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            readOnly: true,
                            validator: (value) {
                              if (value == null ||
                                  _controller
                                      .fromscansrnoencodedvalue.text.isEmpty) {
                                return "${"Please".tr} ${"Scan Qr".tr}";
                              } else {
                                return null;
                              }
                            },
                            controller: _controller.fromscansrnoencodedvalue,
                            // :
                            // initialValue: _controller.fromscansrnoencodedvalue.text,
                            // initialValue: "start",
                            onTap: () {
                              _controller.openmodal(context, false);
                            },
                            decoration: InputDecoration(

                                // enabled: false,
                                prefixIcon:
                                    const Icon(Icons.qr_code_2_outlined),
                                labelText: "From SR No.".tr,
                                hintText: "Scan QR".tr,
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                                border: blueOutlineinputborder(),
                                focusedErrorBorder: blueOutlineinputborder(),
                                errorBorder: blueOutlineinputborder(),
                                enabledBorder: blueOutlineinputborder(),
                                focusedBorder: blueOutlineinputborder(),
                                alignLabelWithHint: true),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            readOnly: true,
                            validator: (value) {
                              if (value == null ||
                                  _controller
                                      .toscansrnoencodedvalue.text.isEmpty) {
                                return "${"Please".tr} ${"Scan QR".tr}";
                              } else {
                                return null;
                              }
                            },
                            controller: _controller.toscansrnoencodedvalue,
                            onTap: () {
                              _controller.openmodal(context, true);
                            },
                            decoration: InputDecoration(
                                // enabled: false,
                                prefixIcon:
                                    const Icon(Icons.qr_code_2_outlined),
                                labelText: "To SR No.".tr,
                                hintText: "Scan QR".tr,
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                                border: blueOutlineinputborder(),
                                disabledBorder: blueOutlineinputborder(),
                                focusedErrorBorder: blueOutlineinputborder(),
                                errorBorder: blueOutlineinputborder(),
                                enabledBorder: blueOutlineinputborder(),
                                focusedBorder: blueOutlineinputborder(),
                                alignLabelWithHint: true),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: FilledButton.tonal(
                                    style: FilledButton.styleFrom(
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(15)),
                                        backgroundColor: MSColors.msg),
                                    onPressed: () {
                                      // print("$formatedExpirydateforapi");
                                      if (formGlobalKey.currentState!
                                          .validate()) {
                                        formGlobalKey.currentState!.save();
                                        // print("validate");

                                        if (_controller.toscansrnoencodedvalue
                                                .text.isNotEmpty &&
                                            _controller.fromscansrnoencodedvalue
                                                .text.isNotEmpty) {
                                          _controller.addstickering(
                                              cropid: cropId,
                                              farmerid: farmerId,
                                              farmblockid: farmblockid,
                                              packhouseid: selectedpackhouseid,
                                              cropvarietyid:
                                                  selectedcropvarieryid,
                                              decfromsrno: _controller
                                                  .fromscansrnodecodedvalue,
                                              dectosrno: _controller
                                                  .toscansrnodecodedvalue,
                                              packagingdate: formateddateforapi,
                                              batchOrSlotNo:
                                                  batchOrSlotNoController.text,
                                              expiryDate:
                                                  formatedExpirydateforapi,
                                              ripeningDate:
                                                  formatedripeningDateforapi);
                                        } else {
                                          if (_controller.toscansrnoencodedvalue
                                                  .text.isEmpty &&
                                              _controller
                                                  .fromscansrnoencodedvalue
                                                  .text
                                                  .isEmpty) {
                                            Fluttertoast.showToast(
                                                gravity: ToastGravity.SNACKBAR,
                                                msg:
                                                    "Please Scan Both Sr. No. QR"
                                                        .tr);
                                          } else if (_controller
                                              .fromscansrnoencodedvalue
                                              .text
                                              .isEmpty) {
                                            Fluttertoast.showToast(
                                                gravity: ToastGravity.SNACKBAR,
                                                msg:
                                                    "Please Scan From Sr. No. QR"
                                                        .tr);
                                          } else if (_controller
                                              .toscansrnoencodedvalue
                                              .text
                                              .isEmpty) {
                                            Fluttertoast.showToast(
                                                gravity: ToastGravity.SNACKBAR,
                                                msg: "Please Scan To Sr. No. QR"
                                                    .tr);
                                          }
                                        }
                                      }
                                    },
                                    child: SizedBox(
                                      width: 200,
                                      height: 50,
                                      child: Center(
                                        child: Text(
                                          "Submit".tr.toUpperCase(),
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 15.0),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        ]),
                  )),
                ),
        ));
  }
}
