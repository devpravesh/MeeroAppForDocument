import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/Farmer/Model/crop_variety_model.dart';
import 'package:meerolink/Farmer/Model/plantation_crop_model.dart';
import 'package:meerolink/new_advisory/controller/advisory_controller_farmer.dart';
import 'package:meerolink/new_advisory/model/cluster_model.dart';
import 'package:meerolink/new_advisory/view/physiological_disorder_nutrient.dart';
import 'package:meerolink/new_advisory/widget/language_dropdown.dart';
import 'package:meerolink/new_advisory/widget/s3LoadingWidget.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/utils.dart';

import '../../Farmer/Model/crop_stage_model.dart';
import '../../Farmer/Model/disease_model.dart';
import '../../Farmer/Model/pest_model.dart';
import '../../widgets/custom_tooltip.dart';
import '../../widgets/custom_widgets.dart';
import '../model/last_advisory_model.dart';
import '../model/level_model.dart';
import 'view_disease_pest_images.dart';
import 'view_image_full_screen.dart';

class CreateTicket extends StatefulWidget {
  const CreateTicket({super.key});

  @override
  State<CreateTicket> createState() => _CreateTicketState();
}

class _CreateTicketState extends State<CreateTicket> {
  final _controller = Get.find<AdvisoryController>();

  // Get.put(AdvisoryController());

  // final List<String> options = [
  //   "darkGreen".tr,
  //   "green".tr,
  //   "yellowishGreen".tr,
  //   "other".tr
  // ];

  // final List<String> stressList = [
  //   "drought".tr,
  //   "excessWater".tr,
  //   "none".tr,
  // ];
  // final List<String> stressLevelList = [
  //   "low".tr,
  //   "medium".tr,
  //   "high".tr,
  // ];

  //   List<String> options = ["Low", "Medium", "High",];
  // List<String> selectedOptions = []; // Stores selected options

  // final TextEditingController diseaseController = TextEditingController();
  String? selectedLevel;
  bool _canopyLevelError = false; // Add this variable in your state

  bool _diseaseError = false; // Add this variable in your state
  bool _pestError = false; // Add this variable in your state

  @override
  void initState() {
    super.initState();
    _controller.initFormData();

    // Add loading flag
    _controller.isAdvisoryInitializing = true;

    // Step 1: Load crop list
    _controller.getFarmersCrops().then((_) async {
      // Step 2: Fetch advisory data after crop list is loaded
      final data = await _controller.fetchLastAdvisoryData(
          _controller.farmBlockId,
          msiMasterId: _controller.msiMasterId != null
              ? '${_controller.msiMasterId}'
              : '',
          indicatorType: _controller.indicatorType != null
              ? _controller.indicatorType
                  .trim()
                  .toLowerCase()
                  .replaceAll(' ', '')
              : '');
      if (data != null && data.pastAdvisoryData.isNotEmpty) {
        await assignDataToVariables(data.pastAdvisoryData.first);
      } else {
        _controller.selectedCrop = null;
        _controller.cropid = 0;
      }

      // log('Advisory Level List : ${_controller.levelList[0].levelId}');

      _controller.levelList;
      _controller.leafColorList;
      _controller.stressConditionList;

      // Step 3: Mark complete and update UI
      _controller.isAdvisoryInitializing = false;
      _controller.update(); // Update GetBuilder
    });

    _controller.hasDisease = null;
    _controller.hasPest = null;

    checkConnection();
  }

  bool hasInternet = true;
  void checkConnection() async {
    hasInternet = await Utils.hasInternetConnection();
  }

