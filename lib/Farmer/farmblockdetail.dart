import 'dart:async' as dartasync;
import 'dart:developer';

import 'package:flutter/Material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/Farmer/Model/addressModels.dart' as CM;
import 'package:meerolink/Farmer/Model/create_Farm_Block_data.dart';
import 'package:meerolink/Farmer/services/farmer_services.dart';
import 'package:meerolink/Farmer/widget/add_plantation.dart';
import 'package:meerolink/Farmer/widget/updatePlantation.dart';
import 'package:meerolink/utils/Widget/appbarbottomtext.dart';
import 'package:meerolink/utils/Widget/commonVideoPlayer.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';
import 'package:meerolink/utils/Widget/videopicker.dart';
import 'package:meerolink/utils/Widget/youtubePlayer.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:video_player/video_player.dart';

import '../utils/Widget/button.dart';
import '../utils/Widget/tooltipwidget.dart';
import '../utils/Widget/view_coords_map.dart';
import '../utils/colors.dart';
import '../utils/routes.dart';
import 'Controller/farmer_controller.dart';

class FarmBlockDetail extends StatefulWidget {
  final farmblockId;
  final isReadOnly;
  const FarmBlockDetail(this.farmblockId, this.isReadOnly, {super.key});

  @override
  State<FarmBlockDetail> createState() => _FarmBlockDetailState();
}

class _FarmBlockDetailState extends State<FarmBlockDetail> {
  var farmblockid;
  var videoSelected;

  @override
  void initState() {
    getfarmblockdetails();
    farmblockid = widget.farmblockId;
    readOnly.value = widget.isReadOnly;

    _controller.listOfLatLong!.clear();
    _controller.stateResp.clear();
    _controller.cityAndPincodeResp.clear();
    _controller.createFarmBlockDataResp.clear();
    super.initState();
  }

  final dartasync.Completer<GoogleMapController> _googlemapcontroller =
      dartasync.Completer<GoogleMapController>();
  GoogleMapController? mapController;

  getfarmblockdetails() async {
    await _controller.getFarmBlockDetails(widget.farmblockId);
    await assigningdata();
    await _controller.getSoilIrrigation();
    if (!readOnly.value) {
      await getstate();
    }
  }

  Future getstate() async {
    if (_controller.stateResp.isEmpty) {
      await _controller.getstate(1);
      setState(() {});
    }
  }

  onVideoPicked(file) async {
    print(file);
  }

  final _formKey = GlobalKey<FormState>();
  CM.City? selectedcity;
  CM.Pincode? selectedpincode;
  CM.State? selectedstate;
  SoilClassification? selectedsoil;
  SourceOfWater? selectedsourceofWater;
  IrrigationSystem? selectedIrrigation;
  TextEditingController sevenByTwelveNo = TextEditingController();
  TextEditingController areaUnderIrrigation = TextEditingController();
  TextEditingController acerage = TextEditingController();
  TextEditingController street1 = TextEditingController();
  TextEditingController street2 = TextEditingController();
  TextEditingController remarkController = TextEditingController();
  TextEditingController farmBlockNameController = TextEditingController();
  TextEditingController farmBlockRemarkController = TextEditingController();

  TextEditingController drippingspace = TextEditingController();

  var areaasperGPS;
  var latlong;
  final FarmerController _controller = Get.find<FarmerController>();
  RxBool readOnly = false.obs;
  assigningdata() async {
    try {
      _controller.farmBlockisLoading(true);
      areaUnderIrrigation.text =
          _controller.farmBlockDetailResp[0].farmBlock!.areaUnderIrrigation ??
              "";
      farmBlockRemarkController.text =
          _controller.farmBlockDetailResp[0].farmBlock!.remarks ?? "";
      farmBlockNameController.text =
          _controller.farmBlockDetailResp[0].farmBlock!.farmBlockName ?? "";
      sevenByTwelveNo.text =
          _controller.farmBlockDetailResp[0].farmBlock!.sevenByTwelveNo ?? "";
      acerage.text =
          _controller.farmBlockDetailResp[0].farmBlock!.acerage ?? "";
      street1.text =
          _controller.farmBlockDetailResp[0].farmBlock!.street1 ?? "";
      street2.text =
          _controller.farmBlockDetailResp[0].farmBlock!.street2 ?? "";
      drippingspace.text =
          _controller.farmBlockDetailResp[0].farmBlock!.dripperSpacing ?? "";
      remarkController.text =
          _controller.farmBlockDetailResp[0].farmBlock!.remarks ?? "";

      selectedsoil = SoilClassification(
          soilClassificationId: _controller
              .farmBlockDetailResp[0].farmBlock!.soilClassificationId!,
          soilClassificationName: _controller
              .farmBlockDetailResp[0].farmBlock!.soilClassificationName!);
      if (_controller.farmBlockDetailResp[0].farmBlock!.sourceWaterId != null &&
          _controller.farmBlockDetailResp[0].farmBlock!.sourceWaterName !=
              null) {
        selectedsourceofWater = SourceOfWater(
            sourceOfWaterId:
                _controller.farmBlockDetailResp[0].farmBlock!.sourceWaterId,
            sourceOfWaterName:
                _controller.farmBlockDetailResp[0].farmBlock!.sourceWaterName);
      }
      selectedIrrigation = IrrigationSystem(
          irrigationId:
              _controller.farmBlockDetailResp[0].farmBlock!.irrigationId,
          irrigationSystemName: _controller
                  .farmBlockDetailResp[0].farmBlock!.irrigationSystemName ??
              "");

      selectedstate = CM.State(
          stateId: _controller.farmBlockDetailResp[0].farmBlock!.stateId!,
          stateName: _controller.farmBlockDetailResp[0].farmBlock!.stateName!);
      if (!readOnly.value) {
        await _controller.getCityAndPincode(
            _controller.farmBlockDetailResp[0].farmBlock!.stateId!);
      }

      selectedcity = CM.City(
          cityId: _controller.farmBlockDetailResp[0].farmBlock!.cityId!,
          cityName: _controller.farmBlockDetailResp[0].farmBlock!.cityName!);

      selectedpincode = CM.Pincode(
          pincodeId: _controller.farmBlockDetailResp[0].farmBlock!.pincodeId!,
          pincodeName:
              _controller.farmBlockDetailResp[0].farmBlock!.pincodeName!);
      _controller.calculatedArea.value = double.parse(
          _controller.farmBlockDetailResp[0].farmBlock!.areaAsPerGps ?? "0.0");

      // Assign allFBCoordinates
      _controller.allFBCoordinates =
          _controller.farmBlockDetailResp[0].allFBCoordinates!;

      for (var element
          in _controller.farmBlockDetailResp[0].farmBlockCoordinates!) {
        // debugPrint(element.toString());
        _controller.listOfLatLong!
            .add({"lat": element.lat, "long": element.long});
      }
      if (_controller.listOfLatLong != null &&
          _controller.listOfLatLong!.isNotEmpty) {
        latlongPoints = [
          for (var i = 0; i < _controller.listOfLatLong!.length; i++)
            LatLng(double.parse(_controller.listOfLatLong![i]['lat']),
                double.parse(_controller.listOfLatLong![i]['long'])),
        ];
        creatingmarker();
      }
    } catch (e) {
      logger.d(e);
    } finally {
      await Future.delayed(const Duration(seconds: 1));
      _controller.farmBlockisLoading(false);
    }
  }

