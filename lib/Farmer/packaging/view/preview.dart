import 'dart:developer';

import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/Material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../Dashboard/controller/dashboardcontroller.dart';
import '../../../utils/Widget/loading.dart';
import '../../../utils/colors.dart';
import '../controller.dart';

class FarmerMeeTagPreview extends StatefulWidget {
  const FarmerMeeTagPreview({super.key});

  @override
  State<FarmerMeeTagPreview> createState() => _FarmerMeeTagPreviewState();
}

class _FarmerMeeTagPreviewState extends State<FarmerMeeTagPreview> {
  TextEditingController fromdate = TextEditingController();
  TextEditingController expirydate = TextEditingController();
  TextEditingController ripeningDateController = TextEditingController();
  TextEditingController batchOrSlotNoController = TextEditingController();
  final formGlobalKey = GlobalKey<FormState>();
  final _controller = Get.find<FarmerPackagingController>();
  var cropId;
  var farmblockid;
  var companyId;
  var selectedfield;
  var selectedcropvariery;
  var selectedcropvarieryid;
  var selectedpackhouseid;
  var formateddateforapi;
  @override
  void initState() {
    _controller.getFPOForFarmerPackaging();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar("Preview".tr),
      drawer: Drawer(
        child: MLDrawer(),
      ),
      body: Obx(
        () => Form(
          key: formGlobalKey,
          child: SingleChildScrollView(
              child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              DropdownButtonHideUnderline(
                child: DropdownButtonFormField(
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
                  items: _controller.fPOForFarmerPackagingList.map((value) {
                    return DropdownMenuItem(
                      value: value,
                      child: SizedBox(
                        width: Get.width * .7,
                        child: Text(
                          value.title ?? "",
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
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
                        style: Theme.of(context).inputDecorationTheme.hintStyle,
                      ),
                      items: _controller.cropVarietyList.map((items) {
                        return DropdownMenuItem(
                          value: items,
                          child: Text(items.cropVarietyName ?? ""),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        _controller.selectedCropVarietyForDropDwon = newValue;
                        selectedcropvarieryid = newValue?.cropVarietyId;
                        selectedcropvariery = newValue?.cropVarietyId;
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
                      child: SizedBox(
                        width: Get.width * .7,
                        child: Text(
                          map.packhouseName ?? "",
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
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
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        hintText: "Select FarmBlock".tr,
                        border: blueOutlineinputborder(),
                        focusedErrorBorder: blueOutlineinputborder(),
                        errorBorder: blueOutlineinputborder(),
                        enabledBorder: blueOutlineinputborder(),
                        focusedBorder: blueOutlineinputborder(),
                        alignLabelWithHint: true),

                    //  value: selectedfield,

                    items:
                        _controller.farmblockForFarmerPackagingList.map((map) {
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
                        onPressed: () async {
                          if (formGlobalKey.currentState!.validate()) {
                            var link =
                                "https://${MLconst.apiUrl == "https://devapi.meerolink.com" ? "dev" : "www"}.meetag.in/previewscan?companyId=$companyId&cropId=$cropId&cropVarietyId=$selectedcropvarieryid&farmerId=${Get.find<DashboardController>().farmerId}&farmBlockId=$farmblockid&packhouseId=$selectedpackhouseid&packagingDate=$formateddateforapi";
                            // log(link);
                            await Get.find<DashboardController>()
                                .openlink(link);
                          }
                        },
                        child: SizedBox(
                          width: 200,
                          height: 50,
                          child: Center(
                            child: _controller.isPackagingLoading.value
                                ? const CustomCircularProgressIndicator()
                                : Text(
                                    "Preview".tr.toUpperCase(),
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 15.0),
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
      ),
    );
  }
}
