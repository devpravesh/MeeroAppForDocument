import 'dart:developer';

import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../utils/Widget/button.dart';
import '../utils/Widget/tooltipwidget.dart';
import '../utils/colors.dart';
import '../utils/Widget/view_coords_map.dart';
import 'Controller/farmer_controller.dart';
import 'services/farmer_services.dart';

class AddFarmBlock extends StatefulWidget {
  const AddFarmBlock({super.key});

  @override
  State<AddFarmBlock> createState() => _AddFarmBlockState();
}

class _AddFarmBlockState extends State<AddFarmBlock> {
  final FarmerController _controller = Get.find<FarmerController>();

  @override
  void initState() {
    getSoilIrrigation();
    _controller.calculatedArea.value = 0.0;
    _controller.listOfLatLong!.clear();
    getstate();
    super.initState();
    farmerId = Get.parameters["farmerid"];
  }

  void getSoilIrrigation() async {
    await _controller.getSoilIrrigation();
  }

  var farmerId;

  getstate() async {
    // log(Get.locale!.languageCode, name: "Lang");
    if (_controller.stateResp.isEmpty) {
      await _controller.getstate(1);
      // await _controller.getSoilIrrigation();
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.calculatedArea.value = 0.0;
    _controller.listOfLatLong!.clear();
    super.dispose();
  }

  var selectedcity;
  var selectedpincode;
  var selectedstate;
  TextEditingController sevenByTwelveNo = TextEditingController();
  TextEditingController farmBlockNameController = TextEditingController();
  TextEditingController areaUnderIrrigation = TextEditingController();
  TextEditingController acerage = TextEditingController();
  TextEditingController street1 = TextEditingController();
  TextEditingController street2 = TextEditingController();
  TextEditingController remarkController = TextEditingController();
  var selectedsoiltype;
  var selectedsourceOfWater;
  var irrigationsys;
  TextEditingController drippingspace = TextEditingController();
  // var areaaspergps;
  var cityid;
  var pincodeid;

  final _formKey = GlobalKey<FormState>();
  final RxBool _isLoading = false.obs;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
          appBar: customAppBar("Add Farm Block".tr, isNote: true),
          bottomNavigationBar: Obx(() => !_isLoading.value
              ? SafeArea(
                  child: SizedBox(
                    height: 65,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: MLButton(
                        text: "SUBMIT".tr,
                        onTap: () async {
                          if (_formKey.currentState!.validate()) {
                            try {
                              _isLoading(true);
                              await FarmerServices().addFarmblock(
                                  farmBlockNameController.text,
                                  cityid,
                                  acerage.text,
                                  street1.text,
                                  street2.text,
                                  selectedstate,
                                  pincodeid,
                                  _controller.calculatedArea.value
                                      .toStringAsFixed(2),
                                  selectedsoiltype,
                                  areaUnderIrrigation.text,
                                  sevenByTwelveNo.text,
                                  selectedsourceOfWater,
                                  // irrigationsys,
                                  // drippingspace.text,
                                  _controller.listOfLatLong,
                                  remarkController.text);
                            } catch (e) {
                              logger.d(e);
                            } finally {
                              _isLoading(false);
                            }
                          }
                        },
                      ),
                    ),
                  ),
                )
              : const SizedBox()),
          body: Obx(
            () => Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: SingleChildScrollView(
                    child: Form(
                      // autovalidateMode: AutovalidateMode.onUserInteraction,
                      key: _formKey,
                      child: Column(
                        // mainAxisSize: MainAxisSize.max,
                        children: [
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Expanded(
                                flex: 1,
                                child: Row(
                                  children: [
                                    Text(
                                      "FarmBlockName".tr,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    redstar
                                  ],
                                ),
                              ),
                              //  const Spacer(),
                              Expanded(
                                flex: 2,
                                child: SizedBox(
                                  width: Get.width * 0.6,
                                  child: SizedBox(
                                    // height: 50,
                                    child: TextFormField(
                                      validator: (value) {
                                        if (value!.isEmpty) {
                                          return "PLEASEENTERFARMBLOCKNAME".tr;
                                        } else if (value.endsWith(".")) {
                                          return "valueCannotEndWithDecimal".tr;
                                        }
                                        return null;
                                      },
                                      // inputFormatters: [
                                      //   FilteringTextInputFormatter.allow(
                                      //       RegExp(r'^\d+\.?\d{0,3}')),
                                      // ],
                                      keyboardType: TextInputType.text,
                                      controller: farmBlockNameController,
                                      decoration: InputDecoration(
                                        // suffixIcon: toolTipsForNumber,
                                        contentPadding:
                                            const EdgeInsets.all(10),
                                        floatingLabelBehavior:
                                            FloatingLabelBehavior.always,
                                        // prefix: _buildDropDownButton("Mr."),
                                        border: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                        labelText: 'Enter FarmBlockName'.tr,
                                      ),
                                      style:
                                          const TextStyle(color: Colors.black),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Expanded(
                                flex: 1,
                                child: Row(
                                  children: [
                                    Text(
                                      "Acerage : ".tr,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    redstar
                                  ],
                                ),
                              ),
                              //  const Spacer(),
                              Expanded(
                                flex: 2,
                                child: SizedBox(
                                  width: Get.width * 0.6,
                                  child: SizedBox(
                                    // height: 50,
                                    child: TextFormField(
                                      validator: (value) {
                                        if (value!.isEmpty) {
                                          return "Please enter acerage".tr;
                                        } else if (value.endsWith(".")) {
                                          return "Value cannot end with decimal";
                                        } else if (areaUnderIrrigation
                                            .text.isNotEmpty) {
                                          var value1 = double.parse(
                                              areaUnderIrrigation.text);
                                          var value2 = double.parse(value);
                                          if (value1 > value2) {
                                            return 'acreError'.tr;
                                          } else {
                                            return null;
                                          }
                                        }
                                        return null;
                                      },
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r'^\d+\.?\d{0,3}')),
                                      ],
                                      keyboardType: TextInputType.number,
                                      controller: acerage,
                                      decoration: InputDecoration(
                                        suffixIcon: toolTipsForNumber,
                                        contentPadding:
                                            const EdgeInsets.all(10),
                                        floatingLabelBehavior:
                                            FloatingLabelBehavior.always,
                                        // prefix: _buildDropDownButton("Mr."),
                                        border: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                        labelText: 'Enter acerage'.tr,
                                      ),
                                      style:
                                          const TextStyle(color: Colors.black),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 15,
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Flexible(
                                fit: FlexFit.tight,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Flexible(
                                      fit: FlexFit.tight,
                                      child: Text(
                                        "areaunderIrrigation".tr,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    redstar
                                  ],
                                ),
                              ),
                              const SizedBox(
                                width: 5,
                              ),
                              // const Spacer(),
                              Expanded(
                                flex: 2,
                                child: SizedBox(
                                  width: Get.width * 0.6,
                                  child: SizedBox(
                                    // height: 50,
                                    child: TextFormField(
                                      validator: (value) {
                                        if (value!.isEmpty) {
                                          return Get.locale?.languageCode ==
                                                  "en"
                                              ? "${"Please enter".tr} ${"areaunderirrigation".tr}"
                                              : "${"Please".tr} ${"areaunderirrigation".tr} ${"Enter".tr}";
                                        } else if (value.endsWith('.')) {
                                          return "valueCannotEndWithDecimal".tr;
                                        } else if (acerage.text.isNotEmpty) {
                                          var value1 =
                                              double.parse(acerage.text);
                                          var value2 = double.parse(value);
                                          if (value1 >= value2) {
                                            return null;
                                          } else {
                                            return 'irrigationAreaError'.tr;
                                          }
                                        } else {
                                          return null;
                                        }
                                      },
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r'^\d+\.?\d{0,3}')),
                                      ],
                                      controller: areaUnderIrrigation,
                                      decoration: InputDecoration(
                                        suffixIcon: toolTipsForNumber,
                                        contentPadding:
                                            const EdgeInsets.all(10),
                                        // prefix: _buildDropDownButton("Mr."),
                                        floatingLabelBehavior:
                                            FloatingLabelBehavior.always,
                                        border: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                        labelText: Get.locale ==
                                                const Locale("en")
                                            ? '${"Enter".tr} ${"areaunderirrigation".tr}'
                                            : '${"areaunderirrigation".tr} ${"Enter".tr}',
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "7/12 No.".tr,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              //  const Spacer(),
                              Expanded(
                                flex: 2,
                                child: SizedBox(
                                  width: Get.width * 0.6,
                                  child: SizedBox(
                                    // height: 50,
                                    child: TextFormField(
                                      validator: (value) {
                                        if (value!.isNotEmpty &&
                                            value.endsWith('.')) {
                                          return "valueCannotEndWithDecimal".tr;
                                        }
                                        return null;
                                      },
                                      // keyboardType: TextInputType.number,
                                      // inputFormatters: [
                                      //   FilteringTextInputFormatter.allow(
                                      //       RegExp(r'^\d+\.?\d{0,3}')),
                                      // ],
                                      controller: sevenByTwelveNo,
                                      decoration: InputDecoration(
                                        // suffixIcon: Tooltip(
                                        //   message:
                                        //       'pleaseEnterNumberInEnglishLanguage'
                                        //           .tr,
                                        //   child: const Icon(
                                        //     Icons.info,
                                        //     color: MLColors.blue,
                                        //     size: 20,
                                        //   ),
                                        // ),
                                        contentPadding:
                                            const EdgeInsets.all(10),
                                        // prefix: _buildDropDownButton("Mr."),
                                        floatingLabelBehavior:
                                            FloatingLabelBehavior.always,
                                        border: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                        labelText: Get.locale ==
                                                const Locale("en")
                                            ? '${"Enter".tr} ${"7/12 No.".tr}'
                                            : '${"7/12 No.".tr} ${"Enter".tr}',
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Text(
                                      "Street 1 : ".tr,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    redstar
                                  ],
                                ),
                              ),
                              //const Spacer(),
                              Expanded(
                                flex: 2,
                                child: SizedBox(
                                  width: Get.width * 0.6,
                                  child: SizedBox(
                                    // height: 50,
                                    child: TextFormField(
                                      validator: (value) {
                                        if (value!.isEmpty) {
                                          return "Please enter address".tr;
                                        }
                                        return null;
                                      },
                                      controller: street1,
                                      decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.all(10),
                                        // prefix: _buildDropDownButton("Mr."),
                                        floatingLabelBehavior:
                                            FloatingLabelBehavior.always,
                                        border: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                        labelText: 'Enter Address'.tr,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "Street 2 : ".tr,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              //const Spacer(),
                              Expanded(
                                flex: 2,
                                child: SizedBox(
                                  width: Get.width * 0.6,
                                  child: SizedBox(
                                    // height: 50,
                                    child: TextFormField(
                                      controller: street2,
                                      decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.all(10),

                                        // prefix: _buildDropDownButton("Mr."),
                                        floatingLabelBehavior:
                                            FloatingLabelBehavior.always,

                                        border: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                        labelText: 'Enter Address'.tr,
                                      ),
                                      style: const TextStyle(
                                          color: Colors.black,
                                          fontFamily: "Quicksand"),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Text(
                                      "State : ".tr,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    redstar
                                  ],
                                ),
                              ),
                              //const Spacer(),
                              Expanded(
                                flex: 2,
                                child: SizedBox(
                                  width: Get.width * 0.6,
                                  child: SizedBox(
                                      // height: 50,
                                      child: DropdownButtonHideUnderline(
                                    child: DropdownButtonFormField(
                                      validator: (value) {
                                        if (value == null) {
                                          return "Please select state".tr;
                                        }
                                        return null;
                                      },
                                      // value: state,
                                      decoration: InputDecoration(
                                          floatingLabelBehavior:
                                              FloatingLabelBehavior.always,
                                          contentPadding:
                                              const EdgeInsets.all(8),
                                          border: blueOutlineinputborder(),
                                          enabledBorder:
                                              blueOutlineinputborder(),
                                          focusedBorder:
                                              blueOutlineinputborder(),
                                          errorBorder: blueOutlineinputborder(),
                                          disabledBorder:
                                              blueOutlineinputborder(),
                                          labelText: "selectState".tr,
                                          hintStyle:
                                              const TextStyle(fontSize: 16)),
                                      iconEnabledColor: Colors.black,
                                      style: const TextStyle(
                                          color: Colors.black,
                                          fontFamily: "Quicksand"),
                                      items: _controller.stateResp.isNotEmpty
                                          ? _controller.stateResp[0].state!
                                              .map<DropdownMenuItem>((value) {
                                              return DropdownMenuItem(
                                                value: value,
                                                child: Text(
                                                  value.stateName.toString(),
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
                                        selectedcity = null;
                                        selectedpincode = null;
                                        _controller.getCityAndPincode(
                                            value!.stateId.toString());
                                        selectedstate = value!.stateId;
                                      },
                                    ),
                                  )),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Text(
                                      "City : ".tr,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    redstar
                                  ],
                                ),
                              ),
                              // const Spacer(),
                              Expanded(
                                flex: 2,
                                child: SizedBox(
                                  width: Get.width * 0.6,
                                  child: SizedBox(
                                      // height: 50,
                                      child: DropdownButtonHideUnderline(
                                    child: DropdownButtonFormField(
                                      validator: (value) {
                                        if (value == null) {
                                          return "Please Select City".tr;
                                        }
                                        return null;
                                      },
                                      decoration: InputDecoration(
                                          floatingLabelStyle: const TextStyle(
                                              color: Colors.grey),
                                          floatingLabelBehavior:
                                              FloatingLabelBehavior.always,
                                          contentPadding:
                                              const EdgeInsets.all(8),
                                          border: blueOutlineinputborder(),
                                          enabledBorder:
                                              blueOutlineinputborder(),
                                          focusedBorder:
                                              blueOutlineinputborder(),
                                          errorBorder: blueOutlineinputborder(),
                                          disabledBorder:
                                              blueOutlineinputborder(),
                                          labelText: Get.locale?.languageCode ==
                                                  "en"
                                              ? "${"Select".tr} ${"City".tr}"
                                              : "${"City".tr} ${"Select".tr}",
                                          // labelStyle:
                                          //     const TextStyle(color: Colors.grey),
                                          hintStyle:
                                              const TextStyle(fontSize: 16)),
                                      // hint: Text(
                                      //   selectedcity ??
                                      //       "Please Select City".tr.toString(),
                                      //   style: TextStyle(
                                      //       fontSize: 16,
                                      //       color: selectedcity == null
                                      //           ? Colors.grey
                                      //           : Colors.black),
                                      // ),
                                      iconEnabledColor: Colors.black,
                                      style: const TextStyle(
                                          color: Colors.black,
                                          fontFamily: "Quicksand"),
                                      // value: selectedcity ?? "".toString(),
                                      items: _controller
                                              .cityAndPincodeResp.isNotEmpty
                                          ? _controller
                                              .cityAndPincodeResp[0].city
                                              .map((value) {
                                              return DropdownMenuItem(
                                                value: value,
                                                child: Text(
                                                  value.cityName.toString(),
                                                ),
                                              );
                                            }).toList()
                                          : _controller.cityAndPincodeResp
                                              .map<DropdownMenuItem>((value) {
                                              return DropdownMenuItem(
                                                value: "value",
                                                child: Text(
                                                  "value".toString(),
                                                ),
                                              );
                                            }).toList(),
                                      onChanged: (value) {
                                        setState(() {
                                          selectedcity = value.cityName;
                                        });
                                        cityid = value.cityId;
                                      },
                                    ),
                                  )),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          "Pincode : ".tr,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        redstar
                                      ],
                                    ),
                                    // const SizedBox(
                                    //   width: 5,
                                    // ),
                                    // redstar,
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: SizedBox(
                                  width: Get.width * 0.6,
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButtonFormField(
                                      validator: (value) {
                                        if (value == null) {
                                          return "Please Select Pincode".tr;
                                        }
                                        return null;
                                      },
                                      decoration: InputDecoration(
                                          floatingLabelStyle: const TextStyle(
                                              color: Colors.grey),
                                          floatingLabelBehavior:
                                              FloatingLabelBehavior.always,
                                          contentPadding:
                                              const EdgeInsets.all(8),
                                          border: blueOutlineinputborder(),
                                          enabledBorder:
                                              blueOutlineinputborder(),
                                          focusedBorder:
                                              blueOutlineinputborder(),
                                          errorBorder: blueOutlineinputborder(),
                                          disabledBorder:
                                              blueOutlineinputborder(),
                                          labelText: Get.locale ==
                                                  const Locale("en")
                                              ? "${"Select".tr} ${"Pincode".tr}"
                                              : "${"Pincode".tr} ${"Select".tr}",
                                          hintStyle:
                                              const TextStyle(fontSize: 16)),
                                      iconEnabledColor: Colors.black,
                                      items: _controller
                                              .cityAndPincodeResp.isNotEmpty
                                          ? _controller
                                              .cityAndPincodeResp[0].pincode
                                              .map<DropdownMenuItem>((value) {
                                              return DropdownMenuItem(
                                                value: value,
                                                child: Text(
                                                  value.pincodeName.toString(),
                                                ),
                                              );
                                            }).toList()
                                          : _controller.cityAndPincodeResp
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
                                          selectedpincode = value.pincodeName;
                                        });
                                        pincodeid = value.pincodeId;
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Text(
                                      "Soil Type : ".tr,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    redstar
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: SizedBox(
                                  width: Get.width * 0.6,
                                  child: SizedBox(
                                      // height: 50,
                                      child: DropdownButtonHideUnderline(
                                    child: DropdownButtonFormField(
                                      validator: (value) {
                                        if (value == null) {
                                          return "Please Select Soil Type".tr;
                                        }
                                        return null;
                                      },
                                      // value: _controller.stateId,
                                      decoration: InputDecoration(
                                        floatingLabelBehavior:
                                            FloatingLabelBehavior.always,
                                        contentPadding: const EdgeInsets.all(8),
                                        border: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                        labelText: Get.locale?.languageCode ==
                                                "en"
                                            ? "${"Select".tr} ${"Soil Type : ".tr}"
                                            : "${"Soil Type : ".tr} ${"Select".tr}",
                                      ),
                                      iconEnabledColor: Colors.black,
                                      style: const TextStyle(
                                          color: Colors.black,
                                          fontFamily: "Quicksand"),
                                      items: _controller.createFarmBlockDataResp
                                              .isNotEmpty
                                          ? _controller
                                              .createFarmBlockDataResp[0]
                                              .soilClassification!
                                              .map<DropdownMenuItem>((value) {
                                              return DropdownMenuItem(
                                                value: value,
                                                child: Text(
                                                  value.soilClassificationName
                                                      .toString(),
                                                ),
                                              );
                                            }).toList()
                                          : _controller.createFarmBlockDataResp
                                              .map<DropdownMenuItem>((value) {
                                              return DropdownMenuItem(
                                                value: value,
                                                child: Text(
                                                  value.toString(),
                                                ),
                                              );
                                            }).toList(),
                                      onChanged: (value) {
                                        selectedsoiltype =
                                            value.soilClassificationId;
                                      },
                                    ),
                                  )),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "SourceOfWater".tr,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: SizedBox(
                                  width: Get.width * 0.6,
                                  child: SizedBox(
                                      // height: 50,
                                      child: DropdownButtonHideUnderline(
                                    child: DropdownButtonFormField(
                                      isExpanded: true,
                                      // validator: (value) {
                                      //   if (value == null) {
                                      //     return "Please Select Source Of Water";
                                      //   }
                                      //   return null;
                                      // },
                                      decoration: InputDecoration(
                                        floatingLabelBehavior:
                                            FloatingLabelBehavior.always,
                                        contentPadding: const EdgeInsets.all(8),
                                        border: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                        labelText: Get.locale?.languageCode ==
                                                "en"
                                            ? "${"Select".tr} ${"SourceOfWater".tr}"
                                            : "${"SourceOfWater".tr} ${"Select".tr}",
                                      ),
                                      iconEnabledColor: Colors.black,
                                      style: const TextStyle(
                                          color: Colors.black,
                                          fontFamily: "Quicksand"),
                                      items: _controller.createFarmBlockDataResp
                                              .isNotEmpty
                                          ? _controller
                                              .createFarmBlockDataResp[0]
                                              .sourceOfWater!
                                              .map<DropdownMenuItem>((value) {
                                              return DropdownMenuItem(
                                                value: value,
                                                child: Text(
                                                  value.sourceOfWaterName
                                                      .toString(),
                                                ),
                                              );
                                            }).toList()
                                          : _controller.createFarmBlockDataResp
                                              .map<DropdownMenuItem>((value) {
                                              return DropdownMenuItem(
                                                value: value,
                                                child: Text(
                                                  value.toString(),
                                                ),
                                              );
                                            }).toList(),
                                      onChanged: (value) {
                                        selectedsourceOfWater =
                                            value.sourceOfWaterId;
                                      },
                                    ),
                                  )),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "Remark :".tr,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              //const Spacer(),
                              Expanded(
                                flex: 2,
                                child: SizedBox(
                                  width: Get.width * 0.6,
                                  child: SizedBox(
                                    // height: 50,
                                    child: TextFormField(
                                      maxLines: 3,
                                      controller: remarkController,
                                      decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.all(10),
                                        floatingLabelBehavior:
                                            FloatingLabelBehavior.always,
                                        border: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                        labelText: 'EnterRemark'.tr,
                                      ),
                                      style: const TextStyle(
                                          color: Colors.black,
                                          fontFamily: "Quicksand"),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "Area As Per GPS : \n(in acre)".tr,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: SizedBox(
                                  width: Get.width * 0.6,
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      SizedBox(
                                        width: Get.width * 0.2,

                                        // height: 50,
                                        child: TextField(
                                          controller:
                                              TextEditingController.fromValue(
                                                  TextEditingValue(
                                                      text: _controller
                                                          .calculatedArea.value
                                                          .toStringAsFixed(2))),
                                          readOnly: true,
                                          decoration: InputDecoration(
                                            labelStyle: const TextStyle(
                                                color: Colors.black),
                                            // floatingLabelBehavior:
                                            //     FloatingLabelBehavior.never,
                                            // labelText: _controller
                                            //     .calculatedArea.value
                                            //     .toStringAsFixed(2),
                                            hintStyle: const TextStyle(
                                                color: Colors.black),
                                            contentPadding:
                                                const EdgeInsets.all(10),
                                            border: blueOutlineinputborder(),
                                            enabledBorder:
                                                blueOutlineinputborder(),
                                            focusedBorder:
                                                blueOutlineinputborder(),
                                            errorBorder:
                                                blueOutlineinputborder(),
                                            disabledBorder:
                                                blueOutlineinputborder(),
                                          ),
                                        ),
                                      ),
                                      Flexible(
                                          child: TextButton.icon(
                                              label: Text("Select on Map".tr),
                                              onPressed: () {
                                                Get.toNamed(Routes.map);
                                              },
                                              icon: const Icon(
                                                Icons.map_outlined,
                                              )))
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Text(
                            "OR".tr,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Text(
                                "Add Coordinates : ".tr,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              const Spacer(),
                              SizedBox(
                                width: Get.width * 0.6,
                                child: Row(
                                  // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    SizedBox(
                                      width: Get.width * 0.4,

                                      // height: 50,
                                      child: TextFormField(
                                        // validator: (value) {
                                        //   if (value!.isEmpty) {
                                        //     return "Please enter dripping space";
                                        //   }
                                        //   return null;
                                        // },
                                        keyboardType: TextInputType.number,
                                        controller: _controller.singlelatlong,
                                        onChanged: (String value) {
                                          // _controller.singlelatlong.text = value;
                                        },
                                        decoration: InputDecoration(
                                          labelText: "Latitude, Longitude".tr,
                                          contentPadding:
                                              const EdgeInsets.all(10),
                                          border: blueOutlineinputborder(),
                                          enabledBorder:
                                              blueOutlineinputborder(),
                                          focusedBorder:
                                              blueOutlineinputborder(),
                                          errorBorder: blueOutlineinputborder(),
                                          disabledBorder:
                                              blueOutlineinputborder(),
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                        onPressed: () {
                                          var latlong = _controller
                                              .singlelatlong.text
                                              .split(",");
                                          log(latlong.toString());
                                          _controller.listOfLatLong!.add({
                                            "lat": latlong[0],
                                            "long": latlong[1]
                                          });
                                          _controller.singlelatlong.clear();
                                          _controller.calculateArea();
                                        },
                                        icon: const Icon(
                                          Icons.add,
                                          color: MLColors.newAppBarColor,
                                        )),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          _controller.listOfLatLong == null ||
                                  _controller.listOfLatLong!.isEmpty
                              ? const SizedBox()
                              : ExpansionTile(
                                  title: Text(
                                    "Farm Coordinates".tr,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  children: <Widget>[
                                    ListView(
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        shrinkWrap: true,
                                        children: [
                                          for (var i = 0;
                                              i <
                                                  _controller
                                                      .listOfLatLong!.length;
                                              i++)
                                            ListTile(
                                              title: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceAround,
                                                children: [
                                                  Text(
                                                    "${_controller.listOfLatLong![i]['lat']}, ${_controller.listOfLatLong![i]['long']}",
                                                  ),
                                                  GestureDetector(
                                                    onTap: () {
                                                      _controller.listOfLatLong!
                                                          .removeAt(i);
                                                    },
                                                    child: const Icon(
                                                      Icons
                                                          .remove_circle_outline,
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                        ]),
                                  ],
                                ),
                          const SizedBox(
                            height: 10,
                          ),
                          _controller.listOfLatLong == null ||
                                  _controller.listOfLatLong!.isEmpty
                              ? const SizedBox()
                              : TextButton(
                                  style: TextButton.styleFrom(
                                      foregroundColor: knewTextColor),
                                  onPressed: () {
                                    Get.to(() => ViewCoordsOnMap(
                                        latlongPoints:
                                            _controller.listOfLatLong!,
                                             allFBCoordinates: _controller.allFBCoordinates,));
                                  },
                                  child: Text("View Coordinates on Map".tr)),
                          const SizedBox(
                            height: 10,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_isLoading.value) const LoadingBackgroungBox()
              ],
            ),
          )),
    );
  }
}
