import 'dart:developer';

import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/Stickering/controller/controller.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../utils/colors.dart';

class FPOmeeTagReview extends StatefulWidget {
  const FPOmeeTagReview({super.key});

  @override
  State<FPOmeeTagReview> createState() => _FPOmeeTagReviewState();
}

class _FPOmeeTagReviewState extends State<FPOmeeTagReview> {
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
  void initState() {
    _controller.getfarmerCropAndPackhouseDetail();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        // resizeToAvoidBottomInset: false,
        appBar: customAppBar("Preview".tr, isNote: true),
        drawer: Drawer(
          child: MLDrawer(),
        ),
        body: Obx(
          () => _controller.isLoading.value
              ? const LoadingBackgroungBox()
              : _controller.farmerCropAndPackhouseResponse[0].farmers.isEmpty
                  ? Center(
                      child: Text("Something Went Wrong!!!".tr),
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
                                      prefixIcon:
                                          const Icon(Icons.person_outlined),
                                      labelText: "Farmer".tr,
                                      border: blueOutlineinputborder(),
                                      focusedErrorBorder:
                                          blueOutlineinputborder(),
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
                                        .farmerCropAndPackhouseResponse[0]
                                        .farmers
                                        .indexOf(newValue);
                                    setState(() {});
                                    selectedFarmerIndex.value =
                                        newValue.farmblocks;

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
                                        prefixIcon:
                                            const Icon(Icons.solar_power),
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
                                        child: Text(
                                            map.farmBlockExtension.toString()),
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
                                      focusedErrorBorder:
                                          blueOutlineinputborder(),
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
                                        prefixIcon:
                                            const Icon(Icons.spa_outlined),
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
                                        child: Text(
                                            items.cropVarietyName.toString()),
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
                                      focusedErrorBorder:
                                          blueOutlineinputborder(),
                                      errorBorder: blueOutlineinputborder(),
                                      enabledBorder: blueOutlineinputborder(),
                                      focusedBorder: blueOutlineinputborder(),
                                      hintText: "Select Packhouse".tr,
                                      floatingLabelBehavior:
                                          FloatingLabelBehavior.always,
                                      alignLabelWithHint: true),
                                  value: selectedpackhouseid,
                                  items: _controller
                                      .farmerCropAndPackhouseResponse[0]
                                      .packhouses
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
                                    String formattedDate =
                                        DateFormat('dd-MMM-yyyy')
                                            .format(pickedDate);
                                    String formattedDateforapi =
                                        DateFormat('yyyy-MM-dd')
                                            .format(pickedDate);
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
                                    focusedErrorBorder:
                                        blueOutlineinputborder(),
                                    errorBorder: blueOutlineinputborder(),
                                    enabledBorder: blueOutlineinputborder(),
                                    focusedBorder: blueOutlineinputborder(),
                                    alignLabelWithHint: true),
                              ),
                              const SizedBox(
                                height: 20,
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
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
                                        onPressed: () async {
                                          if (formGlobalKey.currentState!
                                              .validate()) {
                                            var link =
                                                "https://${MLconst.apiUrl == "https://devapi.meerolink.com" ? "dev" : "www"}.meetag.in/previewscan?companyId=${Get.find<DashboardController>().companyId}&cropId=$cropId&cropVarietyId=$selectedcropvarieryid&farmerId=$farmerId&farmBlockId=$farmblockid&packhouseId=$selectedpackhouseid&packagingDate=$formateddateforapi";
                                            log(link);
                                            await Get.find<
                                                    DashboardController>()
                                                .openlink(link);
                                          }
                                        },
                                        child: SizedBox(
                                          width: 200,
                                          height: 50,
                                          child: Center(
                                            child: Text(
                                              "Preview".tr.toUpperCase(),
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
