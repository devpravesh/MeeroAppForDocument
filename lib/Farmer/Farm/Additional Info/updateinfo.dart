import 'package:meerolink/FPO/widgets/formtextfield.dart';
import 'package:meerolink/Farmer/services/farm_services.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants.dart';

class UpdateAdditionalInfoScreen extends StatefulWidget {
  const UpdateAdditionalInfoScreen({
    this.responseData,
    super.key,
  });
  final responseData;
  @override
  State<UpdateAdditionalInfoScreen> createState() =>
      _UpdateAdditionalInfoScreenState();
}

class _UpdateAdditionalInfoScreenState
    extends State<UpdateAdditionalInfoScreen> {
  final TextEditingController additionalBusinessController =
      TextEditingController();
  final TextEditingController giNoController = TextEditingController();
  final TextEditingController salesOfProduceController =
      TextEditingController();
  final TextEditingController sourceOfProcurementController =
      TextEditingController();
  final TextEditingController procurementCostController =
      TextEditingController();
  final TextEditingController reference1Controller = TextEditingController();
  final TextEditingController reference2Controller = TextEditingController();

  int? selectedAgricultureId;
  var agricultureTypes;
  var isProduceExported = "Yes";
  @override
  void initState() {
    super.initState();
    getAdditionalInfoFromServer();
    assignvalue();
  }

  assignvalue() {
    if (widget.responseData != null) {
      var resp = widget.responseData['data'];
      additionalBusinessController.text = resp['additionalBusiness'] ?? "";
      giNoController.text = resp['giNo'] ?? "";
      salesOfProduceController.text = resp['salesOfProduce'] ?? "";
      sourceOfProcurementController.text = resp['sourceOfProcurement'] ?? "";
      procurementCostController.text = resp['procurementCost'] ?? "";
      isProduceExported = resp["isProduceExported"] == 1 ? "Yes" : "No";
      selectedAgricultureId = resp['typeOfAgricultureId'];
      reference1Controller.text = resp['reference1'] ?? "";
      reference2Controller.text = resp['reference2'] ?? "";
    }
    print(widget.responseData);
  }

  var isLoading = true.obs;
  getAdditionalInfoFromServer() async {
    isLoading(true);
    var resp = await FarmServices().getListForAdditionalInfo();
    if (resp != null && resp["data"] != null) {
      // Ensure no duplicates and create DropdownMenuItems
      agricultureTypes = resp["data"]
          .map<DropdownMenuItem<int>>((item) {
            return DropdownMenuItem<int>(
              value: item["id"],
              child: Text(item["title"].toString()),
            );
          })
          .toSet()
          .toList();
      if (selectedAgricultureId == null ||
          !resp["data"].any((item) => item["id"] == selectedAgricultureId)) {
        selectedAgricultureId =
            resp["data"].first["id"]; // Set to first valid option
      }
    }

    isLoading(false);
  }

  var isUpdating = false.obs;
  void updateAdditionalInfo() async {
    if (key.currentState!.validate()) {
      key.currentState?.save();
      isUpdating(true);
      await FarmServices().storeFarmerAdditionalInfo(
        additionalBuss: additionalBusinessController.text,
        giNo: giNoController.text,
        salesOfp: salesOfProduceController.text,
        srcOfP: sourceOfProcurementController.text,
        pCost: procurementCostController.text,
        isproduceExp: isProduceExported == "Yes" ? 1 : 0,
        typeofAggId: selectedAgricultureId,
        ref1: reference1Controller.text,
        ref2: reference2Controller.text,
      );
      isUpdating(false);
    }
  }

  final key = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
          appBar:
              customAppBar("updateAdditionalInfoScreenTitle".tr, isNote: true),
          body: Obx(
            () => isLoading.value
                ? const LoadingBox()
                : Stack(
                    children: [
                      SingleChildScrollView(
                        padding: const EdgeInsets.all(16.0),
                        child: Form(
                          key: key,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              Formtextfield(
                                "additionalBusiness".tr,
                                additionalBusinessController,
                                isRequired: false,
                              ),
                              const SizedBox(
                                height: 20,
                              ),
                              Formtextfield("GI No. : ".tr, giNoController,
                                  isRequired: false),
                              const SizedBox(
                                height: 20,
                              ),

                              DropdownButtonFormField(
                                decoration: InputDecoration(
                                  contentPadding: const EdgeInsets.symmetric(
                                      vertical: 15, horizontal: 10),
                                  label: Text(
                                    "typeOfAgriculture".tr,
                                  ),
                                  border: blueOutlineinputborder(),
                                  focusedBorder: blueOutlineinputborder(),
                                  enabledBorder: blueOutlineinputborder(),
                                ),
                                value: selectedAgricultureId,
                                onChanged: (newValue) {
                                  setState(() {
                                    selectedAgricultureId = newValue;
                                  });
                                },
                                items: agricultureTypes,
                              ),
                              const SizedBox(
                                height: 20,
                              ),

                              DropdownButtonFormField(
                                decoration: InputDecoration(
                                  contentPadding: const EdgeInsets.symmetric(
                                      vertical: 15, horizontal: 10),
                                  label: Text(
                                    "isProduceExported".tr,
                                  ),
                                  border: blueOutlineinputborder(),
                                  focusedBorder: blueOutlineinputborder(),
                                  enabledBorder: blueOutlineinputborder(),
                                ),
                                value: isProduceExported,
                                onChanged: (newValue) {
                                  setState(() {
                                    isProduceExported = newValue!;
                                  });
                                },
                                items:
                                    <String>['Yes', 'No'].map((String option) {
                                  return DropdownMenuItem<String>(
                                    value: option,
                                    child: Text(option),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(
                                height: 10,
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                child: Formtextfield(
                                  "salesOfProduce".tr,
                                  salesOfProduceController,
                                  isRequired: false,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                child: Formtextfield(
                                  "sourceOfProcurement".tr,
                                  sourceOfProcurementController,
                                  isRequired: false,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                child: Formtextfield(
                                  "procurementCost".tr,
                                  procurementCostController,
                                  isRequired: false,
                                  inputType: InputType.number,
                                  isNumberInput: true,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                child: Formtextfield(
                                  "reference1".tr,
                                  reference1Controller,
                                  isRequired: false,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                child: Formtextfield(
                                  "reference2".tr,
                                  reference2Controller,
                                  isRequired: false,
                                ),
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                width: Get.width,
                                child: MLButton(
                                  onTap: updateAdditionalInfo,
                                  text: "Update".tr,
                                ),
                              ),
                              const SizedBox(height: 20),

                              // ElevatedButton(
                              //   onPressed: updateAdditionalInfo,
                              //   child: const Text("Update"),
                              // ),
                            ],
                          ),
                        ),
                      ),
                      if (isUpdating.value) const LoadingBackgroungBox()
                    ],
                  ),
          )),
    );
  }
}
