import 'dart:developer';

import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/Widget/tooltipwidget.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controller.dart';

class AddFarmerPackaging extends StatefulWidget {
  const AddFarmerPackaging({super.key});

  @override
  State<AddFarmerPackaging> createState() => _AddFarmerPackagingState();
}

class _AddFarmerPackagingState extends State<AddFarmerPackaging> {
  final formGlobalKey = GlobalKey<FormState>();
  final _controller = Get.find<FarmerPackagingController>();
  @override
  void initState() {
    super.initState();
    _controller.getFPOForFarmerPackaging();
  }

  TextEditingController fromdate = TextEditingController();
  TextEditingController expirydate = TextEditingController();
  TextEditingController ripeningDateController = TextEditingController();
  TextEditingController batchOrSlotNoController = TextEditingController();

  var cropId;
  var farmerId;
  var farmblockid;
  var companyId;
  var selectedfield;
  var selectedcropvariery;
  var selectedcropvarieryid;
  var selectedpackhouseid;
  var formatedExpirydateforapi;
  var formatedripeningDateforapi;
  var formateddateforapi;
  var cropExpiryDate = 0;
  @override
  void dispose() {
    _controller.fromscansrnoencodedvalue.clear();
    _controller.toscansrnoencodedvalue.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // print(cropExpiryDate);
    return Scaffold(
        backgroundColor: Colors.white,
        // resizeToAvoidBottomInset: false,
        appBar: customAppBar("Add Stickering".tr, isNote: true),
        body: Obx(
          () => Form(
            key: formGlobalKey,
            child: SingleChildScrollView(
                child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    DropdownButtonHideUnderline(
                      child: DropdownButtonFormField(
                        isExpanded: true,
                        validator: (value) {
                          if (value == null) {
                            return "Select FPO".tr;
                          } else {
                            return null;
                          }
                        },
                        decoration: InputDecoration(
                            hoverColor: Colors.red,
                            prefixIcon: const Icon(Icons.person_outlined),
                            labelText: "FPO".tr,
                            border: blueOutlineinputborder(),
                            focusedErrorBorder: blueOutlineinputborder(),
                            errorBorder: blueOutlineinputborder(),
                            enabledBorder: blueOutlineinputborder(),
                            focusedBorder: blueOutlineinputborder(),
                            hintText: "Select FPO".tr,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            alignLabelWithHint: true),
                        // value: selectedfarmer,
                        items:
                            _controller.fPOForFarmerPackagingList.map((value) {
                          return DropdownMenuItem(
                            value: value,
                            child: Text(value.title ?? ""),
                          );
                        }).toList(),
                        onChanged: (newValue) async {
                          companyId = newValue!.id;
                          _controller.cropList(newValue.crops);
                          _controller.packhouseList(newValue.packhouse);
                        },
                        style: const TextStyle(color: Colors.black),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    DropdownButtonHideUnderline(
                      child: DropdownButtonFormField(
                        validator: (value) {
                          if (value == null) {
                            return "Select Crop".tr;
                          } else {
                            return null;
                          }
                        },
                        decoration: InputDecoration(
                            labelText: "Crop".tr,
                            hintText: "Select Crop".tr,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            prefixIcon: const Icon(Icons.grass_sharp),
                            border: blueOutlineinputborder(),
                            focusedErrorBorder: blueOutlineinputborder(),
                            errorBorder: blueOutlineinputborder(),
                            enabledBorder: blueOutlineinputborder(),
                            focusedBorder: blueOutlineinputborder(),
                            alignLabelWithHint: true),
                        // value: selectedcrop,
                        items: _controller.cropList.map((map) {
                          return DropdownMenuItem(
                            value: map,
                            child: Text(map.cropName ?? ""),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          selectedcropvariery = null;
                          _controller.selectedCropVarietyForDropDwon = null;
                          cropId = newValue!.cropId;
                          _controller.cropVarietyList(newValue.cropvariety);
                          setState(() {});
                        },
                        style: const TextStyle(color: Colors.black),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    SizedBox(
                      height: 60,
                      child: InputDecorator(
                        decoration: InputDecoration(
                            // hintText: "Select Crop Variety".tr,
                            prefixIcon: const Icon(Icons.spa_outlined),
                            labelText: "Crop Variety".tr,
                            border: blueOutlineinputborder(),
                            focusedErrorBorder: blueOutlineinputborder(),
                            errorBorder: blueOutlineinputborder(),
                            enabledBorder: blueOutlineinputborder(),
                            focusedBorder: blueOutlineinputborder(),
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            alignLabelWithHint: true),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton(
                            value: _controller.selectedCropVarietyForDropDwon,
                            hint: Text(
                              "Select Crop Variety".tr,
                              style: Theme.of(context)
                                  .inputDecorationTheme
                                  .hintStyle,
                            ),
                            items: _controller.cropVarietyList.map((items) {
                              return DropdownMenuItem(
                                value: items,
                                child: Text(items.cropVarietyName ?? ""),
                              );
                            }).toList(),
                            onChanged: (newValue) {
                              _controller.selectedCropVarietyForDropDwon =
                                  newValue;
                              selectedcropvarieryid = newValue?.cropVarietyId;
                              selectedcropvariery = newValue?.cropVarietyId;
                              cropExpiryDate = newValue!.expiryDay ?? 0;
                              setState(() {});
                            },
                            style: const TextStyle(color: Colors.black),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    DropdownButtonHideUnderline(
                      child: DropdownButtonFormField(
                        isExpanded: true,
                        validator: (value) {
                          if (value == null) {
                            return "Select Packhouse".tr;
                          } else {
                            return null;
                          }
                        },
                        decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.warehouse_outlined),
                            labelText: "Packhouse".tr,
                            border: blueOutlineinputborder(),
                            focusedErrorBorder: blueOutlineinputborder(),
                            errorBorder: blueOutlineinputborder(),
                            enabledBorder: blueOutlineinputborder(),
                            focusedBorder: blueOutlineinputborder(),
                            hintText: "Select Packhouse".tr,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            alignLabelWithHint: true),
                        //     value: selectedpackhouseid,
                        items:
                            //_controller.farmerCropAndPackhouseResponse[0].packhouses
                            _controller.packhouseList.map((map) {
                          return DropdownMenuItem(
                            value: map.packhouseId,
                            child: Text(map.packhouseName ?? ""),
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
                    SizedBox(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButtonFormField(
                          validator: (value) {
                            if (value == null) {
                              return "Select FarmBlock".tr;
                            } else {
                              return null;
                            }
                          },
                          decoration: InputDecoration(
                              labelText: "FarmBlock".tr,
                              prefixIcon: const Icon(Icons.solar_power),
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              hintText: "Select FarmBlock".tr,
                              border: blueOutlineinputborder(),
                              focusedErrorBorder: blueOutlineinputborder(),
                              errorBorder: blueOutlineinputborder(),
                              enabledBorder: blueOutlineinputborder(),
                              focusedBorder: blueOutlineinputborder(),
                              alignLabelWithHint: true),

                          //  value: selectedfield,

                          items: _controller.farmblockForFarmerPackagingList
                              .map((map) {
                            return DropdownMenuItem(
                              value: map.farmBlockId,
                              child: Text(map.farmBlockExtension ?? ""),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            farmblockid = newValue;
                            selectedfield = newValue;
                          },
                          style: const TextStyle(color: Colors.black),
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    TextFormField(
                      controller: fromdate,
                      validator: (value) {
                        if (fromdate.text == '') {
                          return "Select Date".tr;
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
                            lastDate: DateTime.now());

                        if (pickedDate != null) {
                          print(
                              pickedDate); //pickedDate output format => 2021-03-10 00:00:00.000
                          String formattedDate =
                              DateFormat('dd-MMM-yyyy').format(pickedDate);
                          String formattedDateforapi =
                              DateFormat('yyyy-MM-dd').format(pickedDate);
                          print(formattedDateforapi);
                          formateddateforapi = formattedDateforapi;
                          fromdate.text = formattedDate;
                        }
                      },
                      readOnly: true,
                      decoration: InputDecoration(
                          // enabled: false,
                          prefixIcon: const Icon(Icons.date_range_outlined),
                          labelText: "Package Date".tr,
                          hintText: "Select Date".tr,
                          floatingLabelBehavior: FloatingLabelBehavior.always,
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
                          return "Select Date".tr;
                        } else {
                          return null;
                        }
                      },
                      onTap: () async {
                        DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate:
                                DateTime.now().add(const Duration(days: 1)),
                            firstDate:
                                DateTime.now().add(const Duration(days: 1)),
                            //DateTime.now() - not to allow to choose before today.
                            lastDate: DateTime(2040));

                        if (pickedDate != null) {
                          //pickedDate output format => 2021-03-10 00:00:00.000
                          String formattedDate =
                              DateFormat('dd-MMM-yyyy').format(pickedDate);
                          String formattedDateforapi =
                              DateFormat('yyyy-MM-dd').format(pickedDate);
                          // print(formattedDateforapi);
                          formatedripeningDateforapi = formattedDateforapi;
                          //formatted date output using intl package =>  2021-03-16
                          ripeningDateController.text = formattedDate;
                        }
                      },
                      readOnly: true,
                      decoration: InputDecoration(
                          // enabled: false,
                          prefixIcon: const Icon(Icons.date_range_outlined),
                          labelText: "ExpectedRipeningDate".tr,
                          hintText: "Select Date".tr,
                          floatingLabelBehavior: FloatingLabelBehavior.always,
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
                      controller: expirydate,
                      validator: (value) {
                        if (cropExpiryDate == 0) {
                          return null;
                        }
                        if (cropExpiryDate > 0) {
                          if (formateddateforapi == null) {
                            return Get.locale?.languageCode == "en"
                                ? "${"Select".tr} ${"Package Date".tr}"
                                : "${"Package Date".tr} ${"Select".tr}";
                          }
                          if (formatedExpirydateforapi == null) {
                            return "Select Date".tr;
                          }
                          if (DateTime.parse(formatedExpirydateforapi).isBefore(
                              DateTime.parse(formateddateforapi)
                                  .add(Duration(days: cropExpiryDate + 1)))) {
                            return "Expirydatecannotbelessthan@daydays"
                                .trParams({"day": cropExpiryDate.toString()});
                          }
                          // }
                        }
                        return null;
                      },
                      onTap: () async {
                        DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(DateTime.now().year + 1));

                        if (pickedDate != null) {
                          print(
                              pickedDate); //pickedDate output format => 2021-03-10 00:00:00.000
                          String formattedDate =
                              DateFormat('dd-MMM-yyyy').format(pickedDate);
                          String formattedDateforapi =
                              DateFormat('yyyy-MM-dd').format(pickedDate);
                          print(formattedDateforapi);
                          formatedExpirydateforapi = formattedDateforapi;
                          //formatted date output using intl package =>  2021-03-16
                          expirydate.text = formattedDate;
                        }
                      },
                      readOnly: true,
                      decoration: InputDecoration(
                          suffixIcon: cropExpiryDate > 0
                              ? toolTipsForExpiryDate(
                                  "Expirydatecannotbelessthan@daydays".trParams(
                                      {"day": cropExpiryDate.toString()}))
                              : null,
                          // enabled: false,
                          prefixIcon: const Icon(Icons.date_range_outlined),
                          labelText: "ExpiryDate".tr,
                          hintText: "Select Date".tr,
                          floatingLabelBehavior: FloatingLabelBehavior.always,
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
                      maxLength: 15,
                      controller: batchOrSlotNoController,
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
                          hintText: "Batch/Slot No.".tr,
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          alignLabelWithHint: true),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    TextFormField(
                      readOnly: true,
                      validator: (value) {
                        if (value == null ||
                            _controller.fromscansrnoencodedvalue.text.isEmpty) {
                          return "Scan Qr".tr;
                        } else {
                          return null;
                        }
                      },
                      controller: _controller.fromscansrnoencodedvalue,
                      onTap: () {
                        _controller.openmodal(context, false);
                      },
                      decoration: InputDecoration(

                          // enabled: false,
                          prefixIcon: const Icon(Icons.qr_code_2_outlined),
                          labelText: "From SR No.".tr,
                          hintText: "Scan QR".tr,
                          floatingLabelBehavior: FloatingLabelBehavior.always,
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
                            _controller.toscansrnoencodedvalue.text.isEmpty) {
                          return "Scan QR".tr;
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
                          prefixIcon: const Icon(Icons.qr_code_2_outlined),
                          labelText: "To SR No.".tr,
                          hintText: "Scan QR".tr,
                          floatingLabelBehavior: FloatingLabelBehavior.always,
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
                                      borderRadius: BorderRadius.circular(15)),
                                  backgroundColor: MSColors.msg),
                              onPressed: _controller.isPackagingLoading.value
                                  ? null
                                  : () {
                                      print(cropExpiryDate.toString());
                                      // print("$formatedExpirydateforapi");
                                      if (formGlobalKey.currentState!
                                          .validate()) {
                                        //  formGlobalKey.currentState!.save();
                                        // print("validate");
                                        if (_controller.toscansrnoencodedvalue
                                                .text.isNotEmpty &&
                                            _controller.fromscansrnoencodedvalue
                                                .text.isNotEmpty) {
                                          _controller.addPackaging(
                                              cropid: cropId,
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
                                                  formatedripeningDateforapi,
                                              companyId: companyId);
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
                                  child: _controller.isPackagingLoading.value
                                      ? const CustomCircularProgressIndicator()
                                      : Text(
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
