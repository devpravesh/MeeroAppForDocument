import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/Utils/colors.dart';
import 'package:meerolink/widgets/custom_widgets.dart';

import '../../Farmer/Controller/farmer_controller.dart';
import '../../Farmer/Model/farmlistmodel.dart';
import '../../new_advisory/view/view_image_full_screen.dart';
import '../../utils/Widget/imagepicker.dart';
import '../../utils/constants.dart';
import '../controller/cpp_controller.dart';
import 'view_pit_on_map.dart';

class PitDetailsPage extends StatefulWidget {
  const PitDetailsPage(
      {super.key,
      this.cppCompostId,
      this.ccType,
      this.cycleId,
      this.farmerId,
      this.filePath});

  final dynamic cppCompostId;
  final dynamic ccType;
  final dynamic cycleId;
  final dynamic farmerId;
  final String? filePath;

  @override
  State<PitDetailsPage> createState() => _PitDetailsPageState();
}

class _PitDetailsPageState extends State<PitDetailsPage> {
  final CppController cppController = Get.find<CppController>();
  final FarmerController controller = Get.put(FarmerController());
  var cropid;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      cppController.getCPPCompostCycleDetailsForPit(
        cppCompostId: widget.cppCompostId,
        ccType: widget.ccType,
      );
      controller.getPlantationCrops().then((val) {
        setState(() {});
      });

      cppController.getFarmBlockList('${widget.farmerId}').then((value) {
        log("✅ Farm Blocks: ${value.data}");
      });