  Future<void> assignDataToVariables(PastAdvisoryData data) async {
    if (data.dateOfPlantation != null && data.dateOfPlantation!.isNotEmpty) {
      _controller.dateofPlantationController.text = data.dateOfPlantation!;
    }

    if (data.plantingDistance != null) {
      _controller.plantinfDistanceController.text =
          data.plantingDistance.toString();
    }

    if (data.noOfPlantsPerAcre != null) {
      _controller.noOfPlantsPerAcreController.text =
          data.noOfPlantsPerAcre.toString();
    }

    // Select crop from crop list
    if (data.cropId != null) {
      _controller.cropid = data.cropId!;
      var allCrops =
          _controller.farmersCropList.expand((e) => e.crop ?? []).toList();
      var selectedCrop = allCrops.firstWhere(
        (c) => c.cropId == data.cropId,
        orElse: () => Crop(),
      );

      if (selectedCrop.cropId != 0) {
        _controller.selectedCrop = selectedCrop;
        _controller.cropName(selectedCrop.cropName);
      }

      // Fetch crop varieties
      await _controller.getcropvariety(_controller.cropid);
    }

    // Select crop variety
    if (data.cropVarietyId != null) {
      _controller.cropvarietyid = data.cropVarietyId!;
      var allVarieties = _controller.cropVarietyList
          .expand((e) => e.cropVariety ?? [])
          .toList();
      var selectedVariety = allVarieties.firstWhere(
        (v) => v.cropVarietyId == data.cropVarietyId,
        orElse: () => CropVariety(),
      );

      if (selectedVariety.cropVarietyId != 0) {
        _controller.selectedvariety = selectedVariety;
        _controller.cropVarietyName(selectedVariety.cropVarietyName);
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
    _controller.selectedCrop = null;
    _controller.audioRecord.dispose();
    _controller.audioPlayer.dispose();
    _controller.selectedRecordingLanguage("");
    _controller.farmersCropList.clear();
    _controller.selectedvariety = null;
    _controller.cropVarietyList.clear();
    _controller.diseaseList.clear();
    _controller.diseaseDataController.clear();
    _controller.leafColorController.clear();
    _controller.stressCondition = null;
    _controller.stressLevel = null;
    _controller.selectedOption = null;
    _controller.selectedCanopyLevel = null;
    _controller.cropStageController.clear();
    _controller.dateofPlantationController.clear();
    _controller.plantinfDistanceController.clear();
    _controller.noOfPlantsPerAcreController.clear();
    _controller.averagePlantHeightController.clear();
    _controller.averagePlantDiameterController.clear();
    _controller.noOfFruitsPerPlantController.clear();
    _controller.pestList.clear();
    _controller.pestDataController.clear();
    _controller.fruitQualityController.clear();
    _controller.overallPlantHealthController.clear();
    _controller.physiologicalDisorderPresentList.clear();
    _controller.soilNutrienPresenttList.clear();
  }

  void _pickDate(bool isStartDate) {
    DateTime selectedDate = DateTime.now();
    showDatePicker(
        context: context,
        initialDate: selectedDate,
        firstDate: DateTime(2000),
        lastDate: selectedDate,
        //DateTime(2100),
        builder: (BuildContext context, child) {
          return Theme(
              data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.light(
                      primary: MLColors.newAppBarColor, surface: Colors.white)),
              child: child!);
        }).then((value) {
      if (value != null) {
        //var   selectedDate = value;
        var date = DateFormat("yyyy-MM-dd").format(value).toString();
        if (isStartDate) {
          setState(() {
            // startDate = date;
            _controller.dateofPlantationController.text = date;
          });
        } else {
          setState(() {
            // endDate = date;
            _controller.dateofPlantationController.text = date;
          });
        }
        // print(date);
        // _SelectTime(context);
      } else {
        return;
      }
    });
  }

  DiseaseModel? selectedDiseaseModel;
  PestModel? selectedPestModel;
  CropStageModel? selectedCropStageModel;

  LevelModel? selectedLevelModel;
  LevelModel? pestSelectedLevelModel;

  ClusterModel? selectedClusterModel;

  void updateDiseases(List<dynamic> diseaseList) {
    _controller.diseaseListData.value =
        diseaseList.map((e) => DiseaseModel.fromJson(e)).toList();
//  _controller. selectedDisease = null; // Reset selection when diseases change
  }

  // Helper function to get level name by ID
  String _getLevelNameById(int levelId) {
    var level = _controller.levelList.firstWhere(
      (level) => level.levelId == levelId,
      orElse: () => LevelModel(levelId: '0', levelName: 'Unknown'),
    );
    return level.levelName ?? 'Unknown';
  }

  // bool noDisease = false;
  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: !_controller.isCreatingTicket.value,
        child: Scaffold(
            appBar: customAppBar('createRequest'.tr),
            body: Obx(() => _controller.isPushingOnS3Bucket.value ||
                    _controller.isCreatingTicket.value
                ? const S3UploadingWidget()
                : SafeArea(
                    child: Form(
                      key: _controller.key,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        height: Get.height,
                        width: Get.width,
                        child: _controller.farmersCropList.isEmpty
                            ? const LoadingBox()
                            : SingleChildScrollView(
                                child: Column(
                                  children: [
                                    const SizedBox(
                                      height: 20,
                                    ),

                                    DropdownButtonHideUnderline(
                                      child: GetBuilder<AdvisoryController>(
                                        builder: (controller) {
                                          List crops = controller
                                              .farmersCropList
                                              .expand((e) => e.crop ?? [])
                                              .toList();

                                          Crop? selectedCrop;
                                          if (controller.selectedCrop != null &&
                                              crops.any((c) =>
                                                  c.cropId ==
                                                  controller
                                                      .selectedCrop?.cropId)) {
                                            selectedCrop =
                                                controller.selectedCrop;
                                          }

                                          return DropdownButtonFormField<Crop>(
                                            value: selectedCrop,
                                            icon: const Icon(Icons
                                                .keyboard_arrow_down_outlined),
                                            validator: (value) {
                                              if (value == null) {
                                                return "Please Select Crop".tr;
                                              }
                                              return null;
                                            },
                                            decoration: InputDecoration(
                                              floatingLabelBehavior:
                                                  FloatingLabelBehavior.always,
                                              label:
                                                  requiredField("Select Crop"),
                                              contentPadding:
                                                  const EdgeInsets.all(8),
                                              enabledBorder:
                                                  blueOutlineinputborder(),
                                              focusedBorder:
                                                  blueOutlineinputborder(),
                                              border: blueOutlineinputborder(),
                                            ),
                                            items: crops.map((value) {
                                              return DropdownMenuItem<Crop>(
                                                value: value,
                                                child: Text(
                                                    value.cropName.toString()),
                                              );
                                            }).toList(),
                                            onChanged: (value) async {
                                              controller.selectedCrop = value;
                                              controller.cropid = value!.cropId;
                                              controller
                                                  .cropName(value.cropName);

                                              // Reset other fields
                                              // Reset all disease/pest related fields
                                              controller.selectedDisorder =
                                                  null;
                                              controller.hasDisease = null;
                                              controller.hasPest = null;
                                              controller.diseaseList.clear();
                                              controller.pestList.clear();
                                              selectedDiseaseModel = null;
                                              selectedPestModel = null;
                                              selectedLevel = null;
                                              selectedCropStageModel = null;
                                              // _controller.hasDisease = null;
                                              // _controller.hasPest = null;

                                              controller
                                                  .dateofPlantationController
                                                  .clear();
                                              controller
                                                  .plantinfDistanceController
                                                  .clear();
                                              controller
                                                  .noOfPlantsPerAcreController
                                                  .clear();
                                              controller.selectedvariety = null;
                                              controller.cropVarietyList
                                                  .clear();
                                              selectedLevel == null;
                                              controller.isLoadingVariety =
                                                  true;
                                              controller.update();

                                              await controller.getcropvariety(
                                                  value.cropId,
                                                  offlineCropVariety:
                                                      value.toJson());

                                              /// ✅ Assign disease and pest lists
                                              if (controller
                                                  .cropStageListData.isEmpty) {
                                                controller
                                                        .diseaseListData.value =
                                                    (value.disease as List)
                                                        .map((e) => DiseaseModel
                                                            .fromJson(e))
                                                        .toList();
                                                controller.pestListData
                                                    .value = (value.pest
                                                        as List)
                                                    .map((e) =>
                                                        PestModel.fromJson(e))
                                                    .toList();

                                                controller.cropStageListData
                                                    .value = (value.cropStage
                                                        as List)
                                                    .map((e) =>
                                                        CropStageModel.fromJson(
                                                            e))
                                                    .toList();
                                              }
                                              controller.isLoadingVariety =
                                                  false;
                                              controller.update();
                                            },
                                          );
                                        },
                                      ),
                                    ),

                                    const SizedBox(
                                      height: 20,
                                    ),
                                    DropdownButtonHideUnderline(
                                      child: DropdownButtonFormField(
                                        value: _controller.selectedvariety,
                                        validator: (value) {
                                          if (value == null) {
                                            return "Please select Crop Variety"
                                                .tr;
                                          }
                                          return null;
                                        },
                                        icon: const Icon(
                                          Icons.keyboard_arrow_down_outlined,
                                        ),
                                        decoration: InputDecoration(
                                          floatingLabelBehavior:
                                              FloatingLabelBehavior.always,
                                          label: requiredField(
                                              "Select Crop Variety"), //"Select Crop Variety".tr,
                                          hintStyle: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 15,
                                              fontFamily: "Quicksand"),
                                          contentPadding:
                                              const EdgeInsets.all(8),
                                          enabledBorder:
                                              blueOutlineinputborder(),
                                          focusedBorder:
                                              blueOutlineinputborder(),
                                          border: blueOutlineinputborder(),
                                        ),
                                        iconEnabledColor: Colors.black,
                                        items: _controller
                                                .cropVarietyList.isNotEmpty
                                            ? _controller
                                                .cropVarietyList[0].cropVariety!
                                                .map<DropdownMenuItem>((value) {
                                                return DropdownMenuItem(
                                                  value: value,
                                                  child: Text(
                                                    value.cropVarietyName
                                                        .toString(),
                                                  ),
                                                );
                                              }).toList()
                                            : [],
                                        onChanged: (value) {
                                          // logger.w(value!.pest);
                                          var tempValue = value as CropVariety;
                                          setState(() {
                                            _controller.selectedvariety =
                                                tempValue;
                                            _controller.cropVarietyName(
                                                tempValue.cropVarietyName);
                                          });
                                          _controller.cropvarietyid =
                                              tempValue.cropVarietyId;
                                        },
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    _controller.cropStageListData.isNotEmpty
                                        ? AbsorbPointer(
                                            absorbing:
                                                _controller.selectedvariety ==
                                                    null,
                                            child: Opacity(
                                              opacity:
                                                  _controller.selectedvariety ==
                                                          null
                                                      ? 0.5
                                                      : 1.0,
                                              child:
                                                  // DropdownButtonFormField<
                                                  //     CropStageModel>(
                                                  //   value: selectedCropStageModel,
                                                  //   isExpanded: true,
                                                  //   decoration: InputDecoration(
                                                  //     label: requiredField(
                                                  //         'selectCropStage'),
                                                  //     border: OutlineInputBorder(
                                                  //       borderRadius:
                                                  //           BorderRadius.circular(8),
                                                  //     ),
                                                  //   ),
                                                  //   items: _controller
                                                  //       .cropStageListData
                                                  //       .map((stage) {
                                                  //     return DropdownMenuItem<
                                                  //         CropStageModel>(
                                                  //       value: stage,
                                                  //       child: Text(
                                                  //         stage.cropStageName ?? '',
                                                  //         maxLines: 1,
                                                  //         overflow:
                                                  //             TextOverflow.ellipsis,
                                                  //       ),
                                                  //     );
                                                  //   }).toList(),
                                                  //   validator: (value) {
                                                  //     if (_controller
                                                  //                 .selectedvariety !=
                                                  //             null &&
                                                  //         value == null &&
                                                  //         _controller
                                                  //             .cropStageListData
                                                  //             .isNotEmpty) {
                                                  //       return 'pleaseSelectCropStage'
                                                  //           .tr;
                                                  //     }
                                                  //     return null;
                                                  //   },
                                                  //   onChanged: (value) {
                                                  //     _controller.selectedStageName(
                                                  //         value!.cropStageName);
                                                  //     _controller.selectedStgeId =
                                                  //         value.cropStageId;
                                                  //     setState(() {
                                                  //       selectedCropStageModel =
                                                  //           value;
                                                  //     });
                                                  //   },
                                                  // ),
                                                  DropdownButtonFormField<
                                                      CropStageModel>(
                                                value: selectedCropStageModel,
                                                isExpanded: true,
                                                decoration: InputDecoration(
                                                  label: requiredField(
                                                      'selectCropStage'),
                                                  border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                ),
                                                items: _controller
                                                    .cropStageListData
                                                    .map((stage) {
                                                  return DropdownMenuItem<
                                                      CropStageModel>(
                                                    value: stage,
                                                    child: Text(
                                                      stage.cropStageName ?? '',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  );
                                                }).toList(),
                                                validator: (value) {
                                                  if (_controller
                                                              .selectedvariety !=
                                                          null &&
                                                      value == null &&
                                                      _controller
                                                          .cropStageListData
                                                          .isNotEmpty) {
                                                    return 'Please select crop stage';
                                                  }
                                                  return null;
                                                },
                                                onChanged: (value) async {
                                                  // Log the titles of all diseases in the selected crop stage, if any
                                                  if (value?.disease != null) {
                                                    for (var disease
                                                        in value!.disease!) {
                                                      logger.d(disease.title);
                                                    }
                                                  }
                                                  if (value == null) return;

                                                  _controller.selectedStageName(
                                                      value.cropStageName);
                                                  _controller.selectedStgeId =
                                                      value.cropStageId;

                                                  final cropStageData =
                                                      await _controller
                                                          .getCropStageData(
                                                    _controller.cropid,
                                                    value.cropStageId,
                                                    _controller.farmBlockId,
                                                    offlineCropStage:
                                                        value.toJson(),
                                                  );

                                                  setState(() {
                                                    selectedCropStageModel =
                                                        value;
                                                    // _controller.diseaseListData
                                                    //         .value =
                                                    //     cropStageData.disease ??
                                                    //         value.disease ??
                                                    //         [];
                                                    // _controller
                                                    //         .pestListData.value =
                                                    //     cropStageData.pest ??
                                                    //         value.pest ??
                                                    //         [];
                                                    /// Assign diseases list: Prefer API response, fallback to selected value
                                                    _controller.diseaseListData
                                                        .value = (cropStageData
                                                                .disease
                                                                ?.isNotEmpty ??
                                                            false)
                                                        ? cropStageData.disease!
                                                        : (value.disease ?? []);

                                                    /// Assign pest list: Prefer API response, fallback to selected value
                                                    _controller.pestListData
                                                        .value = (cropStageData
                                                                .pest
                                                                ?.isNotEmpty ??
                                                            false)
                                                        ? cropStageData.pest!
                                                        : (value.pest ?? []);
                                                  });
                                                },
                                              ),
                                            ),
                                          )
                                        : TextFormField(
                                            validator: (value) {
                                              if (value!.isEmpty) {
                                                return 'fieldsAreMandatory'
                                                    .trParams({
                                                  'label': 'cropStage'.tr
                                                });
                                              }
                                              return null;
                                            },
                                            // validator: (value) {
                                            //   if (value!.isEmpty) {
                                            //     return 'fieldsAreMandatory'.tr;
                                            //   }
                                            //   return null;
                                            // },
                                            controller:
                                                _controller.cropStageController,
                                            decoration: InputDecoration(
                                              hintText: 'cropStage'.tr,
                                              hintStyle:
                                                  const TextStyle(fontSize: 14),
                                              label: requiredField('cropStage'),
                                              floatingLabelBehavior:
                                                  FloatingLabelBehavior.always,
                                              border: blueOutlineinputborder(),
                                              errorBorder:
                                                  blueOutlineinputborder(),
                                              enabledBorder:
                                                  blueOutlineinputborder(),
                                              focusedBorder:
                                                  blueOutlineinputborder(),
                                              disabledBorder:
                                                  blueOutlineinputborder(),
                                              focusedErrorBorder:
                                                  blueOutlineinputborder(),
                                            ),
                                          ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        _pickDate(true);
                                      },
                                      child: TextFormField(
                                        style: const TextStyle(
                                            color: Colors.black),
                                        controller: _controller
                                            .dateofPlantationController,
                                        validator: ((value) {
                                          if (value!.isEmpty) {
                                            return 'Please select date '.tr;
                                          } else {
                                            return null;
                                          }
                                        }),
                                        enabled: false,
                                        decoration: InputDecoration(
                                            label: requiredField(
                                                'dateOfPlantation'),
                                            suffixIconColor: MLColors.blue,
                                            suffixIcon: const Icon(
                                                Icons.calendar_month),
                                            errorBorder:
                                                blueOutlineinputborder(),
                                            disabledBorder:
                                                blueOutlineinputborder(),
                                            enabledBorder:
                                                blueOutlineinputborder(),
                                            focusedBorder:
                                                const OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.all(Radius
                                                            .circular(15)),
                                                    borderSide: BorderSide(
                                                        color: MLColors
                                                            .newAppBarColor))),
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    TextFormField(
                                      controller: _controller
                                          .plantinfDistanceController,
                                      // keyboardType:
                                      //     const TextInputType.numberWithOptions(
                                      //         decimal: true),
                                      // inputFormatters: [
                                      //   FilteringTextInputFormatter.allow(RegExp(
                                      //       r'^\d*\.?\d*$')), // Allows numbers & one decimal
                                      // ],
                                      decoration: InputDecoration(
                                        // suffixIcon: const CustomTooltip(),
                                        hintText: 'plantationDistances'.tr,
                                        hintStyle:
                                            const TextStyle(fontSize: 14),
                                        labelText: 'plantationDistances'.tr,
                                        floatingLabelBehavior:
                                            FloatingLabelBehavior.always,
                                        border: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                        focusedErrorBorder:
                                            blueOutlineinputborder(),
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    TextFormField(
                                      //   validator: (value) {
                                      //     if (value!.isEmpty) {
                                      //       return 'fieldsAreMandatory'
                                      //           .trParams({'label': 'noOFPlantsAcre'.tr});
                                      //     }
                                      //     return null;
                                      //   },
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                              decimal: true),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(RegExp(
                                            r'^\d*\.?\d*$')), // Allows numbers & one decimal
                                      ],
                                      controller: _controller
                                          .noOfPlantsPerAcreController,
                                      decoration: InputDecoration(
                                        suffixIcon: const CustomTooltip(),
                                        hintText: 'noOFPlantsAcre'.tr,
                                        hintStyle:
                                            const TextStyle(fontSize: 14),
                                        labelText: 'noOFPlantsAcre'.tr,
                                        floatingLabelBehavior:
                                            FloatingLabelBehavior.always,
                                        border: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                        focusedErrorBorder:
                                            blueOutlineinputborder(),
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),

                                    GetBuilder<AdvisoryController>(
                                      builder: (_) {
                                        if (_controller
                                                .isAdvisoryInitializing ||
                                            _controller.levelList.isEmpty) {
                                          return const SizedBox(); // or CircularProgressIndicator()
                                        }

                                        return Align(
                                          alignment: Alignment.centerLeft,
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              requiredField("canopyLevel"),
                                              const SizedBox(height: 10),
                                              Wrap(
                                                spacing: 20,
                                                children: _controller.levelList
                                                    .map((level) {
                                                  return Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Radio<String>(
                                                        value:
                                                            '${level.levelId}',
                                                        groupValue: _controller
                                                            .selectedCanopyLevel,
                                                        onChanged: (value) {
                                                          setState(() {
                                                            _controller
                                                                    .selectedCanopyLevel =
                                                                value!;
                                                            _controller
                                                                .canopyName(level
                                                                    .levelName);
                                                            _canopyLevelError =
                                                                false;
                                                          });
                                                        },
                                                      ),
                                                      Text(
                                                        level.levelName ?? '',
                                                        style: const TextStyle(
                                                            fontSize: 14),
                                                      ),
                                                    ],
                                                  );
                                                }).toList(),
                                              ),
                                              if (_canopyLevelError)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 5),
                                                  child: Text(
                                                    'pleaseSelectAnOption'.tr,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),

                                    const SizedBox(
                                      height: 20,
                                    ),
                                    TextFormField(
                                      validator: (value) {
                                        if (value!.isEmpty) {
                                          return 'fieldsAreMandatory'.trParams({
                                            'label': 'averagePlantHeight'.tr
                                          });
                                        }
                                        return null;
                                      },
                                      controller: _controller
                                          .averagePlantHeightController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                              decimal: true),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(RegExp(
                                            r'^\d*\.?\d*$')), // Allows numbers & one decimal
                                      ],
                                      decoration: InputDecoration(
                                        suffixIcon: const CustomTooltip(),
                                        hintText: 'averagePlantHeight'.tr,
                                        hintStyle:
                                            const TextStyle(fontSize: 14),
                                        label: requiredField(
                                            "averagePlantHeight"), //'averagePlantHeight'.tr,
                                        floatingLabelBehavior:
                                            FloatingLabelBehavior.always,
                                        border: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                        focusedErrorBorder:
                                            blueOutlineinputborder(),
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    TextFormField(
                                      validator: (value) {
                                        if (value!.isEmpty) {
                                          return 'fieldsAreMandatory'.trParams({
                                            'label': 'averagePlantDiameter'.tr
                                          });
                                        }
                                        return null;
                                      },
                                      controller: _controller
                                          .averagePlantDiameterController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                              decimal: true),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(RegExp(
                                            r'^\d*\.?\d*$')), // Allows numbers & one decimal
                                      ],
                                      decoration: InputDecoration(
                                        suffixIcon: const CustomTooltip(),
                                        hintText: 'averagePlantDiameter'.tr,
                                        hintStyle:
                                            const TextStyle(fontSize: 14),
                                        label: requiredField(
                                            "averagePlantDiameter"),
                                        floatingLabelBehavior:
                                            FloatingLabelBehavior.always,
                                        border: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                        focusedErrorBorder:
                                            blueOutlineinputborder(),
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    TextFormField(
                                      validator: (value) {
                                        if (value!.isEmpty) {
                                          return 'fieldsAreMandatory'.trParams({
                                            'label': 'noOfFruitesFromPlant'.tr
                                          });
                                        }
                                        return null;
                                      },
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r'^\d+\.?\d{0,3}')),
                                      ],
                                      controller: _controller
                                          .noOfFruitsPerPlantController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                              decimal: false),
                                      decoration: InputDecoration(
                                        suffixIcon: const CustomTooltip(),
                                        hintText: 'noOfFruitesFromPlant'.tr,
                                        hintStyle:
                                            const TextStyle(fontSize: 14),
                                        label: requiredField(
                                            "noOfFruitesFromPlant"), //'noOfFruitesFromPlant'.tr,
                                        floatingLabelBehavior:
                                            FloatingLabelBehavior.always,
                                        border: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                        focusedErrorBorder:
                                            blueOutlineinputborder(),
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),

                                    GetBuilder<AdvisoryController>(
                                      builder: (_) {
                                        if (_controller
                                            .isAdvisoryInitializing) {
                                          return const SizedBox(); // or a loading indicator
                                        }

                                        // final otherColorId = _controller
                                        //     .leafColorList
                                        //     .firstWhere(
                                        //         (e) => e.leafColorName == 'Other')
                                        //     .leafColorId
                                        //     .toString();

                                        final otherColor = _controller
                                            .leafColorList
                                            .firstWhereOrNull((e) =>
                                                e.leafColorName
                                                    ?.toLowerCase() ==
                                                'other'.tr.toLowerCase());

                                        final otherColorId =
                                            otherColor?.leafColorId.toString();

                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            DropdownButtonFormField<String>(
                                              value: _controller.selectedOption,
                                              decoration: InputDecoration(
                                                label: requiredField(
                                                    "colorOfLeaves"),
                                                contentPadding:
                                                    const EdgeInsets.all(8),
                                                enabledBorder:
                                                    blueOutlineinputborder(),
                                                focusedBorder:
                                                    blueOutlineinputborder(),
                                                border:
                                                    blueOutlineinputborder(),
                                              ),
                                              items: _controller.leafColorList
                                                  .map((option) {
                                                return DropdownMenuItem<String>(
                                                  value:
                                                      '${option.leafColorId}',
                                                  child: Text(
                                                      option.leafColorName ??
                                                          ''),
                                                );
                                              }).toList(),
                                              onChanged: (value) {
                                                //  _controller.leafColorName(
                                                //       value.leafColorName);

                                                final selectedLeafColor =
                                                    _controller.leafColorList
                                                        .firstWhereOrNull(
                                                  (e) =>
                                                      e.leafColorId
                                                          .toString() ==
                                                      value,
                                                );

                                                if (selectedLeafColor != null) {
                                                  _controller.leafColorName
                                                      .value = selectedLeafColor
                                                          .leafColorName ??
                                                      '';
                                                }

                                                setState(() {
                                                  _controller.selectedOption =
                                                      value;

                                                  if (value != otherColorId) {
                                                    _controller
                                                        .leafColorController
                                                        .clear(); // Clear input if not 'Other'
                                                  }
                                                });
                                              },
                                              validator: (value) {
                                                if (value == null) {
                                                  return 'fieldsAreMandatory'
                                                      .trParams({
                                                    'label': 'colorOfLeaves'.tr
                                                  });
                                                }
                                                return null;
                                              },
                                            ),

                                            // Show extra input if "Other" selected
                                            if (_controller.selectedOption ==
                                                otherColorId) ...[
                                              const SizedBox(height: 20),
                                              TextFormField(
                                                controller: _controller
                                                    .leafColorController,
                                                validator: (value) {
                                                  if (_controller
                                                              .selectedOption ==
                                                          otherColorId &&
                                                      (value == null ||
                                                          value.isEmpty)) {
                                                    return 'fieldsAreMandatory'
                                                        .trParams({
                                                      'label':
                                                          'colorOfLeaves'.tr
                                                    });
                                                  }
                                                  return null;
                                                },
                                                decoration: InputDecoration(
                                                  hintText: 'colorOfLeaves'.tr,
                                                  hintStyle: const TextStyle(
                                                      fontSize: 14),
                                                  labelText: 'colorOfLeaves'.tr,
                                                  floatingLabelBehavior:
                                                      FloatingLabelBehavior
                                                          .always,
                                                  border:
                                                      blueOutlineinputborder(),
                                                  errorBorder:
                                                      blueOutlineinputborder(),
                                                  enabledBorder:
                                                      blueOutlineinputborder(),
                                                  focusedBorder:
                                                      blueOutlineinputborder(),
                                                  disabledBorder:
                                                      blueOutlineinputborder(),
                                                  focusedErrorBorder:
                                                      blueOutlineinputborder(),
                                                ),
                                              ),
                                            ],
                                          ],
                                        );
                                      },
                                    ),

                                    const SizedBox(
                                      height: 20,
                                    ),

                                    GetBuilder<AdvisoryController>(
                                      builder: (_) {
                                        if (_controller
                                            .isAdvisoryInitializing) {
                                          return const SizedBox(); // or CircularProgressIndicator()
                                        }

                                        final selectedStressCondition =
                                            _controller.stressConditionList
                                                .firstWhereOrNull((e) =>
                                                    '${e.stressConditionId}' ==
                                                    _controller
                                                        .stressCondition);

                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            DropdownButtonFormField<String>(
                                              value:
                                                  _controller.stressCondition,
                                              decoration: InputDecoration(
                                                label: requiredField(
                                                    "stressCondition"),
                                                contentPadding:
                                                    const EdgeInsets.all(8),
                                                enabledBorder:
                                                    blueOutlineinputborder(),
                                                focusedBorder:
                                                    blueOutlineinputborder(),
                                                border:
                                                    blueOutlineinputborder(),
                                              ),
                                              items: _controller
                                                  .stressConditionList
                                                  .map((option) {
                                                return DropdownMenuItem<String>(
                                                  value:
                                                      '${option.stressConditionId}',
                                                  child: Text(option
                                                          .stressConditionName ??
                                                      ''),
                                                );
                                              }).toList(),
                                              onChanged: (value) {
                                                setState(() {
                                                  _controller.stressCondition =
                                                      value;

                                                  final selected = _controller
                                                      .stressConditionList
                                                      .firstWhereOrNull((e) =>
                                                          '${e.stressConditionId}' ==
                                                          value);

                                                  // Set observable name
                                                  _controller
                                                      .stressConditionName
                                                      .value = selected
                                                          ?.stressConditionName ??
                                                      '';
                                                  if (selected
                                                          ?.stressConditionName ==
                                                      'None') {
                                                    _controller.stressLevel =
                                                        null;
                                                  }
                                                });
                                              },
                                              validator: (value) {
                                                if (value == null) {
                                                  return "pleaseSelectAnOption"
                                                      .tr; // Validation message
                                                }
                                                return null;
                                              },
                                            ),
                                            if (selectedStressCondition
                                                    ?.stressConditionId !=
                                                3) ...[
                                              const SizedBox(height: 20),
                                              DropdownButtonFormField<String>(
                                                value: _controller.stressLevel,
                                                decoration: InputDecoration(
                                                  labelText: "stressLevel".tr,
                                                  contentPadding:
                                                      const EdgeInsets.all(8),
                                                  enabledBorder:
                                                      blueOutlineinputborder(),
                                                  focusedBorder:
                                                      blueOutlineinputborder(),
                                                  border:
                                                      blueOutlineinputborder(),
                                                ),
                                                items: _controller.levelList
                                                    .map((option) {
                                                  return DropdownMenuItem<
                                                      String>(
                                                    value: '${option.levelId}',
                                                    child: Text(
                                                        option.levelName ?? ''),
                                                  );
                                                }).toList(),
                                                onChanged: (value) {
                                                  setState(() {
                                                    _controller.stressLevel =
                                                        value;
                                                    final selectedLevel = _controller
                                                        .levelList
                                                        .firstWhereOrNull((e) =>
                                                            '${e.levelId}' ==
                                                            value);

                                                    _controller.stressLevelName
                                                        .value = selectedLevel
                                                            ?.levelName ??
                                                        '';
                                                  });
                                                },
                                                validator: (value) {
                                                  if (_controller
                                                              .stressCondition !=
                                                          'none'.tr &&
                                                      value == null) {
                                                    return "pleaseSelectAnOption"
                                                        .tr; // Validation message
                                                  }
                                                  return null;
                                                },
                                              )
                                            ]
                                          ],
                                        );
                                      },
                                    ),
                                    if (_controller.clusterList.isNotEmpty)
                                      Column(
                                        children: [
                                          SizedBox(
                                            height: 20,
                                          ),
                                          DropdownButtonFormField<String>(
                                            value: _controller.clusterId,
                                            decoration: InputDecoration(
                                              labelText: "selectCluster".tr,
                                              contentPadding:
                                                  const EdgeInsets.all(8),
                                              enabledBorder:
                                                  blueOutlineinputborder(),
                                              focusedBorder:
                                                  blueOutlineinputborder(),
                                              border: blueOutlineinputborder(),
                                            ),
                                            items: _controller.clusterList
                                                .map((option) {
                                              return DropdownMenuItem<String>(
                                                value: '${option.id}',
                                                child: Text(
                                                    option.clusterName ?? ''),
                                              );
                                            }).toList(),
                                            onChanged: (value) {
                                              setState(() {
                                                _controller.clusterId = value;

                                                final selectedCluster =
                                                    _controller.clusterList
                                                        .firstWhereOrNull((e) =>
                                                            '${e.id}' == value);

                                                _controller.clusterName.value =
                                                    selectedCluster
                                                            ?.clusterName ??
                                                        '';
                                              });
                                            },
                                          ),
                                        ],
                                      ),

                                    const SizedBox(
                                      height: 20,
                                    ),

                                    Align(
                                        alignment: Alignment.bottomLeft,
                                        child:
                                            requiredField('haveAnyDisease'.tr)),
                                    // Radio Buttons for Yes/No Selection
                                    Row(
                                      children: [
                                        Radio<bool>(
                                          value: true,
                                          groupValue: _controller.hasDisease,
                                          onChanged: (value) {
                                            setState(() {
                                              _controller.hasDisease = value!;
                                              _diseaseError = false;
                                            });
                                          },
                                        ),
                                        Text("Yes".tr),
                                        const SizedBox(width: 20),
                                        Radio<bool>(
                                          value: false,
                                          groupValue: _controller.hasDisease,
                                          onChanged: (value) {
                                            setState(() {
                                              _controller.hasDisease = value!;
                                              _controller.diseaseList.clear();
                                              selectedDiseaseModel = null;
                                              _diseaseError = false;
                                              _controller.diseaseDataController
                                                  .clear();
                                              selectedLevelModel = null;
                                            });
                                          },
                                        ),
                                        Text("No".tr),
                                      ],
                                    ),
                                    if (_diseaseError)
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.only(top: 5),
                                          child: Text(
                                            'pleaseSelectAnOption'.tr,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                      ),
                                    const SizedBox(
                                      height: 20,
                                    ),

                                    if (_controller.hasDisease == true)
                                      Column(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: MLColors.black
                                                    .withOpacity(.3),
                                              ),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    // Text Field for Disease Name
                                                    Expanded(
                                                      flex: 2,
                                                      child: _controller
                                                              .diseaseListData
                                                              .isNotEmpty
                                                          ? DropdownButtonFormField<
                                                              DiseaseModel>(
                                                              value:
                                                                  selectedDiseaseModel,
                                                              isExpanded: true,
                                                              decoration:
                                                                  InputDecoration(
                                                                labelText:
                                                                    "selectDisease"
                                                                        .tr,
                                                                border:
                                                                    OutlineInputBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              8),
                                                                ),
                                                              ),
                                                              items: _controller
                                                                  .diseaseListData
                                                                  .map(
                                                                      (disease) {
                                                                return DropdownMenuItem<
                                                                    DiseaseModel>(
                                                                  value:
                                                                      disease,
                                                                  child: Text(
                                                                    disease.title ??
                                                                        '',
                                                                    overflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                  ),
                                                                );
                                                              }).toList(),
                                                              onChanged:
                                                                  (value) {
                                                                setState(() {
                                                                  selectedDiseaseModel =
                                                                      value;
                                                                });
                                                              },
                                                            )
                                                          : TextFormField(
                                                              controller:
                                                                  _controller
                                                                      .diseaseDataController,
                                                              decoration:
                                                                  InputDecoration(
                                                                labelText:
                                                                    "diseaseName"
                                                                        .tr,
                                                                border:
                                                                    OutlineInputBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              8),
                                                                ),
                                                              ),
                                                            ),
                                                    ),
                                                    const SizedBox(width: 10),

