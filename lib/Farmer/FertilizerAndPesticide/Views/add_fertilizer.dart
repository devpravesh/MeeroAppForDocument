import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:meerolink/Farmer/FertilizerAndPesticide/Controller/controller.dart';
import 'package:meerolink/Farmer/FertilizerAndPesticide/Models/farmblock_and_cropvariety.dart';
import 'package:meerolink/Farmer/FertilizerAndPesticide/Services/services.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/widgets/custom_widgets.dart';

import '../../../utils/Widget/button.dart';
import '../../../utils/Widget/tooltipwidget.dart';

class AddFertilizer extends StatelessWidget {
  AddFertilizer({super.key});
  final FertilizerController _controller = Get.find<FertilizerController>();
  final _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    if (_controller.listofFarmblock.isEmpty) {
      _controller.getFarmblockandCrop();
    }
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: customAppBar("Add Fertilizer".tr, isNote: true),
        bottomNavigationBar: SafeArea(
          child: SizedBox(
            height: 65,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: MLButton(
                text: "Submit".tr,
                onTap: () async {
                  // print(_controller.selectedCropVariety.value.cropVarietyName);
                  if (_formKey.currentState!.validate()) {
                    try {
                      _controller.loading(true);

                      /// Function of adding data to database it should be async
                      ///
                      if (_controller.recordType.isEmpty) {
                        DialogUtils.displayToast("Type is required".tr);
                      } else if (_controller.selectedCropVariety.value.id !=
                          null) {
                        await FertilizerServices()
                            .addFertilizer(
                          areacovered: _controller.areaditingController.text,
                          cropvarietyid:
                              _controller.selectedCropVariety.value.id,
                          date: _controller.dateditingController.text,
                          farmblockid:
                              _controller.selectedFarmblock.value.farmBlockId,
                          name: _controller.nameditingController.text,
                          qty: _controller.qtyditingController.text,
                          recordType: _controller.recordType.value,
                          cost: _controller.costeditingController.text,
                        )
                            .then((value) {
                          _controller.cleardata();
                        });
                      } else {
                        DialogUtils.displayToast(
                            "Please select Crop Variety".tr);
                      }

                      ///
                    } finally {
                      _controller.loading(false);
                    }
                  }
                },
              ),
            ),
          ),
        ),
        body: Obx(() => Form(
              key: _formKey,
              child: SizedBox(
                height: Get.height - kBottomNavigationBarHeight,
                width: Get.width,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 20, horizontal: 10),
                        child: Column(
                          children: [
                            DropdownButtonFormField2(
                              decoration: InputDecoration(
                                label: requiredField('Farmblock'),
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                                contentPadding: const EdgeInsets.all(10),
                                border: blueOutlineinputborder(),
                                focusedBorder: blueOutlineinputborder(),
                                enabledBorder: blueOutlineinputborder(),
                              ),
                              items: _controller.listofFarmblock
                                  .map((item) => DropdownMenuItem(
                                        value: item,
                                        child: Text(
                                          item.farmBlockExtension.toString(),
                                          style: const TextStyle(
                                            fontSize: 14,
                                          ),
                                        ),
                                      ))
                                  .toList(),
                              validator: (value) {
                                if (value == null) {
                                  return 'Please select Farmblock.'.tr;
                                }
                                return null;
                              },
                              onChanged: (value) {
                                _controller.selectedFarmblock(value);
                                _controller.selectedCropVariety.value =
                                    CropVariety();
                              },
                              // style: const TextStyle(color: Colors.black),
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            SizedBox(
                              // height: 60,
                              child: DropdownButtonFormField2<CropVariety>(
                                validator: (value) {
                                  if (value == null) {
                                    return "${"Please".tr} ${"Select Crop Variety".tr}";
                                  } else {
                                    return null;
                                  }
                                },
                                decoration: InputDecoration(
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                  contentPadding: const EdgeInsets.all(10),
                                  border: blueOutlineinputborder(),
                                  focusedBorder: blueOutlineinputborder(),
                                  enabledBorder: blueOutlineinputborder(),
                                  label: requiredField('Crop Variety'),
                                ),
                                //icon: const Icon(Icons.keyboard_arrow_down),
                                items: _controller
                                        .selectedFarmblock.value.cropVariety
                                        ?.map<DropdownMenuItem<CropVariety>>(
                                            (item) {
                                      return DropdownMenuItem(
                                        value: item,
                                        child: Text(
                                            item.cropVarietyName.toString()),
                                      );
                                    }).toList() ??
                                    [],
                                onChanged: (newValue) {
                                  _controller.selectedCropVariety.value =
                                      newValue!;
                                },
                                // style: const TextStyle(color: Colors.black),
                              ),
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            Row(
                              children: [
                                Flexible(
                                  child: Radio(
                                      activeColor: MLColors.blue,
                                      // kPrimaryColor,
                                      value: "Fertilizer".tr,
                                      groupValue: _controller.recordType.value,
                                      onChanged: (value) {
                                        _controller.recordType.value = value!;
                                      }),
                                ),
                                Text("Fertilizer".tr),
                                const Spacer(),
                                Flexible(
                                  child: Radio(
                                      activeColor: MLColors.blue,
                                      // activeColor: kPrimaryColor,
                                      value: "Pesticides".tr,
                                      groupValue: _controller.recordType.value,
                                      onChanged: (value) {
                                        _controller.recordType.value = value!;
                                      }),
                                ),
                                Text("Pesticides".tr),
                              ],
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            TextFormField(
                              readOnly: true,
                              onTap: () async {
                                DateTime? pickedDate = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime(1940),
                                    lastDate: DateTime.now());

                                if (pickedDate != null) {
                                  String formattedDate =
                                      DateFormat('yyyy-MM-dd')
                                          .format(pickedDate);
                                  String formattedDate1 =
                                      DateFormat('dd-MMM-yyyy')
                                          .format(pickedDate);

                                  _controller.dateditingController.text =
                                      formattedDate;
                                  _controller.showdateditingController.text =
                                      formattedDate1;
                                }
                              },
                              controller: _controller.showdateditingController,
                              decoration: InputDecoration(
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                  contentPadding: const EdgeInsets.all(10),
                                  hintStyle: const TextStyle(
                                    color: Colors.black,
                                  ),
                                  label: requiredField('Date'),
                                  border: blueOutlineinputborder(),
                                  focusedBorder: blueOutlineinputborder(),
                                  enabledBorder: blueOutlineinputborder(),
                                  suffixIcon: const Icon(Icons.calendar_month)),
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return 'Please select date'.tr;
                                } else {
                                  return null;
                                }
                              },
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            TextFormField(
                              controller: _controller.nameditingController,
                              decoration: InputDecoration(
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                  contentPadding: const EdgeInsets.all(10),
                                  hintStyle: const TextStyle(
                                    color: Colors.black,
                                  ),
                                  label: requiredField(
                                      _controller.recordType.value ==
                                              "Fertilizer".tr
                                          ? "Fertilizer Name".tr
                                          : "PesticidesName".tr),
                                  //  _controller.recordType.value ==
                                  //         "Fertilizer".tr
                                  //     ? "Fertilizer Name".tr
                                  //     : "PesticidesName".tr,
                                  border: blueOutlineinputborder(),
                                  focusedBorder: blueOutlineinputborder(),
                                  enabledBorder: blueOutlineinputborder()),
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return _controller.recordType.value ==
                                          "Fertilizer".tr
                                      ? 'Please enter fertilizer name'.tr
                                      : "Please enter pesticides name".tr;
                                } else {
                                  return null;
                                }
                              },
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            TextFormField(
                              controller: _controller.areaditingController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d+\.?\d{0,3}')),
                              ],
                              decoration: InputDecoration(
                                  suffixIcon: toolTipsForNumber,
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                  contentPadding: const EdgeInsets.all(10),
                                  hintStyle: const TextStyle(
                                    color: Colors.black,
                                  ),
                                  label:
                                      requiredField('Area Covered (in Acre)'),
                                  border: blueOutlineinputborder(),
                                  focusedBorder: blueOutlineinputborder(),
                                  enabledBorder: blueOutlineinputborder()),
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return 'Please enter area covered'.tr;
                                } else if (double.tryParse(value) != null &&
                                    double.tryParse(_controller
                                            .selectedFarmblock
                                            .value
                                            .acerage!) !=
                                        null) {
                                  double parsedValue = double.tryParse(value)!;
                                  double parsedAcerage = double.tryParse(
                                      _controller
                                          .selectedFarmblock.value.acerage!)!;
                                  if (parsedValue > parsedAcerage) {
                                    return "Acre should not be greater than actual area"
                                        .tr;
                                  } else {
                                    return null;
                                  }
                                } else {
                                  return null;
                                }
                              },
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            SizedBox(
                              child: TextFormField(
                                keyboardType: TextInputType.number,
                                controller: _controller.qtyditingController,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d+\.?\d{0,3}')),
                                ],
                                decoration: InputDecoration(
                                    suffixIcon: toolTipsForNumber,
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                    contentPadding: const EdgeInsets.all(10),
                                    hintStyle: const TextStyle(
                                      color: Colors.black,
                                    ),
                                    label: requiredField(
                                        _controller.recordType.value ==
                                                "Fertilizer".tr
                                            ? "QuantityOfFertilizer".tr
                                            : "QuantityOfPesticides".tr),

                                    // _controller.recordType.value ==
                                    //         "Fertilizer".tr
                                    //     ? "QuantityOfFertilizer".tr
                                    //     : "QuantityOfPesticides".tr,
                                    border: blueOutlineinputborder(),
                                    focusedBorder: blueOutlineinputborder(),
                                    enabledBorder: blueOutlineinputborder()),
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return 'Please enter quantity'.tr;
                                  } else {
                                    return null;
                                  }
                                },
                              ),
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            TextFormField(
                              keyboardType: TextInputType.number,
                              controller: _controller.costeditingController,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d+\.?\d{0,3}')),
                              ],
                              decoration: InputDecoration(
                                  suffixIcon: toolTipsForNumber,
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                  contentPadding: const EdgeInsets.all(10),
                                  hintStyle: const TextStyle(
                                    color: Colors.black,
                                  ),
                                  labelText: 'cost'.tr,
                                  // _controller.recordType.value ==
                                  //         "Fertilizer".tr
                                  //     ? "QuantityOfFertilizer".tr
                                  //     : "QuantityOfPesticides".tr,
                                  border: blueOutlineinputborder(),
                                  focusedBorder: blueOutlineinputborder(),
                                  enabledBorder: blueOutlineinputborder()),
                              // validator: (value) {
                              //   if (value!.isEmpty) {
                              //     return 'Please enter quantity'.tr;
                              //   } else {
                              //     return null;
                              //   }
                              // },
                            ),
                          ],
                        ),
                      ),
                      _controller.loading.value
                          ? const LoadingBackgroungBox()
                          : const SizedBox.shrink(),
                    ],
                  ),
                ),
              ),
            )),
      ),
    );
  }
}