      cppController.getCropsForFarmer('${widget.farmerId}').then((value) {
        log("✅ Crop for farmer: ");
      });
    });
    super.initState();
  }

  FarmListResponse? farmListResponse;

  @override
  Widget build(BuildContext context) {
    log('Pit Details FilePath: ${widget.filePath}');
    return Scaffold(
      appBar: customAppBar("pitDetails".tr),
      body: Obx(() {
        if (cppController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = cppController.compostCycleResponse.value;
        if (data == null || data.cycleDetails.isEmpty) {
          return Center(child: Text("noDataFound".tr));
        }

        final double lat = double.tryParse(data.latitude)!;
        final double lng = double.tryParse(data.longitude)!;

        final latestCycle = data.cycleDetails.first;
        final bool showFab =
            latestCycle.endDateLang == null || latestCycle.endDateLang!.isEmpty;

        return Scaffold(
          body: RefreshIndicator(
            onRefresh: () async {
              await cppController.getCPPCompostCycleDetailsForPit(
                cppCompostId: widget.cppCompostId,
                ccType: widget.ccType,
              );
            },
            child: ListView(
              padding: const EdgeInsets.all(8),
              children: [
                // ✅ Map for pit location
                SizedBox(
                  height: 250,
                  child: GoogleMap(
                    mapType: MapType.normal,
                    initialCameraPosition: CameraPosition(
                      target: LatLng(lat, lng),
                      zoom: 15,
                    ),
                    markers: {
                      Marker(
                        markerId: const MarkerId("pit_location"),
                        position: LatLng(lat, lng),
                        infoWindow: InfoWindow(
                          title: "", //Pit Location
                          snippet: "Lat: $lat, Lng: $lng",
                        ),
                      ),
                    },
                    zoomControlsEnabled: true,
                  ),
                ),
                Align(
                  alignment: Alignment.center,
                  child: InkWell(
                    onTap: () {
                      Get.to(() => ViewPitOnMap(lat: lat, lng: lng));
                    },
                    child: SizedBox(
                      width: Get.width * .35,
                      child: Label(
                        label: 'viewOnMap'.tr,
                        color: MLColors.blue,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (widget.filePath != null && widget.filePath!.isNotEmpty)
                  InkWell(
                    onTap: () => Get.to(() => ViewImageFullScreen(
                        url: widget.filePath!, tag: 'pit_image')),
                    child: Image.network(
                      widget.filePath ?? '',
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.fill,
                      errorBuilder: (context, error, stackTrace) => SizedBox(),
                    ),
                  ),

                if (widget.filePath != null && widget.filePath!.isNotEmpty)
                  SizedBox(height: 16),

                // ✅ Cycles List
                ...data.cycleDetails.map((cycle) {
                  final bool showAddUsageBtn = widget.ccType == 'Compost' &&
                      (cycle.endDateLang != null &&
                          cycle.endDateLang!.isNotEmpty) &&
                      (cycle.usedDateLang == null ||
                          cycle.usedDateLang!.isEmpty);

                  return Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 16.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.grey.shade300,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ✅ Cycle dates row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: !showAddUsageBtn
                                        ? MainAxisAlignment.start
                                        : MainAxisAlignment.spaceBetween,
                                    children: [
                                      Label(
                                        label: "${'start'.tr}:",
                                      ),
                                      Label(
                                        label: cycle.startDateLang ?? '',
                                      ),
                                    ],
                                  ),
                                  if (showAddUsageBtn)
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Label(
                                          label: "${'end'.tr}:",
                                          textAlign: TextAlign.end,
                                        ),
                                        Label(
                                          label: cycle.endDateLang ?? '',
                                          textAlign: TextAlign.end,
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                            if (showAddUsageBtn)
                              SizedBox(
                                width: Get.width * .32,
                              ),
                            cycle.endDateLang != null &&
                                    cycle.endDateLang!.isNotEmpty
                                ? SizedBox()
                                : InkWell(
                                    onTap: () {
                                      _openFollowUpDialog(cycle.id,
                                          startDate:
                                              DateTime.parse(cycle.startDate!));
                                    },
                                    child: Icon(Icons.add)),
                            if (showAddUsageBtn)
                              TextButton(
                                onPressed: () async {
                                  // _openAddUsageDialog(cycle);
                                  _openAddUsageDialog(cycle,
                                      startDate:
                                          DateTime.parse(cycle.endDate!));
                                },
                                child: Text("addUsage".tr),
                              ),
                            if (!showAddUsageBtn &&
                                // widget.ccType == 'Compost' &&
                                (cycle.endDateLang != null &&
                                    cycle.endDateLang!.isNotEmpty))
                              Label(
                                label:
                                    "${'end'.tr}: ${cycle.endDateLang ?? ''}",
                                textAlign: TextAlign.end,
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Divider(),

                        // ✅ Followup details
                        Text(
                          "followUpDetails".tr,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        if (cycle.followupDetails == null ||
                            cycle.followupDetails!.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Center(child: Text("No follow-ups yet".tr)),
                          )
                        else
                          ...?cycle.followupDetails?.map(
                            (f) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: InkWell(
                                onTap: () => Get.to(() => ViewImageFullScreen(
                                    url: '${f.filePath}', tag: '')),
                                child: Image.network(
                                  f.filePath ?? '',
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.check_circle_outline,
                                          color: MLColors.green),
                                ),
                              ),
                              //  const Icon(
                              //   Icons.check_circle_outline,
                              //   color: MLColors.green,
                              // ),
                              title: Text(f.followupDateLang ?? ""),
                              subtitle: Text(f.followupRemarks ?? ""),
                            ),
                          ),
                        const SizedBox(height: 10),

                        // ✅ Used Details (table style)
                        if (widget.ccType == 'Compost' &&
                            cycle.usedDateLang != null &&
                            cycle.usedDateLang!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Label(
                                  label: "usedDetails".tr,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                                const SizedBox(height: 8),
                                rowData('Date'.tr, cycle.usedDateLang ?? ""),
                                rowData(
                                    'Farmblock'.tr, cycle.usedFarmBlock ?? ""),
                                rowData('Crop'.tr, cycle.usedCrop ?? ""),
                                rowData('Remark :'.tr, cycle.usedRemarks ?? ""),
                              ],
                            ),
                          ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      }),
    );
  }

  void _openAddUsageDialog(cycle, {DateTime? startDate}) async {
    final formKey = GlobalKey<FormState>();
    final TextEditingController dateController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          insetPadding: EdgeInsets.all(0),
          title: Text('addUsage'.tr),
          content: SizedBox(
            width: MediaQuery.of(context).size.width,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ✅ Used Date
                  TextFormField(
                    controller: dateController,
                    readOnly: true,
                    decoration: InputDecoration(
                      // border: const OutlineInputBorder(),
                      enabledBorder: blueOutlineinputborder(),
                      focusedBorder: blueOutlineinputborder(),
                      border: blueOutlineinputborder(),
                      label: requiredField("usedDate".tr),
                      suffixIcon: const Icon(Icons.calendar_today),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "usedDateIsRequired".tr;
                      }
                      return null;
                    },
                    onTap: () async {
                      DateTime now = DateTime.now();

                      // ✅ Priority 1: Use passed startDate if available
                      DateTime? firstDate = startDate;

                      // ✅ Priority 2: Use cycle.endDateLang if available
                      if (firstDate == null) {
                        try {
                          if (cycle.endDateLang != null &&
                              cycle.endDateLang!.isNotEmpty) {
                            firstDate = DateTime.parse(cycle.endDateLang!);
                          }
                        } catch (_) {
                          firstDate = null;
                        }
                      }

                      // ✅ Fallback
                      firstDate ??= DateTime(2000);

                      DateTime? pickedDate = await showDatePicker(
                        context: context,
                        initialDate: now.isBefore(firstDate) ? firstDate : now,
                        firstDate: firstDate,
                        lastDate: now,
                      );
                      if (pickedDate != null) {
                        dateController.text =
                            "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  Obx(() {
                    return DropdownButtonFormField(
                      icon: const Icon(
                        Icons.keyboard_arrow_down_outlined,
                      ),
                      value: cppController.selectedFarmBlockId.value,
                      decoration: InputDecoration(
                        labelText: 'Select FarmBlock'.tr,
                        enabledBorder: blueOutlineinputborder(),
                        focusedBorder: blueOutlineinputborder(),
                        border: blueOutlineinputborder(),
                      ),
                      hint: Text("Select FarmBlock".tr),
                      items: cppController.farmBlockList.map((farmBlock) {
                        return DropdownMenuItem(
                          value: farmBlock.farmBlockId,
                          child: Text(farmBlock.farmBlockName ?? ""),
                        );
                      }).toList(),
                      onChanged: (value) {
                        cppController.selectedFarmBlockId.value = value;
                      },
                    );
                  }),
                  const SizedBox(height: 10),
                  Obx(() {
                    return DropdownButtonFormField<int>(
                      icon: const Icon(Icons.keyboard_arrow_down_outlined),
                      value: cropid,
                      decoration: InputDecoration(
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        labelText: "Select Crop".tr,
                        contentPadding: const EdgeInsets.all(8),
                        enabledBorder: blueOutlineinputborder(),
                        focusedBorder: blueOutlineinputborder(),
                        border: blueOutlineinputborder(),
                      ),
                      items: cppController.cropsForFarmer.map((crop) {
                        return DropdownMenuItem<int>(
                          value: crop['cropId'],
                          child: Text(crop['cropName'].toString()),
                        );
                      }).toList(),
                      onChanged: (value) {
                        cropid = value;
                        debugPrint("Selected CropId: $cropid");
                        setState(() {});
                      },
                    );
                  }),
                  SizedBox(height: 10),

                  // ✅ Remarks
                  TextFormField(
                    controller: cppController.remarksController,
                    minLines: 3,
                    maxLines: 5,
                    decoration: InputDecoration(
                      label: requiredField('EnterRemark'.tr),
                      // border: const OutlineInputBorder(),
                      enabledBorder: blueOutlineinputborder(),
                      focusedBorder: blueOutlineinputborder(),
                      border: blueOutlineinputborder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "remarkIsRequired".tr;
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                cppController.remarksController.clear();
                dateController.clear();
                Navigator.of(context).pop();
              },
              child: Text('Cancel'.tr),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  cppController.updateCPPCompostUsageData(
                    ccHeaderId: widget.cycleId,
                    remarks: cppController.remarksController.text.trim(),
                    followupDate: dateController.text,
                    cropId: cropid,
                    farmBlockId: cppController.selectedFarmBlockId.value,
                  );
                  cppController.remarksController.clear();
                  dateController.clear();
                  Navigator.of(context).pop();
                  await cppController.getCPPCompostCycleDetailsForPit(
                    cppCompostId: widget.cppCompostId,
                    ccType: widget.ccType,
                  );
                }
              },
              child: Text('submit'.tr),
            ),
          ],
        );
      },
    );
  }

  void _openFollowUpDialog(dynamic cycleId, {DateTime? startDate}) async {
    final formKey = GlobalKey<FormState>();
    final TextEditingController dateController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              insetPadding: const EdgeInsets.all(0),
              title: Text('followUpDetails'.tr),
              content: SizedBox(
                width: MediaQuery.of(context).size.width,
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: dateController,
                        readOnly: true,
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          label: requiredField("selectFollowUpDate".tr),
                          suffixIcon: const Icon(Icons.calendar_today),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "FollowUpDateIsRequired".tr;
                          }
                          return null;
                        },
                        onTap: () async {
                          DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: startDate ?? DateTime(2000),
                            lastDate: DateTime.now(),
                          );
                          if (pickedDate != null) {
                            dateController.text =
                                "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: cppController.remarksController,
                        minLines: 3,
                        maxLines: 5,
                        decoration: InputDecoration(
                          label: requiredField('EnterRemark'.tr),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "remarkIsRequired".tr;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      ImagePickerWidget(
                        title: 'Upload Image'.tr,
                        image: cppController.imageFile,
                        isNetworkImage: false,
                        onImagePicked: (image) {
                          cppController.imageFile = image;
                          setState(() {}); // ✅ rebuilds only the dialog UI
                        },
                        showCameraButton: true,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    cppController.remarksController.clear();
                    dateController.clear();
                    cppController.imageFile = null;
                    Navigator.of(context).pop();
                  },
                  child: Text('Cancel'.tr),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      cppController.addCPPCompostFollowupDetails(
                        ccHeaderId: cycleId,
                        remarks: cppController.remarksController.text.trim(),
                        followupDate: dateController.text,
                        imageFile: cppController.imageFile,
                      );
                      cppController.remarksController.clear();
                      dateController.clear();
                      cppController.imageFile = null;
                      Navigator.of(context).pop();

                      // Refresh data after submission
                      await cppController.getCPPCompostCycleDetailsForPit(
                        cppCompostId: widget.cppCompostId,
                        ccType: widget.ccType,
                      );
                    }
                  },
                  child: Text('submit'.tr),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

Widget rowData(String title, String value) {
  return value.isEmpty
      ? const SizedBox()
      : Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  "$title:",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(value),
              ),
            ],
          ),
        );
}