                                                    // Dropdown for Level - Modified to use API data
                                                    Expanded(
                                                      flex: 1,
                                                      child:
                                                          DropdownButtonFormField<
                                                              LevelModel>(
                                                        value:
                                                            selectedLevelModel,
                                                        decoration:
                                                            InputDecoration(
                                                          labelText: "level".tr,
                                                          // hintText: "level".tr,
                                                          border:
                                                              OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                          ),
                                                        ),
                                                        items: _controller
                                                            .levelList
                                                            .map((level) {
                                                          return DropdownMenuItem<
                                                              LevelModel>(
                                                            value: level,
                                                            child: Text(
                                                              level.levelName ??
                                                                  '',
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style:
                                                                  const TextStyle(
                                                                      fontSize:
                                                                          14),
                                                            ),
                                                          );
                                                        }).toList(),
                                                        onChanged: (value) {
                                                          setState(() {
                                                            selectedLevelModel =
                                                                value;
                                                          });
                                                        },
                                                        isExpanded: true,
                                                      ),
                                                    ),
                                                    SizedBox(width: 10),

                                                    if (selectedDiseaseModel !=
                                                            null &&
                                                        selectedDiseaseModel!
                                                                .filePath !=
                                                            null &&
                                                        selectedDiseaseModel!
                                                            .filePath!
                                                            .isNotEmpty)
                                                      hasInternet == false
                                                          ? const SizedBox()
                                                          : selectedDiseaseModel!
                                                                          .otherFile !=
                                                                      null &&
                                                                  selectedDiseaseModel!
                                                                      .otherFile!
                                                                      .isNotEmpty
                                                              ? InkWell(
                                                                  onTap: () {
                                                                    Get.to(() => ViewDiseasePestImages(
                                                                        url:
                                                                            '${selectedDiseaseModel!.filePath}',
                                                                        imageList:
                                                                            selectedDiseaseModel!
                                                                                .otherFile,
                                                                        tag:
                                                                            'image'));
                                                                  },
                                                                  child: Stack(
                                                                    children: [
                                                                      Container(
                                                                          height:
                                                                              50,
                                                                          width:
                                                                              50,
                                                                          decoration:
                                                                              BoxDecoration(
                                                                            borderRadius:
                                                                                BorderRadius.circular(8),
                                                                            border:
                                                                                Border.all(
                                                                              color: Colors.black.withOpacity(.3),
                                                                            ),
                                                                            image:
                                                                                DecorationImage(
                                                                              image: NetworkImage(selectedDiseaseModel!.filePath ?? ''),
                                                                              fit: BoxFit.cover,
                                                                            ),
                                                                          )),

                                                                      // White semi-transparent overlay (opacity layer)
                                                                      Container(
                                                                        height:
                                                                            50,
                                                                        width:
                                                                            50,
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          borderRadius:
                                                                              BorderRadius.circular(8),
                                                                          color: Colors
                                                                              .white
                                                                              .withOpacity(0.5), // Adjust to 0.3, 0.4, etc. if needed
                                                                        ),
                                                                      ),
                                                                      SizedBox(
                                                                        height:
                                                                            50,
                                                                        width:
                                                                            50,
                                                                        child: GridView
                                                                            .builder(
                                                                          shrinkWrap:
                                                                              true,
                                                                          physics:
                                                                              const NeverScrollableScrollPhysics(),
                                                                          itemCount: selectedDiseaseModel!.otherFile!.length > 4
                                                                              ? 4
                                                                              : selectedDiseaseModel!.otherFile!.length,
                                                                          gridDelegate:
                                                                              const SliverGridDelegateWithFixedCrossAxisCount(
                                                                            crossAxisCount:
                                                                                2,
                                                                            mainAxisSpacing:
                                                                                1,
                                                                            crossAxisSpacing:
                                                                                1,
                                                                          ),
                                                                          itemBuilder:
                                                                              (context, index) {
                                                                            final file =
                                                                                selectedDiseaseModel!.otherFile![index];
                                                                            final extraCount =
                                                                                selectedDiseaseModel!.otherFile!.length - 3;

                                                                            return Stack(
                                                                              children: [
                                                                                Container(
                                                                                  decoration: BoxDecoration(
                                                                                    // borderRadius: BorderRadius.circular(8),
                                                                                    border: Border.all(
                                                                                      color: Colors.black.withOpacity(.3),
                                                                                    ),
                                                                                    image: DecorationImage(
                                                                                      fit: BoxFit.cover,
                                                                                      image: NetworkImage(file.filePath!),
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                                // Show +N overlay on the last visible image if there are more than 4
                                                                                if (index == 3 && extraCount > 0)
                                                                                  Container(
                                                                                    color: Colors.black.withOpacity(0.5),
                                                                                    alignment: Alignment.center,
                                                                                    child: Text(
                                                                                      '+$extraCount',
                                                                                      style: const TextStyle(
                                                                                        color: Colors.white,
                                                                                        fontSize: 16,
                                                                                        fontWeight: FontWeight.bold,
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                              ],
                                                                            );
                                                                          },
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                )
                                                              : InkWell(
                                                                  onTap: () {
                                                                    Get.to(() =>
                                                                        ViewImageFullScreen(
                                                                            url:
                                                                                '${selectedDiseaseModel!.filePath}',
                                                                            tag:
                                                                                'image'));
                                                                  },
                                                                  child:
                                                                      Container(
                                                                    height: 50,
                                                                    width: 50,
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              8),
                                                                      border:
                                                                          Border
                                                                              .all(
                                                                        color: Colors
                                                                            .black
                                                                            .withOpacity(.3),
                                                                      ),
                                                                      image:
                                                                          DecorationImage(
                                                                        fit: BoxFit
                                                                            .cover,
                                                                        image: NetworkImage(
                                                                            '${selectedDiseaseModel!.filePath}'),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),

                                                    // Add Button
                                                    InkWell(
                                                      onTap: () {
                                                        if ((_controller.diseaseListData
                                                                        .isNotEmpty &&
                                                                    selectedDiseaseModel !=
                                                                        null ||
                                                                _controller
                                                                        .diseaseListData
                                                                        .isEmpty &&
                                                                    _controller
                                                                        .diseaseDataController
                                                                        .text
                                                                        .isNotEmpty) &&
                                                            selectedLevelModel !=
                                                                null) {
                                                          // Get the level from the level list
                                                          final level =
                                                              _controller
                                                                  .levelList
                                                                  .firstWhere(
                                                            (l) =>
                                                                l.levelId ==
                                                                selectedLevel,
                                                            orElse: () =>
                                                                LevelModel(
                                                                    levelId:
                                                                        '0',
                                                                    levelName:
                                                                        'Unknown'),
                                                          );
                                                          setState(() {
                                                            _controller
                                                                .diseaseList
                                                                .add({
                                                              "name": _controller
                                                                      .diseaseListData
                                                                      .isNotEmpty
                                                                  ? '${selectedDiseaseModel!.title}'
                                                                  : _controller
                                                                      .diseaseDataController
                                                                      .text,
                                                              "levelId":
                                                                  '${selectedLevelModel!.levelId}', // Store level ID instead of name
                                                              // Store level ID instead of name
                                                              "level":
                                                                  '${selectedLevelModel!.levelName}', // Store level name
                                                              'diseaseId': _controller
                                                                      .diseaseListData
                                                                      .isNotEmpty
                                                                  ? '${selectedDiseaseModel!.id}'
                                                                  : '',
                                                              'diseaseProductId': _controller
                                                                          .diseaseListData
                                                                          .isNotEmpty &&
                                                                      selectedDiseaseModel!
                                                                              .diseaseProductId !=
                                                                          null
                                                                  ? '${selectedDiseaseModel!.diseaseProductId}'
                                                                  : '',
                                                            });

                                                            // Reset fields after adding
                                                            if (_controller
                                                                .diseaseListData
                                                                .isNotEmpty) {
                                                              selectedDiseaseModel =
                                                                  null;
                                                            } else {
                                                              _controller
                                                                  .diseaseDataController
                                                                  .clear();
                                                            }
                                                            selectedLevelModel =
                                                                null;
                                                            _diseaseError =
                                                                false;
                                                          });
                                                        } else {
                                                          setState(() {
                                                            _diseaseError =
                                                                true;
                                                          });
                                                        }
                                                      },
                                                      child: const Icon(
                                                        Icons.add,
                                                        color: Colors.blue,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                if (_diseaseError)
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            top: 5),
                                                    child: Text(
                                                      _controller
                                                              .diseaseListData
                                                              .isNotEmpty
                                                          ? 'Please select disease and level'
                                                              .tr
                                                          : 'pleaseEnterDiseaseName'
                                                              .tr,
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color: Colors.red,
                                                      ),
                                                    ),
                                                  ),
                                                const SizedBox(height: 20),
                                                if (_controller.diseaseListData
                                                        .isNotEmpty &&
                                                    selectedDiseaseModel !=
                                                        null &&
                                                    selectedDiseaseModel!
                                                            .productName !=
                                                        null)
                                                  ListTile(
                                                    contentPadding:
                                                        const EdgeInsets.all(0),
                                                    title: Text(
                                                      selectedDiseaseModel
                                                              ?.productName ??
                                                          "",
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w600),
                                                    ),
                                                    subtitle: Text(
                                                      selectedDiseaseModel
                                                              ?.dosage ??
                                                          '',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                    trailing: selectedDiseaseModel!
                                                                    .productFilePath !=
                                                                null &&
                                                            selectedDiseaseModel!
                                                                .productFilePath!
                                                                .isNotEmpty
                                                        ? InkWell(
                                                            onTap: () {
                                                              Get.to(() =>
                                                                  ViewImageFullScreen(
                                                                      url:
                                                                          '${selectedDiseaseModel!.productFilePath}',
                                                                      tag:
                                                                          'image'));
                                                            },
                                                            child: Container(
                                                              height: 50,
                                                              width: 50,
                                                              margin:
                                                                  const EdgeInsets
                                                                      .only(
                                                                      left: 10),
                                                              decoration:
                                                                  BoxDecoration(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            8),
                                                                border:
                                                                    Border.all(
                                                                  color: Colors
                                                                      .black
                                                                      .withOpacity(
                                                                          .3),
                                                                ),
                                                                image:
                                                                    DecorationImage(
                                                                  image: NetworkImage(
                                                                      selectedDiseaseModel!
                                                                              .productFilePath ??
                                                                          ''),
                                                                  fit: BoxFit
                                                                      .cover,
                                                                ),
                                                              ),
                                                              // child: GridView
                                                              //     .builder(
                                                              //         itemCount:
                                                              //             selectedDiseaseModel!.otherFile?.length ??
                                                              //                 0,
                                                              //         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                                              //             crossAxisCount:
                                                              //                 2),
                                                              //         itemBuilder:
                                                              //             (_, index) {
                                                              //           return InkWell(
                                                              //             onTap:
                                                              //                 () {
                                                              //               Get.to(() => ViewImageFullScreen(
                                                              //                   url: '${selectedDiseaseModel!.otherFile![index].filePath}',
                                                              //                   imageList: selectedDiseaseModel!.otherFile!,
                                                              //                   tag: 'image'));
                                                              //             },
                                                              //             child:
                                                              //                 Image.network(
                                                              //               selectedDiseaseModel!.otherFile![index].filePath ??
                                                              //                   '',
                                                              //               fit:
                                                              //                   BoxFit.cover,
                                                              //             ),
                                                              //           );
                                                              //         })
                                                            ),
                                                          )
                                                        : const SizedBox(),
                                                  ),
                                                if (_controller
                                                    .diseaseList.isNotEmpty)
                                                  const SizedBox(height: 20),
                                                if (_controller
                                                    .diseaseList.isNotEmpty)
                                                  Label(
                                                      label:
                                                          "selectedDisease".tr),
                                                if (_controller
                                                    .diseaseList.isNotEmpty)
                                                  const SizedBox(height: 10),
                                                ListView(
                                                  shrinkWrap: true,
                                                  physics:
                                                      const NeverScrollableScrollPhysics(),
                                                  children: [
                                                    for (int index = 0;
                                                        index <
                                                            _controller
                                                                .diseaseList
                                                                .length;
                                                        index++) ...[
                                                      ListTile(
                                                        contentPadding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                vertical: 0,
                                                                horizontal: 0),
                                                        title: Text(_controller
                                                                .diseaseList[
                                                            index]["name"]!),
                                                        subtitle: Text(
                                                            "${"level".tr}: ${_getLevelNameById(int.parse(_controller.diseaseList[index]["levelId"]!))}"),
                                                        trailing: IconButton(
                                                          icon: const Icon(
                                                              Icons.delete,
                                                              color:
                                                                  Colors.red),
                                                          onPressed: () {
                                                            setState(() {
                                                              _controller
                                                                  .diseaseList
                                                                  .removeAt(
                                                                      index);
                                                            });
                                                          },
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                                if (_controller.hasDisease ==
                                                        true &&
                                                    _controller
                                                        .diseaseList.isEmpty)
                                                  Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              top: 5),
                                                      child: Text(
                                                        'PleaseAddAtLeastOneDesease'
                                                            .tr,
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                          color: Colors.red,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 20),
                                        ],
                                      ),

                                    Align(
                                        alignment: Alignment.bottomLeft,
                                        child: requiredField('haveAnyPest'.tr)),
                                    // Radio Buttons for Yes/No Selection
                                    Row(
                                      children: [
                                        Radio<bool>(
                                          value: true,
                                          groupValue: _controller.hasPest,
                                          onChanged: (value) {
                                            setState(() {
                                              _controller.hasPest = value!;
                                              _pestError = false;
                                            });
                                          },
                                        ),
                                        Text("Yes".tr),
                                        const SizedBox(width: 20),
                                        Radio<bool>(
                                          value: false,
                                          groupValue: _controller.hasPest,
                                          onChanged: (value) {
                                            setState(() {
                                              _controller.hasPest = value!;
                                              _controller.pestList.clear();
                                              selectedPestModel = null;
                                              _pestError = false;
                                              _controller.pestDataController
                                                  .clear();
                                              pestSelectedLevelModel = null;
                                            });
                                          },
                                        ),
                                        Text("No".tr),
                                      ],
                                    ),
                                    if (_pestError)
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.only(top: 5),
                                          child: Text(
                                            'pleaseSelectAnOption'.tr,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                      ),
                                    const SizedBox(
                                      height: 20,
                                    ),

                                    if (_controller.hasPest == true)
                                      Column(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: MLColors.black
                                                    .withOpacity(.3),
                                              ),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    // Pest Name Field
                                                    Expanded(
                                                      flex: 2,
                                                      child: _controller
                                                              .pestListData
                                                              .isNotEmpty
                                                          ? DropdownButtonFormField<
                                                              PestModel>(
                                                              value:
                                                                  selectedPestModel,
                                                              isExpanded: true,
                                                              decoration:
                                                                  InputDecoration(
                                                                labelText:
                                                                    "selectPest"
                                                                        .tr,
                                                                border:
                                                                    OutlineInputBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              8),
                                                                ),
                                                              ),
                                                              items: _controller
                                                                  .pestListData
                                                                  .map((pest) {
                                                                return DropdownMenuItem<
                                                                    PestModel>(
                                                                  value: pest,
                                                                  child: Text(
                                                                    pest.title ??
                                                                        '',
                                                                    overflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                    maxLines: 1,
                                                                  ),
                                                                );
                                                              }).toList(),
                                                              onChanged:
                                                                  (value) {
                                                                setState(() {
                                                                  selectedPestModel =
                                                                      value;
                                                                });
                                                              },
                                                            )
                                                          : TextFormField(
                                                              controller:
                                                                  _controller
                                                                      .pestDataController,
                                                              decoration:
                                                                  InputDecoration(
                                                                labelText:
                                                                    "pestName"
                                                                        .tr,
                                                                border:
                                                                    OutlineInputBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              8),
                                                                ),
                                                              ),
                                                            ),
                                                    ),
                                                    const SizedBox(width: 10),

                                                    // Level Dropdown - Modified to use API data
                                                    Expanded(
                                                      flex: 1,
                                                      child:
                                                          DropdownButtonFormField<
                                                              LevelModel>(
                                                        value:
                                                            pestSelectedLevelModel,
                                                        decoration:
                                                            InputDecoration(
                                                          labelText: "level".tr,
                                                          // hintText: "level".tr,
                                                          border:
                                                              OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                          ),
                                                        ),
                                                        items: _controller
                                                            .levelList
                                                            .map((level) {
                                                          return DropdownMenuItem<
                                                              LevelModel>(
                                                            value: level,
                                                            child: Text(
                                                              level.levelName ??
                                                                  '',
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style:
                                                                  const TextStyle(
                                                                      fontSize:
                                                                          14),
                                                            ),
                                                          );
                                                        }).toList(),
                                                        onChanged: (value) {
                                                          setState(() {
                                                            pestSelectedLevelModel =
                                                                value;
                                                          });
                                                        },
                                                        isExpanded: true,
                                                      ),
                                                    ),

                                                    // Pest Image Preview
                                                    // if (selectedPestModel !=
                                                    //         null &&
                                                    //     selectedPestModel!
                                                    //             .filePath !=
                                                    //         null &&
                                                    //     selectedPestModel!
                                                    //         .filePath!.isNotEmpty)
                                                    //   InkWell(
                                                    //     onTap: () {
                                                    //       Get.to(() =>
                                                    //           ViewImageFullScreen(
                                                    //               url:
                                                    //                   '${selectedPestModel!.filePath}',
                                                    //               tag: 'image'));
                                                    //     },
                                                    //     child: Container(
                                                    //       height: 50,
                                                    //       width: 50,
                                                    //       margin: const EdgeInsets
                                                    //           .only(left: 10),
                                                    //       decoration:
                                                    //           BoxDecoration(
                                                    //         borderRadius:
                                                    //             BorderRadius
                                                    //                 .circular(8),
                                                    //         border: Border.all(
                                                    //           color: Colors.black
                                                    //               .withOpacity(
                                                    //                   .3),
                                                    //         ),
                                                    //         image:
                                                    //             DecorationImage(
                                                    //           image: NetworkImage(
                                                    //               selectedPestModel!
                                                    //                       .filePath ??
                                                    //                   ''),
                                                    //           fit: BoxFit.cover,
                                                    //         ),
                                                    //       ),
                                                    //     ),
                                                    //   ),

                                                    SizedBox(
                                                      width: 10,
                                                    ),
                                                    // Pest image preview (if available)
                                                    if (selectedPestModel !=
                                                            null &&
                                                        selectedPestModel!
                                                                .filePath !=
                                                            null &&
                                                        selectedPestModel!
                                                            .filePath!
                                                            .isNotEmpty)
                                                      hasInternet == false
                                                          ? const SizedBox()
                                                          : selectedPestModel!
                                                                          .otherFile !=
                                                                      null &&
                                                                  selectedPestModel!
                                                                      .otherFile!
                                                                      .isNotEmpty
                                                              ? InkWell(
                                                                  onTap: () {
                                                                    Get.to(() => ViewDiseasePestImages(
                                                                        url:
                                                                            '${selectedPestModel!.filePath}',
                                                                        imageList:
                                                                            selectedPestModel!
                                                                                .otherFile,
                                                                        tag:
                                                                            'image'));
                                                                  },
                                                                  child: Stack(
                                                                    children: [
                                                                      Container(
                                                                          height:
                                                                              50,
                                                                          width:
                                                                              50,
                                                                          decoration:
                                                                              BoxDecoration(
                                                                            borderRadius:
                                                                                BorderRadius.circular(8),
                                                                            border:
                                                                                Border.all(
                                                                              color: Colors.black.withOpacity(.3),
                                                                            ),
                                                                            color:
                                                                                Colors.white.withOpacity(.5),
                                                                            image:
                                                                                DecorationImage(
                                                                              image: NetworkImage(selectedPestModel!.filePath ?? ''),
                                                                              fit: BoxFit.cover,
                                                                            ),
                                                                          )),
                                                                      // White semi-transparent overlay (opacity layer)
                                                                      Container(
                                                                        height:
                                                                            50,
                                                                        width:
                                                                            50,
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          borderRadius:
                                                                              BorderRadius.circular(8),
                                                                          color: Colors
                                                                              .white
                                                                              .withOpacity(0.5), // Adjust to 0.3, 0.4, etc. if needed
                                                                        ),
                                                                      ),
                                                                      SizedBox(
                                                                        height:
                                                                            50,
                                                                        width:
                                                                            50,
                                                                        child: GridView
                                                                            .builder(
                                                                          shrinkWrap:
                                                                              true,
                                                                          physics:
                                                                              const NeverScrollableScrollPhysics(),
                                                                          itemCount: selectedPestModel!.otherFile!.length > 4
                                                                              ? 4
                                                                              : selectedPestModel!.otherFile!.length,
                                                                          gridDelegate:
                                                                              const SliverGridDelegateWithFixedCrossAxisCount(
                                                                            crossAxisCount:
                                                                                2,
                                                                            mainAxisSpacing:
                                                                                1,
                                                                            crossAxisSpacing:
                                                                                1,
                                                                          ),
                                                                          itemBuilder:
                                                                              (context, index) {
                                                                            final file =
                                                                                selectedPestModel!.otherFile![index];
                                                                            final extraCount =
                                                                                selectedPestModel!.otherFile!.length - 3;

                                                                            return Stack(
                                                                              children: [
                                                                                Container(
                                                                                  decoration: BoxDecoration(
                                                                                    // borderRadius: BorderRadius.circular(8),
                                                                                    border: Border.all(
                                                                                      color: Colors.black.withOpacity(.3),
                                                                                    ),
                                                                                    image: DecorationImage(
                                                                                      fit: BoxFit.cover,
                                                                                      image: NetworkImage(file.filePath!),
                                                                                    ),
                                                                                  ),
                                                                                ),

                                                                                // Show +N overlay on the last visible image if there are more than 4
                                                                                if (index == 3 && extraCount > 0)
                                                                                  Container(
                                                                                    color: Colors.black.withOpacity(0.5),
                                                                                    alignment: Alignment.center,
                                                                                    child: Text(
                                                                                      '+$extraCount',
                                                                                      style: const TextStyle(
                                                                                        color: Colors.white,
                                                                                        fontSize: 16,
                                                                                        fontWeight: FontWeight.bold,
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                              ],
                                                                            );
                                                                          },
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                )
                                                              : InkWell(
                                                                  onTap: () {
                                                                    Get.to(() =>
                                                                        ViewImageFullScreen(
                                                                            url:
                                                                                '${selectedPestModel!.filePath}',
                                                                            tag:
                                                                                'image'));
                                                                  },
                                                                  child:
                                                                      Container(
                                                                    height: 50,
                                                                    width: 50,
                                                                    margin: const EdgeInsets
                                                                        .only(
                                                                        left:
                                                                            10),
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              8),
                                                                      border:
                                                                          Border
                                                                              .all(
                                                                        color: Colors
                                                                            .black
                                                                            .withOpacity(.3),
                                                                      ),
                                                                      image:
                                                                          DecorationImage(
                                                                        image: NetworkImage(selectedPestModel!.filePath ??
                                                                            ''),
                                                                        fit: BoxFit
                                                                            .cover,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),

                                                    // Add Button
                                                    InkWell(
                                                      onTap: () {
                                                        if ((_controller.pestListData
                                                                        .isNotEmpty &&
                                                                    selectedPestModel !=
                                                                        null ||
                                                                _controller
                                                                        .pestListData
                                                                        .isEmpty &&
                                                                    _controller
                                                                        .pestDataController
                                                                        .text
                                                                        .isNotEmpty) &&
                                                            pestSelectedLevelModel !=
                                                                null) {
                                                          // Get the level from the level list using the ID
                                                          // final level =
                                                          //     _controller
                                                          //         .levelList
                                                          //         .firstWhere(
                                                          //   (l) =>
                                                          //       l.levelId ==
                                                          //       selectedLevel, // Compare with levelId
                                                          //   orElse: () =>
                                                          //       LevelModel(
                                                          //           levelId: '0',
                                                          //           levelName:
                                                          //               'Unknown'),
                                                          // );

                                                          setState(() {
                                                            _controller.pestList
                                                                .add({
                                                              "name": _controller
                                                                      .pestListData
                                                                      .isNotEmpty
                                                                  ? '${selectedPestModel!.title}'
                                                                  : _controller
                                                                      .pestDataController
                                                                      .text,
                                                              "levelId":
                                                                  '${pestSelectedLevelModel!.levelId}', // Store level ID instead of name
                                                              // Store level ID instead of name
                                                              "level":
                                                                  '${pestSelectedLevelModel!.levelName}',
                                                              // "levelId":
                                                              //     '$selectedLevel', // Store level ID
                                                              // "levelName":
                                                              //     '${level.levelName}', // Store level name
                                                              'pestId': _controller
                                                                      .pestListData
                                                                      .isNotEmpty
                                                                  ? '${selectedPestModel!.id}'
                                                                  : '',
                                                              'pestProductId': _controller
                                                                          .pestListData
                                                                          .isNotEmpty &&
                                                                      selectedPestModel!
                                                                              .pestProductId !=
                                                                          null
                                                                  ? '${selectedPestModel!.pestProductId}'
                                                                  : '',
                                                            });

                                                            // Reset fields after adding
                                                            if (_controller
                                                                .pestListData
                                                                .isNotEmpty) {
                                                              selectedPestModel =
                                                                  null;
                                                            } else {
                                                              _controller
                                                                  .pestDataController
                                                                  .clear();
                                                            }
                                                            pestSelectedLevelModel =
                                                                null;
                                                            _pestError = false;
                                                          });
                                                        } else {
                                                          setState(() {
                                                            _pestError = true;
                                                          });
                                                        }
                                                      },
                                                      child: const Icon(
                                                        Icons.add,
                                                        color: Colors.blue,
                                                      ),
                                                    ),
                                                  ],
                                                ),

                                                SizedBox(
                                                  height: _controller
                                                          .pestListData
                                                          .isNotEmpty
                                                      ? 20
                                                      : 0,
                                                ),

                                                // Selected Pest Product Info
                                                if (_controller.pestListData
                                                        .isNotEmpty &&
                                                    selectedPestModel != null &&
                                                    selectedPestModel!
                                                            .productName !=
                                                        null)
                                                  ListTile(
                                                    contentPadding:
                                                        const EdgeInsets.all(0),
                                                    title: Text(
                                                      selectedPestModel
                                                              ?.productName ??
                                                          "",
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w600),
                                                    ),
                                                    subtitle: Text(
                                                      selectedPestModel
                                                              ?.dosage ??
                                                          '',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                    trailing: hasInternet ==
                                                            false
                                                        ? const SizedBox()
                                                        : selectedPestModel!
                                                                        .productFilePath !=
                                                                    null &&
                                                                selectedPestModel!
                                                                    .productFilePath!
                                                                    .isNotEmpty
                                                            ? selectedPestModel!
                                                                            .productFilePath !=
                                                                        null &&
                                                                    selectedPestModel!
                                                                        .productFilePath!
                                                                        .isNotEmpty
                                                                ? InkWell(
                                                                    onTap: () {
                                                                      Get.to(() => ViewImageFullScreen(
                                                                          url:
                                                                              '${selectedPestModel!.productFilePath}',
                                                                          tag:
                                                                              'image'));
                                                                    },
                                                                    child:
                                                                        Container(
                                                                      height:
                                                                          50,
                                                                      width: 50,
                                                                      margin: const EdgeInsets
                                                                          .only(
                                                                          left:
                                                                              10),
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        borderRadius:
                                                                            BorderRadius.circular(8),
                                                                        border:
                                                                            Border.all(
                                                                          color: Colors
                                                                              .black
                                                                              .withOpacity(.3),
                                                                        ),
                                                                        image:
                                                                            DecorationImage(
                                                                          image:
                                                                              NetworkImage(selectedPestModel!.productFilePath ?? ''),
                                                                          fit: BoxFit
                                                                              .cover,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  )
                                                                : const SizedBox()
                                                            : const SizedBox(),
                                                  ),

                                                // Selected Pests List
                                                if (_controller
                                                    .pestList.isNotEmpty)
                                                  const SizedBox(height: 20),

                                                if (_controller
                                                    .pestList.isNotEmpty)
                                                  Label(
                                                      label: "selectedPest".tr),

                                                if (_controller
                                                    .pestList.isNotEmpty)
                                                  const SizedBox(height: 10),

                                                ListView(
                                                  shrinkWrap: true,
                                                  physics:
                                                      const NeverScrollableScrollPhysics(),
                                                  children: [
                                                    for (int index = 0;
                                                        index <
                                                            _controller.pestList
                                                                .length;
                                                        index++) ...[
                                                      ListTile(
                                                        contentPadding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                vertical: 0,
                                                                horizontal: 0),
                                                        title: Text(_controller
                                                                .pestList[index]
                                                            ["name"]!),
                                                        subtitle: Text(
                                                            "${'level'.tr}: ${_getLevelNameById(int.parse(_controller.pestList[index]["levelId"]!))}"),
                                                        trailing: IconButton(
                                                          icon: const Icon(
                                                              Icons.delete,
                                                              color:
                                                                  Colors.red),
                                                          onPressed: () {
                                                            setState(() {
                                                              _controller
                                                                  .pestList
                                                                  .removeAt(
                                                                      index);
                                                            });
                                                          },
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),

                                                // Error message if no pests added
                                                if (_controller.hasPest ==
                                                        true &&
                                                    _controller
                                                        .pestList.isEmpty)
                                                  Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              top: 5),
                                                      child: Text(
                                                        _controller.pestListData
                                                                .isNotEmpty
                                                            ? 'pleaseSelectPestAndLevel'
                                                                .tr
                                                            : 'PleaseAddAtLeastOnePest'
                                                                .tr,
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                          color: Colors.red,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 20),
                                        ],
                                      ),
                                    PhysiologicalDisorderNutrientDropDown(
                                      controller: _controller,
                                    ),

                                    // const SizedBox(height: 20),

                                    TextFormField(
                                      validator: (value) {
                                        // Parse the value of `noOfFruitsPerPlantController` as a number
                                        final noOfFruits = double.tryParse(
                                                _controller
                                                    .noOfFruitsPerPlantController
                                                    .text) ??
                                            0;
                                        if (noOfFruits >= 10) {
                                          // If the value in `fruitQualityController` is empty, show a validation error
                                          if (value == null || value.isEmpty) {
                                            return 'fieldsAreMandatory'
                                                .trParams({
                                              'label': 'fruitQuality'.tr
                                            });
                                          }
                                        }
                                        return null;
                                      },
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r'^\d+\.?\d{0,3}')),
                                      ],
                                      keyboardType: TextInputType.number,
                                      controller:
                                          _controller.fruitQualityController,
                                      decoration: InputDecoration(
                                        suffixIcon: const CustomTooltip(),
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
                                        labelText: 'fruitQuality'.tr,
                                      ),
                                      style:
                                          const TextStyle(color: Colors.black),
                                    ),

                                    const SizedBox(
                                      height: 20,
                                    ),
                                    TextFormField(
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'fieldsAreMandatory'.trParams({
                                            'label': 'overAllPlantHealth'.tr
                                          });
                                        }
                                        return null;
                                      },
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r'^\d+\.?\d{0,3}')),
                                      ],
                                      keyboardType: TextInputType.number,
                                      controller: _controller
                                          .overallPlantHealthController,
                                      decoration: InputDecoration(
                                        suffixIcon: const CustomTooltip(),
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
                                        label:
                                            requiredField("overAllPlantHealth"),

                                        //  'overAllPlantHealth'.tr,
                                      ),
                                      style:
                                          const TextStyle(color: Colors.black),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),

                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          0, 10, 10, 10),
                                      child: Label(
                                        label: 'imageNote'.tr,
                                        color: Colors.red,
                                      ),
                                    ),
                                    Align(
                                        alignment: Alignment.centerLeft,
                                        child: Label(
                                          label: 'capturePhotos'.tr,
                                          fontSize: 18,
                                        )),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    SizedBox(
                                      height: Get.height * 0.15,
                                      child: Row(
                                        children: [
                                          Expanded(
                                              child: _controller
                                                      .isImage1Selected.value
                                                  ? Stack(
                                                      children: [
                                                        Image.file(
                                                          File(_controller
                                                              .image1!
                                                              .imageFile
                                                              .path),
                                                          fit: BoxFit.fill,
                                                        ),
                                                        Positioned(
                                                          top: 0,
                                                          right: 15,
                                                          child:
                                                              GestureDetector(
                                                            onTap: () {
                                                              _controller
                                                                  .isImage1Selected
                                                                  .value = false;
                                                              _controller
                                                                      .image1 =
                                                                  null;
                                                            },
                                                            child: const Icon(
                                                              Icons.cancel,
                                                              color: MLColors
                                                                  .newBlueColor,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  : GestureDetector(
                                                      onTap: () {
                                                        _controller
                                                            .pickImage(1);
                                                      },
                                                      child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Colors
                                                                .grey.shade100,
                                                            border: Border.all(
                                                                color: MLColors
                                                                    .newAppBarColor),
                                                            borderRadius:
                                                                const BorderRadius
                                                                    .all(Radius
                                                                        .circular(
                                                                            15)),
                                                          ),
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(45),
                                                          child: const Icon(Icons
                                                              .add_a_photo)),
                                                    )),
                                          const SizedBox(
                                            width: 10,
                                          ),
                                          Expanded(
                                              child: _controller
                                                      .isImage2Selected.value
                                                  ? Stack(
                                                      children: [
                                                        Image.file(
                                                          File(_controller
                                                              .image2!
                                                              .imageFile
                                                              .path),
                                                          fit: BoxFit.fill,
                                                        ),
                                                        Positioned(
                                                          top: 0,
                                                          right: 0,
                                                          child:
                                                              GestureDetector(
                                                            onTap: () {
                                                              _controller
                                                                  .isImage2Selected
                                                                  .value = false;
                                                              _controller
                                                                      .image2 =
                                                                  null;
                                                            },
                                                            child: const Icon(
                                                              Icons.cancel,
                                                              color: MLColors
                                                                  .newBlueColor,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  : GestureDetector(
                                                      onTap: () {
                                                        // _controller.image2 = null;
                                                        // _controller.isImage2Selected.value =
                                                        //     false;
                                                        _controller
                                                            .pickImage(2);
                                                      },
                                                      child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Colors
                                                                .grey.shade100,
                                                            border: Border.all(
                                                                color: MLColors
                                                                    .newAppBarColor),
                                                            borderRadius:
                                                                const BorderRadius
                                                                    .all(Radius
                                                                        .circular(
                                                                            15)),
                                                          ),
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(45),
                                                          child: const Icon(Icons
                                                              .add_a_photo)),
                                                    )),
                                          const SizedBox(
                                            width: 10,
                                          ),
                                          Expanded(
                                              child: _controller
                                                      .isImage3Selected.value
                                                  ? Stack(
                                                      children: [
                                                        Image.file(
                                                          File(_controller
                                                              .image3!
                                                              .imageFile
                                                              .path),
                                                          fit: BoxFit.fill,
                                                        ),
                                                        Positioned(
                                                          top: 0,
                                                          right: 0,
                                                          child:
                                                              GestureDetector(
                                                            onTap: () {
                                                              _controller
                                                                  .isImage3Selected
                                                                  .value = false;
                                                              _controller
                                                                      .image3 =
                                                                  null;
                                                            },
                                                            child: const Icon(
                                                              Icons.cancel,
                                                              color: MLColors
                                                                  .newBlueColor,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  : GestureDetector(
                                                      onTap: () {
                                                        // _controller.image3 = null;
                                                        // _controller.isImage3Selected.value =
                                                        //     false;
                                                        _controller
                                                            .pickImage(3);
                                                      },
                                                      child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Colors
                                                                .grey.shade100,
                                                            border: Border.all(
                                                                color: MLColors
                                                                    .newAppBarColor),
                                                            borderRadius:
                                                                const BorderRadius
                                                                    .all(Radius
                                                                        .circular(
                                                                            15)),
                                                          ),
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(45),
                                                          child: const Icon(Icons
                                                              .add_a_photo)),
                                                    )),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: Get.height * 0.15,
                                      child: Row(
                                        children: [
                                          Expanded(
                                              child: _controller
                                                      .isImage4Selected.value
                                                  ? Stack(
                                                      children: [
                                                        Image.file(
                                                          File(_controller
                                                              .image4!
                                                              .imageFile
                                                              .path),
                                                          fit: BoxFit.fill,
                                                        ),
                                                        Positioned(
                                                          top: 0,
                                                          right: 15,
                                                          child:
                                                              GestureDetector(
                                                            onTap: () {
                                                              _controller
                                                                  .isImage4Selected
                                                                  .value = false;
                                                              _controller
                                                                      .image4 =
                                                                  null;
                                                            },
                                                            child: const Icon(
                                                              Icons.cancel,
                                                              color: MLColors
                                                                  .newBlueColor,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  : GestureDetector(
                                                      onTap: () {
                                                        _controller
                                                            .pickImage(4);
                                                      },
                                                      child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Colors
                                                                .grey.shade100,
                                                            border: Border.all(
                                                                color: MLColors
                                                                    .newAppBarColor),
                                                            borderRadius:
                                                                const BorderRadius
                                                                    .all(Radius
                                                                        .circular(
                                                                            15)),
                                                          ),
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(45),
                                                          child: const Icon(Icons
                                                              .add_a_photo)),
                                                    )),
                                          const SizedBox(
                                            width: 10,
                                          ),
                                          Expanded(
                                              child: _controller
                                                      .isImage5Selected.value
                                                  ? Stack(
                                                      children: [
                                                        Image.file(
                                                          File(_controller
                                                              .image5!
                                                              .imageFile
                                                              .path),
                                                          fit: BoxFit.fill,
                                                        ),
                                                        Positioned(
                                                          top: 0,
                                                          right: 0,
                                                          child:
                                                              GestureDetector(
                                                            onTap: () {
                                                              _controller
                                                                  .isImage5Selected
                                                                  .value = false;
                                                              _controller
                                                                      .image5 =
                                                                  null;
                                                            },
                                                            child: const Icon(
                                                              Icons.cancel,
                                                              color: MLColors
                                                                  .newBlueColor,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  : GestureDetector(
                                                      onTap: () {
                                                        // _controller.image2 = null;
                                                        // _controller.isImage2Selected.value =
                                                        //     false;
                                                        _controller
                                                            .pickImage(5);
                                                      },
                                                      child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Colors
                                                                .grey.shade100,
                                                            border: Border.all(
                                                                color: MLColors
                                                                    .newAppBarColor),
                                                            borderRadius:
                                                                const BorderRadius
                                                                    .all(Radius
                                                                        .circular(
                                                                            15)),
                                                          ),
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(45),
                                                          child: const Icon(Icons
                                                              .add_a_photo)),
                                                    )),
                                          const SizedBox(
                                            width: 10,
                                          ),
                                          Expanded(
                                              child: _controller
                                                      .isImage6Selected.value
                                                  ? Stack(
                                                      children: [
                                                        Image.file(
                                                          File(_controller
                                                              .image6!
                                                              .imageFile
                                                              .path),
                                                          fit: BoxFit.fill,
                                                        ),
                                                        Positioned(
                                                          top: 0,
                                                          right: 0,
                                                          child:
                                                              GestureDetector(
                                                            onTap: () {
                                                              _controller
                                                                  .isImage6Selected
                                                                  .value = false;
                                                              _controller
                                                                      .image6 =
                                                                  null;
                                                            },
                                                            child: const Icon(
                                                              Icons.cancel,
                                                              color: MLColors
                                                                  .newBlueColor,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  : GestureDetector(
                                                      onTap: () {
                                                        // _controller.image3 = null;
                                                        // _controller.isImage3Selected.value =
                                                        //     false;
                                                        _controller
                                                            .pickImage(6);
                                                      },
                                                      child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Colors
                                                                .grey.shade100,
                                                            border: Border.all(
                                                                color: MLColors
                                                                    .newAppBarColor),
                                                            borderRadius:
                                                                const BorderRadius
                                                                    .all(Radius
                                                                        .circular(
                                                                            15)),
                                                          ),
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(45),
                                                          child: const Icon(Icons
                                                              .add_a_photo)),
                                                    )),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(
                                      height: 15,
                                    ),
                                    _controller.isImageNotPickedError.value
                                        ? const SizedBox(
                                            height: 10,
                                          )
                                        : const SizedBox(),
                                    _controller.isImageNotPickedError.value
                                        ? Label(
                                            label: 'imageError'.tr,
                                            color: Colors.red,
                                          )
                                        : const SizedBox(),
                                    Row(
                                      children: [
                                        Label(
                                          label: 'remarks'.tr,
                                          fontSize: 18,
                                        ),
                                        const Spacer(),
                                        GestureDetector(
                                            onTap: () {
                                              _controller.isAudioSelected
                                                  .value = false;
                                              _controller.audioFile = null;
                                              _controller.audioPath = '';
                                              _controller.isAudioNotPickedError
                                                  .value = false;
                                            },
                                            child: Label(
                                              label: 'text'.tr,
                                              fontSize: 18,
                                            )),
                                        CupertinoSwitch(
                                          thumbColor: knewTextColor,
                                          inactiveTrackColor:
                                              const Color.fromRGBO(
                                                  214, 227, 255, 1),
                                          activeTrackColor:
                                              const Color.fromRGBO(
                                                  214, 227, 255, 1),
                                          value:
                                              _controller.isAudioSelected.value,
                                          onChanged: (value) {
                                            _controller.isAudioSelected.value =
                                                value;

                                            if (_controller
                                                    .isAudioSelected.value ==
                                                true) {
                                              _controller.remarkController
                                                  .clear();
                                            } else {
                                              _controller.audioFile = null;
                                              _controller.audioPath = '';
                                              _controller.isRecording.value =
                                                  false;
                                            }
                                          },
                                        ),
                                        GestureDetector(
                                            onTap: () {
                                              _controller
                                                  .isAudioSelected.value = true;
                                              _controller.remarkController
                                                  .clear();
                                              _controller.recoding_now.value =
                                                  true;
                                            },
                                            child: Label(
                                              label: 'audio'.tr,
                                              fontSize: 18,
                                            )),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    _controller.isAudioSelected.value
                                        ? Column(
                                            children: [
                                              LanguageDropdown(
                                                onLanguageChanged: (value) {
                                                  _controller
                                                      .selectedRecordingLanguage(
                                                          value);
                                                },
                                              ),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  _controller.recoding_now.value
                                                      ? IconButton(
                                                          icon: !(_controller
                                                                  .isRecording
                                                                  .value)
                                                              ? Column(
                                                                  children: [
                                                                    Container(
                                                                      padding: const EdgeInsets
                                                                          .all(
                                                                          10),
                                                                      decoration: BoxDecoration(
                                                                          shape: BoxShape
                                                                              .circle,
                                                                          color: Colors
                                                                              .grey
                                                                              .shade200),
                                                                      child:
                                                                          const Icon(
                                                                        Icons
                                                                            .mic_none,
                                                                        color: MLColors
                                                                            .newAppBarColor,
                                                                        size:
                                                                            40,
                                                                      ),
                                                                    ),
                                                                    const SizedBox(
                                                                      height:
                                                                          10,
                                                                    ),
                                                                    Label(
                                                                        label: 'micInstruction'
                                                                            .tr),
                                                                    _controller
                                                                            .isAudioNotPickedError
                                                                            .value
                                                                        ? const SizedBox(
                                                                            height:
                                                                                10,
                                                                          )
                                                                        : const SizedBox(),
                                                                    _controller
                                                                            .isAudioNotPickedError
                                                                            .value
                                                                        ? Label(
                                                                            label:
                                                                                'pleaseRecord'.tr,
                                                                            color:
                                                                                Colors.red,
                                                                          )
                                                                        : const SizedBox()
                                                                  ],
                                                                )
                                                              : Column(
                                                                  children: [
                                                                    Container(
                                                                      padding: const EdgeInsets
                                                                          .all(
                                                                          10),
                                                                      decoration: BoxDecoration(
                                                                          shape: BoxShape
                                                                              .circle,
                                                                          color: Colors
                                                                              .grey
                                                                              .shade200),
                                                                      child: const Icon(
                                                                          Icons
                                                                              .fiber_manual_record,
                                                                          color: Colors
                                                                              .red,
                                                                          size:
                                                                              40),
                                                                    ),
                                                                    const SizedBox(
                                                                      height:
                                                                          10,
                                                                    ),
                                                                    Label(
                                                                        label: 'clickStop'
                                                                            .tr)
                                                                  ],
                                                                ),
                                                          onPressed: _controller
                                                                  .isRecording
                                                                  .value
                                                              ? _controller
                                                                  .stopRecording
                                                              : _controller
                                                                  .startRecording,
                                                        )
                                                      : Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Label(
                                                                label:
                                                                    'playRecording'
                                                                        .tr),
                                                            //Spacer(),
                                                            Row(
                                                              children: [
                                                                IconButton(
                                                                  icon: !(_controller
                                                                          .playing
                                                                          .value)
                                                                      ? const Icon(
                                                                          Icons
                                                                              .play_circle,
                                                                          color: Colors
                                                                              .green,
                                                                          size:
                                                                              30)
                                                                      : const Icon(
                                                                          Icons
                                                                              .pause_circle,
                                                                          color: Colors
                                                                              .green,
                                                                          size:
                                                                              30),
                                                                  onPressed: !(_controller
                                                                          .playing
                                                                          .value)
                                                                      ? _controller
                                                                          .playRecording
                                                                      : _controller
                                                                          .pauseRecording,
                                                                ),
                                                              ],
                                                            ),
                                                            const SizedBox(
                                                              width: 20,
                                                            ),
                                                            IconButton(
                                                              icon: const Icon(
                                                                  Icons.delete,
                                                                  color: Colors
                                                                      .black,
                                                                  size: 30),
                                                              onPressed: _controller
                                                                  .deleteRecording,
                                                            ),
                                                          ],
                                                        ),
                                                ],
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                        0, 0, 10, 10),
                                                child: Label(
                                                  label: 'audioNote'.tr,
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ],
                                          )
                                        : TextFormField(
                                            validator: (value) {
                                              if (value!.isEmpty &&
                                                  _controller.isAudioSelected
                                                          .value ==
                                                      false) {
                                                return 'enterResponse'.tr;
                                              } else if (value.length > 1000) {
                                                return 'above5KAlert'.tr;
                                              }
                                              return null;
                                            },
                                            maxLines: 3,
                                            maxLength: 1000,
                                            onChanged: (value) {
                                              if (value.length > 1000) {
                                                // Trim input to 1000 characters
                                                _controller
                                                        .remarkController.text =
                                                    value.substring(0, 1000);
                                                _controller.remarkController
                                                        .selection =
                                                    TextSelection.fromPosition(
                                                  const TextPosition(
                                                      offset: 1000),
                                                );
                                              }
                                            },
                                            controller:
                                                _controller.remarkController,
                                            decoration: InputDecoration(
                                              hintText: 'typingHint'.tr,
                                              hintStyle:
                                                  const TextStyle(fontSize: 14),
                                              label: requiredField(
                                                  "EnterText"), //'EnterResponse'.tr,
                                              floatingLabelBehavior:
                                                  FloatingLabelBehavior.always,
                                              border: blueOutlineinputborder(),
                                              errorBorder:
                                                  blueOutlineinputborder(),
                                              enabledBorder:
                                                  blueOutlineinputborder(),
                                              focusedBorder:
                                                  blueOutlineinputborder(),
                                              disabledBorder:
                                                  blueOutlineinputborder(),
                                              focusedErrorBorder:
                                                  blueOutlineinputborder(),
                                              counterText: '',
                                            ),
                                          ),

                                    const SizedBox(
                                      height: 20,
                                    ),
                                    _controller.isCreatingTicket.value
                                        ? const Center(
                                            child: CircularProgressIndicator())
                                        : Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: _controller
                                                        .isCreatingTicket.value
                                                    ? const Center(
                                                        child:
                                                            CircularProgressIndicator())
                                                    : MLButton(
                                                        onTap: () async {
                                                          if (!_controller
                                                              .key.currentState!
                                                              .validate()) {
                                                            return;
                                                          }

                                                          setState(() {
                                                            // Correct validation for canopy level
                                                            _canopyLevelError =
                                                                _controller.selectedCanopyLevel ==
                                                                        null ||
                                                                    _controller
                                                                        .selectedCanopyLevel!
                                                                        .isEmpty;

                                                            // Pest/Disease null check
                                                            _diseaseError =
                                                                _controller
                                                                        .hasDisease ==
                                                                    null;
                                                            _pestError =
                                                                _controller
                                                                        .hasPest ==
                                                                    null;
                                                          });
                                                          if (_controller
                                                                  .hasPhysiologicalDisorder ==
                                                              null) {
                                                            DialogUtils
                                                                .getwarningsnack(
                                                                    "PleaseSelectPhysiologicalDisorder"
                                                                        .tr);
                                                            return;
                                                          }
                                                          if (_controller
                                                                  .hasSoilNutrientDeficiency ==
                                                              null) {
                                                            DialogUtils
                                                                .getwarningsnack(
                                                                    "PleaseSelectSoilNutrientDeficiency"
                                                                        .tr);
                                                            return;
                                                          }
                                                          if (_controller
                                                                  .hasPhysiologicalDisorder ==
                                                              true) {
                                                            if (_controller
                                                                .physiologicalDisorderPresentList
                                                                .isEmpty) {
                                                              DialogUtils
                                                                  .getwarningsnack(
                                                                      "PleaseAddLeastOneDisorder"
                                                                          .tr);
                                                              return;
                                                            }
                                                          }
                                                          if (_controller
                                                                  .hasSoilNutrientDeficiency ==
                                                              true) {
                                                            if (_controller
                                                                .soilNutrienPresenttList
                                                                .isEmpty) {
                                                              DialogUtils
                                                                  .getwarningsnack(
                                                                      "PleaseAddLeastOneNutrientDeficiency"
                                                                          .tr);

                                                              return;
                                                            }
                                                          }

                                                          // Stop submission if any required fields are missing
                                                          if (_canopyLevelError ||
                                                              _diseaseError ||
                                                              _pestError) {
                                                            return;
                                                          }
                                                          if (_controller
                                                                      .hasDisease ==
                                                                  true &&
                                                              _controller
                                                                  .diseaseList
                                                                  .isEmpty) {
                                                            setState(() {
                                                              _diseaseError =
                                                                  true;
                                                            });
                                                            return;
                                                          } else {
                                                            _diseaseError =
                                                                false;
                                                          }
                                                          await showDialog(
                                                            context: context,
                                                            builder:
                                                                (BuildContext
                                                                    context) {
                                                              return AlertDialog(
                                                                title: Text(
                                                                  "confirmSave?"
                                                                      .tr,
                                                                ),
                                                                content: Text(
                                                                  "confirmSaveMessage"
                                                                      .tr,
                                                                ),
                                                                actions: [
                                                                  TextButton(
                                                                    onPressed:
                                                                        () {
                                                                      Navigator.of(
                                                                              context)
                                                                          .pop();
                                                                    },
                                                                    child: Text(
                                                                        "Cancel"
                                                                            .tr),
                                                                  ),
                                                                  TextButton(
                                                                    onPressed:
                                                                        () {
                                                                      Navigator.of(
                                                                              context)
                                                                          .pop();
                                                                      _controller.checkValidation(
                                                                          saveTicket:
                                                                              true);
                                                                    },
                                                                    child: Text(
                                                                        "Save"
                                                                            .tr),
                                                                  ),
                                                                ],
                                                              );
                                                            },
                                                          );
                                                        },
                                                        text: 'Save'.tr,
                                                      ),
                                              ),
                                              const SizedBox(
                                                width: 10,
                                              ),
                                              if (hasInternet)
                                                Expanded(
                                                  child: SizedBox(
                                                    // width: Get.width,
                                                    child: _controller
                                                            .isCreatingTicket
                                                            .value
                                                        ? const Center(
                                                            child:
                                                                CircularProgressIndicator())
                                                        : MLButton(
                                                            onTap: () {
                                                              if (_controller
                                                                  .key
                                                                  .currentState!
                                                                  .validate()) {
                                                                setState(() {
                                                                  // Correct validation for canopy level
                                                                  _canopyLevelError = _controller
                                                                              .selectedCanopyLevel ==
                                                                          null ||
                                                                      _controller
                                                                          .selectedCanopyLevel!
                                                                          .isEmpty;

                                                                  // Pest/Disease null check
                                                                  _diseaseError =
                                                                      _controller
                                                                              .hasDisease ==
                                                                          null;
                                                                  _pestError =
                                                                      _controller
                                                                              .hasPest ==
                                                                          null;
                                                                });
                                                                if (_controller
                                                                        .hasPhysiologicalDisorder ==
                                                                    null) {
                                                                  DialogUtils.getwarningsnack(
                                                                      "PleaseSelectPhysiologicalDisorder"
                                                                          .tr);
                                                                  return;
                                                                }
                                                                if (_controller
                                                                        .hasSoilNutrientDeficiency ==
                                                                    null) {
                                                                  DialogUtils.getwarningsnack(
                                                                      "PleaseSelectSoilNutrientDeficiency"
                                                                          .tr);
                                                                  return;
                                                                }
                                                                if (_controller
                                                                        .hasPhysiologicalDisorder ==
                                                                    true) {
                                                                  if (_controller
                                                                      .physiologicalDisorderPresentList
                                                                      .isEmpty) {
                                                                    DialogUtils.getwarningsnack(
                                                                        "PleaseAddLeastOneDisorder"
                                                                            .tr);
                                                                    return;
                                                                  }
                                                                }
                                                                if (_controller
                                                                        .hasSoilNutrientDeficiency ==
                                                                    true) {
                                                                  if (_controller
                                                                      .soilNutrienPresenttList
                                                                      .isEmpty) {
                                                                    DialogUtils.getwarningsnack(
                                                                        "PleaseAddLeastOneNutrientDeficiency"
                                                                            .tr);

                                                                    return;
                                                                  }
                                                                }

                                                                // Stop submission if any required fields are missing
                                                                if (_canopyLevelError ||
                                                                    _diseaseError ||
                                                                    _pestError) {
                                                                  return;
                                                                }

                                                                if (_controller
                                                                        .hasDisease ==
                                                                    null) {
                                                                  setState(() {
                                                                    _diseaseError =
                                                                        true;
                                                                  });
                                                                  return;
                                                                }

                                                                if (_controller
                                                                            .hasDisease ==
                                                                        true &&
                                                                    _controller
                                                                        .diseaseList
                                                                        .isEmpty) {
                                                                  setState(
                                                                      () {});
                                                                  return;
                                                                } else {
                                                                  _diseaseError =
                                                                      false;
                                                                }
                                                                if (_controller
                                                                            .hasPest ==
                                                                        true &&
                                                                    _controller
                                                                        .pestList
                                                                        .isEmpty) {
                                                                  setState(() {
                                                                    _pestError =
                                                                        true;
                                                                  });
                                                                  return;
                                                                } else {
                                                                  _pestError =
                                                                      false;
                                                                }

                                                                // _controller.pickImages();
                                                                _controller
                                                                    .checkValidation();
                                                              }
                                                            },
                                                            text: 'Submit'.tr,
                                                          ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                    // const SizedBox(
                                    //   height: 20,
                                    // ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ))));
  }
}