  List<LatLng>? latlongPoints;
  Set<Marker> markers = {};

  void creatingmarker() {
    for (var latlong in _controller.listOfLatLong!) {
      markers.add(Marker(
        markerId: MarkerId(latlong['lat'].toString()),
        position:
            LatLng(double.parse(latlong['lat']), double.parse(latlong['long'])),
        icon: BitmapDescriptor.defaultMarker,
      ));
    }
  }

  @override
  void dispose() {
    remarkController.clear();
    super.dispose();
  }

  RxBool isDataSubmiting = false.obs;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: customAppBar(
            !readOnly.value ? "Update Farm Detail".tr : "Farm Block Detail".tr,
            isNote: !readOnly.value ? true : false),
        bottomNavigationBar: !readOnly.value
            ? SafeArea(
                child: SizedBox(
                  height: 65,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Obx(() => isDataSubmiting.value
                        ? const Center(child: CircularProgressIndicator())
                        : MLButton(
                            text: "Update Farm".tr,
                            onTap: () async {
                              if (_formKey.currentState!.validate()) {
                                try {
                                  isDataSubmiting(true);
                                  await FarmerServices().updateFarmBlock(
                                      farmBlockNameController.text,
                                      widget.farmblockId,
                                      selectedcity!.cityId,
                                      acerage.text,
                                      street1.text,
                                      street2.text,
                                      selectedstate!.stateId,
                                      selectedpincode!.pincodeId,
                                      _controller.calculatedArea.value
                                          .toStringAsFixed(2),
                                      selectedsoil!.soilClassificationId,
                                      // selectedIrrigation!.irrigationId,
                                      // drippingspace.text,
                                      _controller.listOfLatLong,
                                      selectedsourceofWater!.sourceOfWaterId,
                                      areaUnderIrrigation.text,
                                      sevenByTwelveNo.text,
                                      remarkController.text);
                                } catch (e) {
                                  logger.d(e);
                                } finally {
                                  isDataSubmiting(false);
                                }
                              }
                            },
                          )),
                  ),
                ),
              )
            : const SizedBox(),
        body: Obx(
          () => _controller.farmBlockisLoading.value &&
                  (_controller.getsoilandirrigationdata.value ||
                      _controller.isDropdownLoading.value)
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: SingleChildScrollView(
                    child: readOnly.value
                        ? detailScreen()
                        : Form(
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
                                      child: Text(
                                        "FarmBlockName".tr,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500),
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
                                              enabledBorder:
                                                  blueOutlineinputborder(),
                                              focusedBorder:
                                                  blueOutlineinputborder(),
                                              errorBorder:
                                                  blueOutlineinputborder(),
                                              disabledBorder:
                                                  blueOutlineinputborder(),
                                              labelText:
                                                  'Enter FarmBlockName'.tr,
                                            ),
                                            style: const TextStyle(
                                                color: Colors.black),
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
                                        "Acerage : ".tr,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                    // const Spacer(),
                                    Expanded(
                                      flex: 2,
                                      child: SizedBox(
                                        //  width: Get.width * 0.6,
                                        child: SizedBox(
                                          // height: 50,
                                          child: TextFormField(
                                            readOnly: readOnly.value,
                                            inputFormatters: [
                                              FilteringTextInputFormatter.deny(
                                                  RegExp(r"\s")),
                                              FilteringTextInputFormatter.allow(
                                                  RegExp(
                                                      r'^\d+\.?\d{0,3}')), // Deny whitespace
                                            ],
                                            validator: (value) {
                                              if (value!.isEmpty) {
                                                return "Please enter acerage"
                                                    .tr;
                                              } else if (value.endsWith('.')) {
                                                return "valueCannotEndWithDecimal"
                                                    .tr;
                                              } else if (areaUnderIrrigation
                                                  .text.isNotEmpty) {
                                                var value1 = double.parse(
                                                    areaUnderIrrigation.text);
                                                var value2 =
                                                    double.parse(value);
                                                if (value1 > value2) {
                                                  return 'acreError'.tr;
                                                } else {
                                                  return null;
                                                }
                                              }
                                              return null;
                                            },
                                            keyboardType: TextInputType.number,
                                            controller: acerage,
                                            decoration: InputDecoration(
                                              suffixIcon: toolTipsForNumber,
                                              contentPadding:
                                                  const EdgeInsets.all(10),
                                              // prefix: _buildDropDownButton("Mr."),
                                              border: blueOutlineinputborder(),
                                              enabledBorder:
                                                  blueOutlineinputborder(),
                                              focusedBorder:
                                                  blueOutlineinputborder(),
                                              errorBorder:
                                                  blueOutlineinputborder(),
                                              disabledBorder:
                                                  blueOutlineinputborder(),
                                              // labelText: 'Enter acerage'.tr,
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
                                        "areaunderIrrigation".tr,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                    // const Spacer(),
                                    Expanded(
                                      flex: 2,
                                      child: SizedBox(
                                        width: Get.width * 0.6,
                                        child: SizedBox(
                                          // height: 50,
                                          child: TextFormField(
                                            readOnly: readOnly.value,
                                            validator: (value) {
                                              if (value!.isEmpty) {
                                                return "${"Please enter".tr} ${"areaunderIrrigation".tr}";
                                              } else if (value.endsWith('.')) {
                                                return "valueCannotEndWithDecimal"
                                                    .tr;
                                              } else if (acerage
                                                  .text.isNotEmpty) {
                                                var value1 =
                                                    double.parse(acerage.text);
                                                var value2 =
                                                    double.parse(value);
                                                if (value1 >= value2) {
                                                  return null;
                                                } else {
                                                  return 'irrigationAreaError'
                                                      .tr;
                                                }
                                              }
                                              return null;
                                            },
                                            // keyboardType: TextInputType.number,
                                            controller: areaUnderIrrigation,
                                            inputFormatters: [
                                              FilteringTextInputFormatter.allow(
                                                  RegExp(r'^\d+\.?\d{0,3}'))
                                            ],
                                            decoration: InputDecoration(
                                              suffixIcon: toolTipsForNumber,
                                              contentPadding:
                                                  const EdgeInsets.all(10),
                                              // prefix: _buildDropDownButton("Mr."),
                                              border: blueOutlineinputborder(),
                                              enabledBorder:
                                                  blueOutlineinputborder(),
                                              focusedBorder:
                                                  blueOutlineinputborder(),
                                              errorBorder:
                                                  blueOutlineinputborder(),
                                              disabledBorder:
                                                  blueOutlineinputborder(),
                                              // labelText:
                                              //     '${"Enter".tr} ${"areaunderIrrigation".tr}',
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
                                      flex: 1,
                                      child: Text(
                                        "7/12 No.".tr,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                    //   const Spacer(),
                                    Expanded(
                                      flex: 2,
                                      child: SizedBox(
                                        width: Get.width * 0.6,
                                        child: SizedBox(
                                          // height: 50,
                                          child: TextFormField(
                                            readOnly: readOnly.value,
                                            // validator: (value) {
                                            //   if (value!.isEmpty) {
                                            //     return "Please enter 7/12 no.";
                                            //   }
                                            //   return null;
                                            // },
                                            // keyboardType: TextInputType.number,
                                            controller: sevenByTwelveNo,
                                            // inputFormatters: [
                                            //   FilteringTextInputFormatter.allow(
                                            //       RegExp(r'^\d+\.?\d{0,3}'))
                                            // ],
                                            decoration: InputDecoration(
                                              suffixIcon: toolTipsForNumber,
                                              contentPadding:
                                                  const EdgeInsets.all(10),
                                              // prefix: _buildDropDownButton("Mr."),
                                              border: blueOutlineinputborder(),
                                              enabledBorder:
                                                  blueOutlineinputborder(),
                                              focusedBorder:
                                                  blueOutlineinputborder(),
                                              errorBorder:
                                                  blueOutlineinputborder(),
                                              disabledBorder:
                                                  blueOutlineinputborder(),
                                              // labelText: '${"Enter".tr} ${"7/12 No.".tr}',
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
                                        "Street 1 : ".tr,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500),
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
                                            readOnly: readOnly.value,
                                            validator: (value) {
                                              if (value!.isEmpty) {
                                                return "Please enter address"
                                                    .tr;
                                              }
                                              return null;
                                            },
                                            controller: street1,
                                            decoration: InputDecoration(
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
                                              // labelText: 'Enter Address'.tr,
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
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                    // const Spacer(),
                                    Expanded(
                                      flex: 2,
                                      child: SizedBox(
                                        width: Get.width * 0.6,
                                        child: SizedBox(
                                          // height: 50,
                                          child: TextFormField(
                                            readOnly: readOnly.value,
                                            controller: street2,
                                            decoration: InputDecoration(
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
                                              // labelText: 'Enter Address'.tr,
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
                                        "State : ".tr,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500),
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
                                            // value: ,
                                            validator: (value) {
                                              if (value == null) {
                                                return "Please select state".tr;
                                              }
                                              return null;
                                            },
                                            // value: state,
                                            decoration: InputDecoration(
                                                contentPadding:
                                                    const EdgeInsets.all(8),
                                                border:
                                                    blueOutlineinputborder(),
                                                enabledBorder:
                                                    blueOutlineinputborder(),
                                                focusedBorder:
                                                    blueOutlineinputborder(),
                                                errorBorder:
                                                    blueOutlineinputborder(),
                                                disabledBorder:
                                                    blueOutlineinputborder(),
                                                hintText: readOnly.value
                                                    ? _controller
                                                        .farmBlockDetailResp[0]
                                                        .farmBlock!
                                                        .stateName
                                                    : null,
                                                hintStyle: const TextStyle(
                                                    color: Colors.black)),
                                            iconEnabledColor: Colors.black,
                                            style: const TextStyle(
                                                color: Colors.black,
                                                fontFamily: "Quicksand"),

                                            value: selectedstate,
                                            items:
                                                _controller.stateResp.isNotEmpty
                                                    ? _controller
                                                        .stateResp[0].state!
                                                        .map<DropdownMenuItem>(
                                                            (value) {
                                                        return DropdownMenuItem(
                                                          value: value,
                                                          child: Text(
                                                            value.stateName
                                                                .toString(),
                                                          ),
                                                        );
                                                      }).toList()
                                                    : _controller.stateResp
                                                        .map<DropdownMenuItem>(
                                                            (value) {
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
                                              selectedstate = value;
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
                                        "City : ".tr,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                    //const Spacer(),
                                    Expanded(
                                      flex: 2,
                                      child: SizedBox(
                                        width: Get.width * 0.6,
                                        child: SizedBox(
                                            height: 50,
                                            child: InputDecorator(
                                              decoration: InputDecoration(
                                                  contentPadding:
                                                      const EdgeInsets.all(8),
                                                  border:
                                                      blueOutlineinputborder(),
                                                  enabledBorder:
                                                      blueOutlineinputborder(),
                                                  focusedBorder:
                                                      blueOutlineinputborder(),
                                                  errorBorder:
                                                      blueOutlineinputborder(),
                                                  disabledBorder:
                                                      blueOutlineinputborder(),
                                                  hintStyle: const TextStyle(
                                                      color: Colors.black)),
                                              child:
                                                  DropdownButtonHideUnderline(
                                                child: DropdownButton(
                                                  hint: Text(
                                                    readOnly.value
                                                        ? _controller
                                                            .farmBlockDetailResp[
                                                                0]
                                                            .farmBlock!
                                                            .cityName!
                                                        : "",
                                                    style: const TextStyle(
                                                        color: Colors.black),
                                                  ),
                                                  iconEnabledColor:
                                                      Colors.black,
                                                  style: const TextStyle(
                                                      color: Colors.black,
                                                      fontFamily: "Quicksand"),
                                                  value: selectedcity,
                                                  items: _controller
                                                          .cityAndPincodeResp
                                                          .isNotEmpty
                                                      ? _controller
                                                          .cityAndPincodeResp[0]
                                                          .city
                                                          .map((value) {
                                                          return DropdownMenuItem(
                                                            value: value,
                                                            child: Text(
                                                              value.cityName
                                                                  .toString(),
                                                            ),
                                                          );
                                                        }).toList()
                                                      : _controller
                                                          .cityAndPincodeResp
                                                          .map<DropdownMenuItem>(
                                                              (value) {
                                                          return DropdownMenuItem(
                                                            value: "value".tr,
                                                            child: Text(
                                                              "value"
                                                                  .tr
                                                                  .toString(),
                                                            ),
                                                          );
                                                        }).toList(),
                                                  onChanged: (value) {
                                                    setState(() {
                                                      selectedcity = value;
                                                    });
                                                    // cityid = value.cityId;
                                                  },
                                                ),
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
                                        "Pincode : ".tr,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                    //  const Spacer(),
                                    Expanded(
                                      flex: 2,
                                      child: SizedBox(
                                        width: Get.width * 0.6,
                                        child: SizedBox(
                                            height: 50,
                                            child: InputDecorator(
                                              decoration: InputDecoration(
                                                contentPadding:
                                                    const EdgeInsets.all(8),
                                                border:
                                                    blueOutlineinputborder(),
                                                enabledBorder:
                                                    blueOutlineinputborder(),
                                                focusedBorder:
                                                    blueOutlineinputborder(),
                                                errorBorder:
                                                    blueOutlineinputborder(),
                                                disabledBorder:
                                                    blueOutlineinputborder(),
                                              ),
                                              child:
                                                  DropdownButtonHideUnderline(
                                                child: DropdownButton(
                                                  hint: Text(
                                                    readOnly.value
                                                        ? _controller
                                                            .farmBlockDetailResp[
                                                                0]
                                                            .farmBlock!
                                                            .pincodeName!
                                                        : "",
                                                    style: const TextStyle(
                                                        color: Colors.black),
                                                  ),
                                                  iconEnabledColor:
                                                      Colors.black,
                                                  style: const TextStyle(
                                                      color: Colors.black,
                                                      fontFamily: "Quicksand"),
                                                  value: _controller
                                                          .cityAndPincodeResp[0]
                                                          .pincode
                                                          .contains(
                                                              selectedpincode)
                                                      ? selectedpincode
                                                      : null,
                                                  items: _controller
                                                          .cityAndPincodeResp
                                                          .isNotEmpty
                                                      ? _controller
                                                          .cityAndPincodeResp[0]
                                                          .pincode
                                                          .map((value) {
                                                          return DropdownMenuItem(
                                                            value: value,
                                                            child: Text(
                                                              value.pincodeName
                                                                  .toString(),
                                                            ),
                                                          );
                                                        }).toList()
                                                      : _controller
                                                          .cityAndPincodeResp
                                                          .map<DropdownMenuItem>(
                                                              (value) {
                                                          return DropdownMenuItem(
                                                            value: value,
                                                            child: Text(
                                                              value.toString(),
                                                            ),
                                                          );
                                                        }).toList(),
                                                  onChanged: (value) {
                                                    setState(() {
                                                      selectedpincode = value;
                                                    });
                                                    // pincodeid = value.pincodeId;
                                                  },
                                                ),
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
                                        "Soil Type : ".tr,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                    //  const Spacer(),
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
                                                return "Please select Soil Type"
                                                    .tr;
                                              }
                                              return null;
                                            },
                                            // value: _controller.stateId,
                                            decoration: InputDecoration(
                                                contentPadding:
                                                    const EdgeInsets.all(8),
                                                border:
                                                    blueOutlineinputborder(),
                                                enabledBorder:
                                                    blueOutlineinputborder(),
                                                focusedBorder:
                                                    blueOutlineinputborder(),
                                                errorBorder:
                                                    blueOutlineinputborder(),
                                                disabledBorder:
                                                    blueOutlineinputborder(),
                                                hintText: readOnly.value
                                                    ? _controller
                                                        .farmBlockDetailResp[0]
                                                        .farmBlock!
                                                        .soilClassificationName
                                                    : null,
                                                hintStyle: const TextStyle(
                                                    color: Colors.black)),
                                            iconEnabledColor: Colors.black,
                                            style: const TextStyle(
                                                color: Colors.black,
                                                fontFamily: "Quicksand"),
                                            value: selectedsoil,
                                            items: _controller
                                                    .createFarmBlockDataResp
                                                    .isNotEmpty
                                                ? _controller
                                                    .createFarmBlockDataResp[0]
                                                    .soilClassification!
                                                    .map<
                                                            DropdownMenuItem<
                                                                SoilClassification>>(
                                                        (value) {
                                                    return DropdownMenuItem<
                                                        SoilClassification>(
                                                      value: value,
                                                      child: Text(
                                                        value
                                                            .soilClassificationName
                                                            .toString(),
                                                      ),
                                                    );
                                                  }).toList()
                                                : [].map((value) {
                                                    return DropdownMenuItem(
                                                      value: value,
                                                      child: Text(
                                                        value.toString(),
                                                      ),
                                                    );
                                                  }).toList(),
                                            onChanged: (value) {
                                              selectedsoil =
                                                  value as SoilClassification;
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
                                            fontWeight: FontWeight.w500),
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
                                            isExpanded: true,
                                            value: (_controller
                                                        .createFarmBlockDataResp
                                                        .isNotEmpty &&
                                                    _controller
                                                            .createFarmBlockDataResp[
                                                                0]
                                                            .sourceOfWater !=
                                                        null &&
                                                    _controller
                                                        .createFarmBlockDataResp[
                                                            0]
                                                        .sourceOfWater!
                                                        .contains(
                                                            selectedsourceofWater))
                                                ? selectedsourceofWater
                                                : null,
                                            decoration: InputDecoration(
                                              contentPadding:
                                                  const EdgeInsets.all(8),
                                              border: blueOutlineinputborder(),
                                              enabledBorder:
                                                  blueOutlineinputborder(),
                                              focusedBorder:
                                                  blueOutlineinputborder(),
                                              errorBorder:
                                                  blueOutlineinputborder(),
                                              disabledBorder:
                                                  blueOutlineinputborder(),
                                              hintText: readOnly.value
                                                  ? _controller
                                                          .farmBlockDetailResp[
                                                              0]
                                                          .farmBlock
                                                          ?.sourceWaterName ??
                                                      ""
                                                  : null,
                                              hintStyle: const TextStyle(
                                                  color: Colors.black),
                                              // hintText:
                                              //     "Please Select Source Of Water".tr,
                                            ),
                                            iconEnabledColor: Colors.black,
                                            style: const TextStyle(
                                                color: Colors.black,
                                                fontFamily: "Quicksand"),
                                            items: _controller
                                                        .createFarmBlockDataResp
                                                        .isNotEmpty &&
                                                    _controller
                                                            .createFarmBlockDataResp[
                                                                0]
                                                            .sourceOfWater !=
                                                        null
                                                ? _controller
                                                    .createFarmBlockDataResp[0]
                                                    .sourceOfWater!
                                                    .map<
                                                            DropdownMenuItem<
                                                                SourceOfWater>>(
                                                        (value) {
                                                    return DropdownMenuItem<
                                                        SourceOfWater>(
                                                      value: value,
                                                      child: Text(
                                                        value.sourceOfWaterName
                                                            .toString(),
                                                      ),
                                                    );
                                                  }).toList()
                                                : [].map<DropdownMenuItem>(
                                                    (value) {
                                                    return DropdownMenuItem(
                                                      value: value,
                                                      child: Text(
                                                        value.toString(),
                                                      ),
                                                    );
                                                  }).toList(),
                                            onChanged: (value) {
                                              selectedsourceofWater =
                                                  value as SourceOfWater;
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
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                    // const Spacer(),
                                    Expanded(
                                      flex: 2,
                                      child: SizedBox(
                                        width: Get.width * 0.6,
                                        child: SizedBox(
                                          child: TextFormField(
                                            maxLines: 3,
                                            readOnly: readOnly.value,
                                            controller: remarkController,
                                            decoration: InputDecoration(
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
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                    //        const Spacer(),
                                    Expanded(
                                      flex: 2,
                                      child: SizedBox(
                                        width: Get.width * 0.6,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              flex: 1,
                                              child: SizedBox(
                                                width: Get.width * 0.2,

                                                // height: 50,
                                                child: TextField(
                                                  readOnly: true,
                                                  controller: TextEditingController
                                                      .fromValue(TextEditingValue(
                                                          text: _controller
                                                              .calculatedArea
                                                              .value
                                                              .toStringAsFixed(
                                                                  2))),
                                                  decoration: InputDecoration(
                                                    // hintText: _controller
                                                    //     .calculatedArea.value
                                                    //     .toStringAsFixed(2),
                                                    // hintStyle: const TextStyle(
                                                    //     color: Colors.black),
                                                    contentPadding:
                                                        const EdgeInsets.all(
                                                            10),
                                                    border:
                                                        blueOutlineinputborder(),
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
                                            ),
                                            if (!readOnly.value)
                                              Expanded(
                                                child: TextButton.icon(
                                                    label: Text(
                                                        "Select on Map".tr),
                                                    onPressed: () {
                                                      if (_controller
                                                              .listOfLatLong !=
                                                          null) {
                                                        _controller
                                                            .listOfLatLong!
                                                            .clear();
                                                      }
                                                      Get.toNamed(Routes.map);
                                                    },
                                                    icon: const Icon(
                                                        Icons.map_outlined)),
                                              )
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(
                                  height: 10,
                                ),
                                Text("OR".tr),
                                const SizedBox(
                                  height: 10,
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        "Add Coordinates : ".tr,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                    //const Spacer(),
                                    Expanded(
                                      flex: 2,
                                      child: SizedBox(
                                        width: Get.width * 0.6,
                                        child: Row(
                                          // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              flex: 3,
                                              child: SizedBox(
                                                width: Get.width * 0.4,

                                                // height: 50,
                                                child: TextFormField(
                                                  // validator: (value) {
                                                  //   if (value!.isEmpty) {
                                                  //     return "Please enter dripping space";
                                                  //   }
                                                  //   return null;
                                                  // },
                                                  keyboardType:
                                                      TextInputType.number,
                                                  controller:
                                                      _controller.singlelatlong,
                                                  onChanged: (String value) {
                                                    // _controller.singlelatlong.text = value;
                                                  },
                                                  decoration: InputDecoration(
                                                    hintText:
                                                        "Latitude, Longitude"
                                                            .tr,
                                                    contentPadding:
                                                        const EdgeInsets.all(
                                                            10),
                                                    border:
                                                        blueOutlineinputborder(),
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
                                            ),
                                            Expanded(
                                              flex: 1,
                                              child: IconButton(
                                                  onPressed: () {
                                                    debugPrint(_controller
                                                        .singlelatlong.text);
                                                    var latlong = _controller
                                                        .singlelatlong.text
                                                        .split(",");
                                                    log(latlong.toString());
                                                    _controller.listOfLatLong!
                                                        .add({
                                                      "lat": latlong[0],
                                                      "long": latlong[1]
                                                    });
                                                    _controller.singlelatlong
                                                        .clear();
                                                    _controller.calculateArea();
                                                  },
                                                  icon: const Icon(
                                                    Icons.add,
                                                    color: MLColors.blue,
                                                  )),
                                            ),
                                          ],
                                        ),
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
                                              fontWeight: FontWeight.w500),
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
                                                            .listOfLatLong!
                                                            .length;
                                                    i++)
                                                  ListTile(
                                                    title: Row(
                                                      // mainAxisAlignment:
                                                      //     MainAxisAlignment
                                                      //         .spaceAround,
                                                      children: [
                                                        Flexible(
                                                          child: Text(
                                                            "${_controller.listOfLatLong![i]['lat']}, ${_controller.listOfLatLong![i]['long']}",
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                              ]),
                                        ],
                                      ),
                              ],
                            ),
                          ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget detailScreen() {
    RxString errormsg = ''.obs;
    return Column(
      children: [
        customeTextRow(title: "Acerage : ".tr, text: acerage.text),
        customeTextRow(
            title: "FarmBlockName".tr, text: farmBlockNameController.text),
        customeTextRow(
            title: "areaunderIrrigation".tr, text: areaUnderIrrigation.text),
        customeTextRow(title: "7/12 No.".tr, text: sevenByTwelveNo.text),
        customeTextRow(title: "Street 1 : ".tr, text: street1.text),
        customeTextRow(title: "Street 2 : ".tr, text: street2.text),
        customeTextRow(title: "State : ".tr, text: selectedstate?.stateName),
        customeTextRow(title: "City : ".tr, text: selectedcity?.cityName),
        customeTextRow(
            title: "Pincode : ".tr, text: selectedpincode?.pincodeName),
        customeTextRow(
            title: "Soil Type : ".tr,
            text: selectedsoil?.soilClassificationName!),
        customeTextRow(
            title: "SourceOfWater".tr,
            text: selectedsourceofWater?.sourceOfWaterName ?? ""),
        customeTextRow(
            title: "Area As Per GPS : \n(in acre)".tr,
            text: _controller.calculatedArea.value.toStringAsFixed(2)),
        customeTextRow(
            title: "Remark :".tr, text: farmBlockRemarkController.text),
        if (Get.find<DashboardController>().role == '7')
          _controller.calculatedArea.value.toStringAsFixed(2) == '0.00'
              ? Column(
                  children: [
                    const SizedBox(
                      height: 20,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "Area As Per GPS : \n(in acre)".tr,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                        //        const Spacer(),
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            width: Get.width * 0.6,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  flex: 1,
                                  child: SizedBox(
                                    width: Get.width * 0.2,

                                    // height: 50,
                                    child: TextField(
                                      readOnly: true,
                                      controller:
                                          TextEditingController.fromValue(
                                              TextEditingValue(
                                                  text: _controller
                                                      .calculatedArea.value
                                                      .toStringAsFixed(2))),
                                      decoration: InputDecoration(
                                        // hintText: _controller
                                        //     .calculatedArea.value
                                        //     .toStringAsFixed(2),
                                        // hintStyle: const TextStyle(
                                        //     color: Colors.black),
                                        contentPadding:
                                            const EdgeInsets.all(10),
                                        border: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                      ),
                                    ),
                                  ),
                                ),
                                // if (!readOnly.value)
                                Expanded(
                                  child: TextButton.icon(
                                      label: Text("Select on Map".tr),
                                      onPressed: () {
                                        if (_controller.listOfLatLong != null) {
                                          _controller.listOfLatLong!.clear();
                                        }
                                        Get.toNamed(Routes.map);
                                      },
                                      icon: const Icon(Icons.map_outlined)),
                                )
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Text("OR".tr),
                    const SizedBox(
                      height: 10,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "Add Coordinates : ".tr,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                        //const Spacer(),
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            width: Get.width * 0.6,
                            child: Row(
                              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: SizedBox(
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
                                        hintText: "Latitude, Longitude".tr,
                                        contentPadding:
                                            const EdgeInsets.all(10),
                                        border: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 1,
                                  child: IconButton(
                                      onPressed: () {
                                        debugPrint(
                                            _controller.singlelatlong.text);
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
                                        color: MLColors.blue,
                                      )),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : const SizedBox(),
        _controller.listOfLatLong == null || _controller.listOfLatLong!.isEmpty
            ? const SizedBox()
            : ExpansionTile(
                title: Text(
                  "Farm Coordinates".tr,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                children: <Widget>[
                  ListView(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      children: [
                        for (var i = 0;
                            i < _controller.listOfLatLong!.length;
                            i++)
                          ListTile(
                            title: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Text(
                                  "${_controller.listOfLatLong![i]['lat']}, ${_controller.listOfLatLong![i]['long']}",
                                ),
                                if (!readOnly.value)
                                  GestureDetector(
                                    onTap: () {
                                      _controller.listOfLatLong!.removeAt(i);
                                    },
                                    child: const Icon(
                                      Icons.remove_circle_outline,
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
        if (_controller.listOfLatLong != null &&
            _controller.listOfLatLong!.isNotEmpty)
          Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
            height: 300,
            child: GoogleMap(
              myLocationButtonEnabled: false,
              markers: markers,
              mapType: MapType.hybrid,
              onTap: (argument) {
                Get.to(() => ViewCoordsOnMap(
                      latlongPoints: _controller.listOfLatLong!,
                      allFBCoordinates: _controller.allFBCoordinates,
                    ));
              },
              polygons: {
                if (latlongPoints != null && latlongPoints!.isNotEmpty)
                  Polygon(
                    fillColor: Colors.green.withOpacity(0.5),
                    polygonId: const PolygonId('MeeroLink'),
                    points: latlongPoints!,
                    visible: latlongPoints!.isEmpty ? false : true,
                    geodesic: false,
                    strokeWidth: 5,
                    strokeColor: Colors.yellow,
                  ),
              },
              initialCameraPosition: CameraPosition(
                target: LatLng(
                    double.parse(_controller.listOfLatLong![0]['lat']),
                    double.parse(_controller.listOfLatLong![0]['long'])),
                // zoom: 15.4746,
              ),
              zoomControlsEnabled: true,
              minMaxZoomPreference: const MinMaxZoomPreference(15, 20),
              onMapCreated: (GoogleMapController controller) {
                if (!_googlemapcontroller.isCompleted) {
                  _googlemapcontroller.complete(controller);
                }
                mapController = controller;
              },
            ),
          ),
        if (Get.find<DashboardController>().role == '7')
          const SizedBox(
            height: 10,
          ),
        _controller.listOfLatLong == null || _controller.listOfLatLong!.isEmpty
            ? const SizedBox()
            : TextButton(
                onPressed: () {
                  Get.to(() => ViewCoordsOnMap(
                        latlongPoints: _controller.listOfLatLong!,
                        allFBCoordinates: _controller.allFBCoordinates,
                      ));
                },
                child: Text("View Coordinates on Map".tr)),
        if (Get.find<DashboardController>().role == '7')
          const SizedBox(
            height: 10,
          ),
        if (Get.find<DashboardController>().role == '7')
          _controller.farmBlockDetailResp[0].farmBlock!.areaAsPerGps != null &&
                  _controller.farmBlockDetailResp[0].farmBlock!.areaAsPerGps !=
                      '0.00' &&
                  _controller.farmBlockDetailResp[0].farmBlock!.areaAsPerGps!
                      .isNotEmpty
              ? const SizedBox()
              : Obx(
                  () => isDataSubmiting.value
                      ? const Center(child: CircularProgressIndicator())
                      : Column(
                          children: [
                            if (errormsg.value.isNotEmpty)
                              const SizedBox(
                                height: 10,
                              ),
                            errormsg.value.isNotEmpty
                                ? Text(
                                    errormsg.value,
                                    style: const TextStyle(color: Colors.red),
                                  )
                                : const SizedBox(),
                            if (errormsg.value.isNotEmpty)
                              const SizedBox(
                                height: 10,
                              ),
                            MLButton(
                              text: "Update Farm".tr,
                              onTap: () async {
                                try {
                                  isDataSubmiting(true);
                                  widget.isReadOnly == false.obs;
                                  await FarmerController()
                                      .updateFarmCoordinates(
                                    fid: widget.farmblockId,
                                    areaaspergps: _controller
                                        .calculatedArea.value
                                        .toStringAsFixed(2),
                                    coords: _controller.listOfLatLong,
                                  )
                                      .then((value) {
                                    errormsg.value = value;
                                  });
                                } catch (e) {
                                  // logger.d(e.toString());
                                } finally {
                                  isDataSubmiting(false);
                                }
                                // }
                              },
                            ),
                          ],
                        ),
                ),
        const SizedBox(
          height: 20,
        ),
        if (Get.find<DashboardController>().role == "7")
          AppBarBottomText(text: "FarmBlockVideo".tr),
        if (_controller.farmBlockDetailResp[0].farmBlock != null &&
            _controller.farmBlockDetailResp[0].farmBlock!.videoFilePath !=
                null &&
            _controller
                .farmBlockDetailResp[0].farmBlock!.videoFilePath!.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  height: 10,
                ),
                GestureDetector(
                  onTap: () {
                    Get.to(VideoPlayerView(
                      dataSourceType: DataSourceType.network,
                      url: _controller
                          .farmBlockDetailResp[0].farmBlock!.videoFilePath!,
                    ));
                  },
                  child: Label(
                    label: 'playVideo'.tr,
                    fontSize: 16,
                    color: MLColors.blue,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
              ],
            ),
          ),
        if (_controller.farmBlockDetailResp[0].farmBlock != null &&
            _controller.farmBlockDetailResp[0].farmBlock!.videoURL != null &&
            _controller.farmBlockDetailResp[0].farmBlock!.videoURL!.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  height: 10,
                ),
                GestureDetector(
                  onTap: () {
                    Get.to(YoutubePlayerWidget(
                      youtubeLink: _controller
                          .farmBlockDetailResp[0].farmBlock!.videoURL!
                          .trim(),
                      isForSubmit: false,
                      type: 'Farmer',
                    ));
                  },
                  child: Label(
                    label: 'playYouTubevideo'.tr,
                    fontSize: 16,
                    color: MLColors.blue,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
              ],
            ),
          ),
        if (Get.find<DashboardController>().role == "7")
          VideoPickerWidget(
              farmblockId: farmblockid,
              title: "SelectVideo".tr,
              image: videoSelected,
              onImagePicked: onVideoPicked),
        if (Get.find<DashboardController>().role == "7")
          Text(
            "* Video size should be below 20 MB.\n* It should be MP4.".tr,
            style: const TextStyle(color: Colors.red),
          ),
        const SizedBox(
          height: 10,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Plantations ".tr,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            if (Get.find<DashboardController>().role == "7")
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                        10,
                      )),
                      backgroundColor: kSecondaryColor,
                      foregroundColor: Colors.white),
                  label: Text("Add Plantation".tr),
                  icon: const Icon(
                    Icons.add,
                  ),
                  onPressed: () {
                    Get.to(() => AddPlantation(
                              farmblockId: widget.farmblockId,
                              acerage: acerage.text,
                              isEdit: false,
                            ))!
                        .then((value) =>
                            {_controller.getFarmBlockDetails(farmblockid)});
                  },
                ),
              )
          ],
        ),
        const SizedBox(
          height: 10,
        ),
        if (_controller.farmBlockDetailResp.isNotEmpty ||
            _controller.farmBlockDetailResp[0].plantation!.isNotEmpty)
          Column(
            children: [
              Table(
                  columnWidths: {
                    0: const FlexColumnWidth(4),
                    1: const FlexColumnWidth(4),
                    2: const FlexColumnWidth(2.5),
                    if (Get.find<DashboardController>().role == "7")
                      3: const FlexColumnWidth(2.5),
                    if (Get.find<DashboardController>().role == "7")
                      4: const FlexColumnWidth(2.5),
                  },
                  border: TableBorder.all(
                      color: Colors.green,
                      style: BorderStyle.solid,
                      width: 0.5),
                  children: [
                    TableRow(
                        decoration: BoxDecoration(color: Colors.green[700]),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Crop'.tr,
                                      style: const TextStyle(
                                          fontSize: 14.0, color: Colors.white))
                                ]),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Plantation'.tr,
                                      style: const TextStyle(
                                          fontSize: 14.0, color: Colors.white))
                                ]),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Status'.tr,
                                      style: const TextStyle(
                                          fontSize: 14.0, color: Colors.white))
                                ]),
                          ),
                          if (Get.find<DashboardController>().role == "7")
                            Padding(
                              padding: const EdgeInsets.all(5.0),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Action'.tr,
                                        style: const TextStyle(
                                            fontSize: 14.0,
                                            color: Colors.white))
                                  ]),
                            ),
                          if (Get.find<DashboardController>().role == "7")
                            Padding(
                              padding: const EdgeInsets.all(5.0),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('edit'.tr,
                                        style: const TextStyle(
                                            fontSize: 14.0,
                                            color: Colors.white))
                                  ]),
                            ),
                        ]),
                    for (var i = 0;
                        i <
                            _controller
                                .farmBlockDetailResp[0].plantation!.length;
                        i++)
                      TableRow(children: [
                        Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (_controller.farmBlockDetailResp[0]
                                        .plantation![i].cropName !=
                                    null)
                                  Text((_controller.farmBlockDetailResp[0]
                                          .plantation![i].cropName)
                                      .toString()),
                                Text(
                                  (_controller.farmBlockDetailResp[0]
                                              .plantation![i].cropVareityName ??
                                          '')
                                      .toString(),
                                  style: TextStyle(color: Colors.grey[700]),
                                )
                              ]),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _controller
                                                .farmBlockDetailResp[0]
                                                .plantation![i]
                                                .plantationDateLang ==
                                            null ||
                                        _controller.farmBlockDetailResp[0]
                                            .plantation![i].plantationDateLang
                                            .toString()
                                            .isEmpty
                                    ? const SizedBox()
                                    : Text(_controller
                                            .farmBlockDetailResp[0]
                                            .plantation![i]
                                            .plantationDateLang ??
                                        'NA'.tr),
                                Row(
                                  children: [
                                    Text(
                                      "Plants - ".tr,
                                    ),
                                    Text(
                                      (_controller.farmBlockDetailResp[0]
                                                  .plantation![i].noOfPlants ??
                                              '')
                                          .toString(),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.normal),
                                    ),
                                  ],
                                ),
                                Text(
                                    "${'Area'.tr} -${_controller.farmBlockDetailResp[0].plantation![i].plantationArea ?? ""}")
                              ]),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    _controller.farmBlockDetailResp[0]
                                                .plantation![i].isActive ==
                                            1
                                        ? "Active".tr
                                        : "Closed".tr,
                                    style: TextStyle(
                                        color: _controller
                                                    .farmBlockDetailResp[0]
                                                    .plantation![i]
                                                    .isActive! ==
                                                1
                                            ? Colors.green
                                            : Colors.red)),
                              ]),
                        ),
                        if (Get.find<DashboardController>().role == "7")
                          _controller.farmBlockDetailResp[0].plantation![i]
                                      .isActive! ==
                                  1
                              ? IconButton(
                                  onPressed: () {
                                    Get.dialog(
                                      AlertDialog(
                                        title: Text('Confirmation'.tr),
                                        content: Text(
                                            'Are you sure you want to close?'
                                                .tr),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              // Perform action when "Yes" is pressed
                                              _controller.closePlantationCrop(
                                                  _controller
                                                      .farmBlockDetailResp[0]
                                                      .plantation![i]
                                                      .id);
                                              Get.back(result: true);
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
                                  },
                                  style: TextButton.styleFrom(
                                    shape: const CircleBorder(),
                                    minimumSize: const Size(10, 10),
                                    foregroundColor: Colors.red,
                                  ),
                                  icon: const Icon(
                                    CupertinoIcons.bin_xmark,
                                    // size: 15,
                                  ),
                                )
                              : const SizedBox(
                                  // height: 20,
                                  ),
                        if (Get.find<DashboardController>().role == "7")
                          IconButton(
                            onPressed: () {
                              Get.to(() => UpdatePlantation(
                                        id: _controller.farmBlockDetailResp[0]
                                                .plantation![i].id ??
                                            0,
                                        acerage: acerage.text,
                                        farmblockId: widget.farmblockId,
                                      ))!
                                  .then((value) => {
                                        _controller
                                            .getFarmBlockDetails(farmblockid)
                                      });
                            },
                            style: TextButton.styleFrom(
                              shape: const CircleBorder(),
                              minimumSize: const Size(10, 10),
                              foregroundColor: MLColors.blue,
                            ),
                            icon: const Icon(
                              Icons.edit,
                              // size: 15,
                            ),
                          ),
                      ])
                  ]),
              const SizedBox(
                height: 10,
              ),
            ],
          ),
        const SizedBox(
          height: 20,
        ),
      ],
    );
  }
}
