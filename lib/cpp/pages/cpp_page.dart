import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:meerolink/widgets/custom_widgets.dart';

import '../../new_advisory/view/view_image_full_screen.dart';
import '../../utils/Drawers/MLDrawer.dart';
import '../../utils/Widget/imagepicker.dart';
import '../../utils/constants.dart';
import '../controller/cpp_controller.dart';
import 'add_pit_page.dart';
import 'pit_details_page.dart';

final logger = Logger();

class CppPage extends StatefulWidget {
  const CppPage({super.key, this.farmerId});
  final dynamic farmerId;

  @override
  State<CppPage> createState() => _CppPageState();
}

class _CppPageState extends State<CppPage> {
  final CppController cppController = Get.put(CppController());

  final RxString ccType = ''.obs; // empty by default
  final RxInt expandedIndex = (-1).obs; // Which pit is expanded
  final RxMap<int, dynamic> pitDetails =
      <int, dynamic>{}.obs; // Pit details cache
  final RxSet<int> loadingDetails = <int>{}.obs; // Track loading state
  final RxMap<String, bool> showCycleDetails =
      <String, bool>{}.obs; // Track cycle details visibility by cycle ID

  @override
  void initState() {
    super.initState();

    cppController.resetForm();

    // Show selection dialog when page opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showSelectionDialog();
      cppController.imageFile = null;
    });

    cppController.cppCompostPitList.clear();
    cppController.imageFile = null;
  }

  @override
  void dispose() {
    cppController.resetForm();
    dateController.dispose();
    super.dispose();
  }

  void _loadPitList() {
    if (ccType.value.isNotEmpty) {
      cppController.getCPPCompostPitListWithType(ccType.value, widget.farmerId);
    }
  }

  Future<void> _onRefresh() async {
    _loadPitList();
    cppController.imageFile = null;
  }

  final TextEditingController dateController = TextEditingController();
  final selectedDate = Rxn<DateTime>();

  Future<void> _fetchPitDetails(int index, int cppCompostId) async {
    try {
      loadingDetails.add(index);

      await cppController.getCPPCompostCycleDetailsForPit(
        cppCompostId: cppCompostId,
        ccType: ccType.value,
      );

      // store API response for that pit
      pitDetails[index] = cppController.compostCycleResponse.value;

      // Initialize all cycles as collapsed
      if (pitDetails[index]?.cycleDetails != null) {
        for (var cycle in pitDetails[index].cycleDetails) {
          showCycleDetails['${index}_${cycle.id}'] = false;
        }
      }
    } catch (e) {
      logger.e("Error loading pit details: $e");
    } finally {
      loadingDetails.remove(index);
    }
  }

  void _showSelectionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // ❌ cannot close dialog without selection
      builder: (context) {
        return AlertDialog(
          title: Text("selectType".tr),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                onTap: () {
                  ccType.value = "CPP";
                  Navigator.of(context).pop();
                  _loadPitList();
                },
                title: Text("CPP".tr),
                leading: Radio<String>(
                  value: "CPP",
                  groupValue: ccType.value,
                  onChanged: (val) {
                    ccType.value = val!;
                    Navigator.of(context).pop();
                    _loadPitList();
                  },
                ),
              ),
              ListTile(
                onTap: () {
                  ccType.value = "Compost";
                  Navigator.of(context).pop();
                  _loadPitList();
                },
                title: Text('Compost'.tr),
                leading: Radio<String>(
                  value: "Compost",
                  groupValue: ccType.value,
                  onChanged: (val) {
                    ccType.value = val!;
                    Navigator.of(context).pop();
                    _loadPitList();
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(child: MLDrawer()),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Obx(() => customAppBar(
              ccType.value.isEmpty
                  ? "".tr //selectType
                  : ccType.value.tr, // ✅ dynamic title
              action: [
                TextButton(
                  onPressed: () {
                    Get.to(() => AddPitFormPage(
                            farmerId: widget.farmerId!, selectedType: ccType))!
                        .then((value) {
                      setState(() {
                        _onRefresh();
                      });
                    }); // Pass selected type
                  },
                  child: Text(
                    ccType.value == 'CPP'
                        ? "addPit".tr
                        : ccType.value == 'Compost'
                            ? 'compostBed'.tr
                            : '',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            )),
      ),
      body: Obx(() {
        if (ccType.value.isEmpty) {
          // Show message until user selects CPP/Compost
          return const Center(
            child: Text("Please select CPP or Compost to continue"),
          );
        }

        return Column(
          children: [
            const SizedBox(
              height: 20,
            ),

            // --- Pit List ---
            Expanded(
              child: Obx(() {
                if (cppController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (cppController.cppCompostPitList.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        NoDataFound(
                          errormsg: 'noDataFound'.tr,
                        )
                        // SizedBox(
                        //   height: 300,
                        //   child: Center(child: Text("No data found")),
                        // ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: cppController.cppCompostPitList.length,
                    itemBuilder: (context, i) {
                      final model = cppController.cppCompostPitList[i];
                      final isExpanded = expandedIndex.value == i;

                      return Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: model.isAddAllowed == 0
                              ? Colors.blue.withValues(alpha: .1)
                              : MLColors.whiteColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: model.isAddAllowed == 0
                                  ? Colors.blue.withValues(alpha: .5)
                                  : MLColors.black.withAlpha(50)),
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              title: Text(
                                model.title ?? '',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              trailing: model.isAddAllowed == 1
                                  ? InkWell(
                                      child: const Icon(Icons.add),
                                      onTap: () async {
                                        await showDialog(
                                          context: context,
                                          builder: (context) {
                                            final formKey =
                                                GlobalKey<FormState>();

                                            // ✅ Prefill the controller when dialog opens
                                            // if (dateController.text.isEmpty) {
                                            //   final DateTime defaultDate =
                                            //       selectedDate.value ??
                                            //           DateTime.now();
                                            //   dateController.text =
                                            //       "${defaultDate.year}-${defaultDate.month.toString().padLeft(2, '0')}-${defaultDate.day.toString().padLeft(2, '0')}";
                                            //   selectedDate.value = defaultDate;
                                            // }

                                            return SizedBox(
                                              width: double.infinity,
                                              child: AlertDialog(
                                                insetPadding: EdgeInsets.all(5),
                                                title: Text('startNewCycle'.tr),
                                                content: Form(
                                                  key: formKey,
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Text(
                                                          'Are you sure you want to start a new cycle for this pit?'
                                                              .tr),
                                                      const SizedBox(
                                                        height: 15,
                                                      ),
                                                      TextFormField(
                                                        controller:
                                                            dateController,
                                                        readOnly: true,
                                                        decoration:
                                                            InputDecoration(
                                                          border: OutlineInputBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          10)),
                                                          label: requiredField(
                                                              "startDate".tr),
                                                          // hintText:
                                                          //     "Select Start Date",
                                                          suffixIcon:
                                                              const Icon(Icons
                                                                  .calendar_today),
                                                        ),
                                                        validator: (value) {
                                                          if (value == null ||
                                                              value.isEmpty) {
                                                            return "startDateIsRequired"
                                                                .tr;
                                                          }
                                                          return null;
                                                        },
                                                        onTap: () async {
                                                          DateTime firstDate =
                                                              DateTime(
                                                                  2000); // default

                                                          if (model.minEndDate !=
                                                                  null &&
                                                              model.minEndDate!
                                                                  .isNotEmpty) {
                                                            try {
                                                              firstDate = DateTime
                                                                  .parse(model
                                                                      .minEndDate!);
                                                            } catch (e) {
                                                              firstDate = DateTime(
                                                                  2000); // fallback if parsing fails
                                                            }
                                                          }

                                                          DateTime? pickedDate =
                                                              await showDatePicker(
                                                            context: context,
                                                            initialDate:
                                                                selectedDate
                                                                        .value ??
                                                                    DateTime
                                                                        .now(),
                                                            firstDate:
                                                                firstDate,
                                                            lastDate:
                                                                DateTime.now(),
                                                          );
                                                          if (pickedDate !=
                                                              null) {
                                                            selectedDate.value =
                                                                pickedDate;
                                                            // Format as yyyy-MM-dd
                                                            dateController
                                                                    .text =
                                                                "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
                                                          }
                                                        },
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () {
                                                      // ✅ Clear date when Cancel
                                                      dateController.clear();
                                                      selectedDate.value = null;
                                                      Navigator.of(context)
                                                          .pop();
                                                    },
                                                    child: Text('Cancel'.tr),
                                                  ),
                                                  TextButton(
                                                    onPressed: () {
                                                      if (formKey.currentState!
                                                          .validate()) {
                                                        cppController
                                                            .addCPPCompostNewCycle(
                                                          cppCompostId:
                                                              model.id!,
                                                          farmerId:
                                                              widget.farmerId,
                                                          type: ccType.value,
                                                          startDate:
                                                              dateController
                                                                  .text,
                                                        )
                                                            .then((value) {
                                                          cppController
                                                              .cppCompostPitList
                                                              .clear();

                                                          // logger.d("Cycle added: $value");
                                                        }).catchError((error) {
                                                          logger.e(
                                                              "Error adding cycle: $error");
                                                        });
                                                        // ✅ Clear date when Confirm
                                                        dateController.clear();
                                                        selectedDate.value =
                                                            null;

                                                        Navigator.of(context)
                                                            .pop();
                                                        _loadPitList();
                                                        _onRefresh();
                                                        cppController
                                                            .cppCompostPitList
                                                            .clear();
                                                        // isExpanded == false;
                                                        _fetchPitDetails(
                                                            i, model.id!);
                                                      }
                                                    },
                                                    child: Text('Submit'.tr),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        );
                                      },
                                    )
                                  : InkWell(
                                      // onTap: () {
                                      //   if (isExpanded) {
                                      //     expandedIndex.value = -1;
                                      //   } else {
                                      //     expandedIndex.value = i;
                                      //     _fetchPitDetails(i, model.id!);
                                      //   }
                                      // },
                                      child: Icon(
                                      isExpanded
                                          ? Icons.expand_less
                                          : Icons.expand_more,
                                      // color: MLColors.blue,
                                    )),
                              onTap: () {
                                if (isExpanded) {
                                  expandedIndex.value = -1;
                                  setState(() {});
                                } else {
                                  expandedIndex.value = i;
                                  _fetchPitDetails(i, model.id!);
                                }
                              },
                            ),

                            // --- Expanded Content ---
                            if (isExpanded)
                              Obx(() {
                                if (loadingDetails.contains(i)) {
                                  return const Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: Center(
                                        child: CircularProgressIndicator()),
                                  );
                                }

                                final details = pitDetails[i];
                                if (details == null ||
                                    details.cycleDetails.isEmpty) {
                                  return Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: Text("NoCycleDetailsAvailable".tr),
                                  );
                                }

                                return Column(
                                  children:
                                      details.cycleDetails.map<Widget>((cycle) {
                                    final cycleKey = '${i}_${cycle.id}';
                                    final isCycleExpanded =
                                        showCycleDetails[cycleKey] ?? false;

                                    return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Divider(),
                                          InkWell(
                                            onTap: () {
                                              showCycleDetails[cycleKey] =
                                                  !isCycleExpanded;
                                              showCycleDetails.refresh();
                                            },
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Label(
                                                  label:
                                                      '${'startDate'.tr}: \n${cycle.startDateLang ?? 'N/A'}',
                                                  fontWeight: FontWeight.bold,
                                                ),
                                                TextButton(
                                                  onPressed: () {
                                                    Get.to(() => PitDetailsPage(
                                                              ccType:
                                                                  ccType.value,
                                                              cppCompostId:
                                                                  model.id,
                                                              cycleId: cycle.id,
                                                              farmerId: widget
                                                                  .farmerId,
                                                              filePath: model
                                                                  .filePath,
                                                            ))!
                                                        .then((value) {
                                                      setState(() {
                                                        _fetchPitDetails(
                                                            i, model.id!);
                                                        // _onRefresh();
                                                      });
                                                    });
                                                  },
                                                  child: Text(
                                                    'view'.tr,
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                                cycle.endDateLang != null &&
                                                        cycle.endDateLang!
                                                            .isNotEmpty
                                                    ? Label(
                                                        label:
                                                            '${'endDate'.tr}: \n${cycle.endDateLang}',
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      )
                                                    : Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          InkWell(
                                                            child: const Icon(
                                                                Icons.add),
                                                            onTap: () async {
                                                              final formKey0 =
                                                                  GlobalKey<
                                                                      FormState>();
                                                              final TextEditingController
                                                                  followupDateController =
                                                                  TextEditingController();

                                                              await showDialog(
                                                                context:
                                                                    context,
                                                                builder:
                                                                    (context) {
                                                                  return StatefulBuilder(
                                                                    // 👈 Added StatefulBuilder
                                                                    builder:
                                                                        (context,
                                                                            setStateDialog) {
                                                                      return AlertDialog(
                                                                        insetPadding:
                                                                            EdgeInsets.all(0),
                                                                        title: Text(
                                                                            'followUpDetails'.tr),
                                                                        content:
                                                                            SizedBox(
                                                                          width: MediaQuery.of(context)
                                                                              .size
                                                                              .width,
                                                                          child:
                                                                              Form(
                                                                            key:
                                                                                formKey0,
                                                                            child:
                                                                                Column(
                                                                              mainAxisSize: MainAxisSize.min,
                                                                              children: [
                                                                                TextFormField(
                                                                                  controller: followupDateController,
                                                                                  readOnly: true,
                                                                                  decoration: InputDecoration(
                                                                                    border: OutlineInputBorder(),
                                                                                    label: requiredField("selectFollowUpDate".tr),
                                                                                    labelStyle: TextStyle(
                                                                                      overflow: TextOverflow.ellipsis,
                                                                                    ),
                                                                                    suffixIcon: Icon(Icons.calendar_today),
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
                                                                                      firstDate: DateTime.parse(cycle.startDate), // from your model
                                                                                      lastDate: DateTime.now(),
                                                                                    );
                                                                                    if (pickedDate != null) {
                                                                                      followupDateController.text = "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
                                                                                    }
                                                                                  },
                                                                                ),
                                                                                const SizedBox(height: 12),
                                                                                TextFormField(
                                                                                  controller: cppController.remarksController,
                                                                                  decoration: InputDecoration(
                                                                                    label: requiredField('EnterRemark'.tr),
                                                                                    border: OutlineInputBorder(),
                                                                                  ),
                                                                                  minLines: 2,
                                                                                  maxLines: 5,
                                                                                  validator: (value) {
                                                                                    if (value == null || value.trim().isEmpty) {
                                                                                      return "remarkIsRequired".tr;
                                                                                    }
                                                                                    return null;
                                                                                  },
                                                                                ),
                                                                                const SizedBox(height: 10),

                                                                                // 🔹 Your Image Picker Widget (Now updates instantly)
                                                                                ImagePickerWidget(
                                                                                  title: 'Upload Image'.tr,
                                                                                  image: cppController.imageFile,
                                                                                  isNetworkImage: false,
                                                                                  onImagePicked: (image) {
                                                                                    cppController.imageFile = image;
                                                                                    setStateDialog(() {}); // 👈 rebuild dialog UI instantly
                                                                                  },
                                                                                  showCameraButton: true,
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        actions: [
                                                                          TextButton(
                                                                            onPressed:
                                                                                () {
                                                                              cppController.remarksController.clear();
                                                                              followupDateController.clear();
                                                                              cppController.imageFile = null;
                                                                              Navigator.of(context).pop();
                                                                            },
                                                                            child:
                                                                                Text('Cancel'.tr),
                                                                          ),
                                                                          ElevatedButton(
                                                                            onPressed:
                                                                                () {
                                                                              if (formKey0.currentState!.validate()) {
                                                                                cppController.addCPPCompostFollowupDetails(
                                                                                  ccHeaderId: cycle.id!,
                                                                                  remarks: cppController.remarksController.text.trim(),
                                                                                  followupDate: followupDateController.text,
                                                                                  imageFile: cppController.imageFile,
                                                                                );
                                                                                cppController.remarksController.clear();
                                                                                followupDateController.clear();
                                                                                cppController.imageFile = null;
                                                                                Navigator.of(context).pop();
                                                                                _fetchPitDetails(i, model.id!);
                                                                              }
                                                                            },
                                                                            child:
                                                                                Text('submit'.tr),
                                                                          ),
                                                                        ],
                                                                      );
                                                                    },
                                                                  );
                                                                },
                                                              );
                                                            },
                                                          ),
                                                          ElevatedButton(
                                                            onPressed:
                                                                () async {
                                                              await showDialog(
                                                                context:
                                                                    context,
                                                                builder:
                                                                    (context) {
                                                                  final formKey =
                                                                      GlobalKey<
                                                                          FormState>();

                                                                  return AlertDialog(
                                                                    insetPadding:
                                                                        EdgeInsets
                                                                            .zero, // removes side margin
                                                                    contentPadding:
                                                                        const EdgeInsets
                                                                            .all(
                                                                            16),
                                                                    title: Text(
                                                                        'endCycle'
                                                                            .tr),
                                                                    content:
                                                                        SizedBox(
                                                                      width: MediaQuery.of(
                                                                              context)
                                                                          .size
                                                                          .width,
                                                                      child:
                                                                          Form(
                                                                        key:
                                                                            formKey,
                                                                        child:
                                                                            Column(
                                                                          mainAxisSize:
                                                                              MainAxisSize.min,
                                                                          children: [
                                                                            Text('Are you sure you want to end this cycle for this pit?'.tr),
                                                                            const SizedBox(height: 15),
                                                                            TextFormField(
                                                                              controller: dateController,
                                                                              readOnly: true,
                                                                              decoration: InputDecoration(
                                                                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                                                                label: requiredField('endDate'.tr),
                                                                                // hintText: "Select End Date",
                                                                                suffixIcon: const Icon(Icons.calendar_today),
                                                                              ),
                                                                              validator: (value) {
                                                                                if (value == null || value.isEmpty) {
                                                                                  return "endDateIsRequired".tr;
                                                                                }
                                                                                return null;
                                                                              },
                                                                              onTap: () async {
                                                                                DateTime? pickedDate = await showDatePicker(
                                                                                  context: context,
                                                                                  initialDate: DateTime.now(),
                                                                                  firstDate: DateTime.tryParse(cycle.startDate) ?? DateTime(2000),
                                                                                  lastDate: DateTime.now(),
                                                                                );
                                                                                if (pickedDate != null) {
                                                                                  selectedDate.value = pickedDate;
                                                                                  // Format as yyyy-MM-dd
                                                                                  dateController.text = "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
                                                                                }
                                                                              },
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    actions: [
                                                                      TextButton(
                                                                        onPressed:
                                                                            () {
                                                                          dateController
                                                                              .clear();
                                                                          selectedDate.value =
                                                                              null;
                                                                          Navigator.of(context)
                                                                              .pop();
                                                                        },
                                                                        child: Text(
                                                                            'Cancel'.tr),
                                                                      ),
                                                                      TextButton(
                                                                        onPressed:
                                                                            () {
                                                                          if (formKey
                                                                              .currentState!
                                                                              .validate()) {
                                                                            cppController.updateCPPCompostCycleEndDate(
                                                                              cycleId: cycle.id,
                                                                              endDate: dateController.text,
                                                                            );
                                                                            dateController.clear();
                                                                            selectedDate.value =
                                                                                null;
                                                                            Navigator.of(context).pop();
                                                                            // _loadPitList();
                                                                            //  Navigator.of(context).pop();
                                                                            _fetchPitDetails(i,
                                                                                model.id!);
                                                                            _onRefresh();
                                                                            // setState(() {});
                                                                          }
                                                                        },
                                                                        child: Text(
                                                                            'submit'.tr),
                                                                      ),
                                                                    ],
                                                                  );
                                                                },
                                                              );
                                                            },
                                                            style:
                                                                ElevatedButton
                                                                    .styleFrom(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                horizontal: 10,
                                                              ),
                                                              elevation: 0,
                                                              shape:
                                                                  RoundedRectangleBorder(
                                                                side:
                                                                    BorderSide(
                                                                  color: MLColors
                                                                      .redColor,
                                                                  width: 1,
                                                                ),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            8),
                                                              ),
                                                            ),
                                                            child: Label(
                                                              label:
                                                                  'endCycle'.tr,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              color: MLColors
                                                                  .redColor,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                              ],
                                            ),
                                          ),
                                          if (isCycleExpanded)
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const SizedBox(height: 8),
                                                Text("followUpDetails".tr,
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold)),
                                                if (cycle.followupDetails !=
                                                        null &&
                                                    cycle.followupDetails!
                                                        .isNotEmpty)
                                                  ...cycle.followupDetails!.map(
                                                    (f) => ListTile(
                                                      contentPadding:
                                                          const EdgeInsets.all(
                                                              0),
                                                      leading: InkWell(
                                                        onTap: () => Get.to(() =>
                                                            ViewImageFullScreen(
                                                                url:
                                                                    '${f.filePath}',
                                                                tag: '')),
                                                        child: Image.network(
                                                          f.filePath ?? '',
                                                          width: 50,
                                                          height: 50,
                                                          fit: BoxFit.cover,
                                                          errorBuilder: (context,
                                                                  error,
                                                                  stackTrace) =>
                                                              const Icon(
                                                                  Icons
                                                                      .check_circle_outline,
                                                                  color: MLColors
                                                                      .green),
                                                        ),
                                                      ),
                                                      //  const Icon(
                                                      //   Icons
                                                      //       .check_circle_outline,
                                                      //   color: MLColors.green,
                                                      // ),
                                                      title: Text(
                                                          f.followupDateLang ??
                                                              ""),
                                                      subtitle: Text(
                                                          f.followupRemarks ??
                                                              ""),
                                                    ),
                                                  )
                                                else
                                                  Padding(
                                                    padding:
                                                        EdgeInsets.all(8.0),
                                                    child: Text(
                                                        "No follow-ups yet".tr),
                                                  )
                                              ],
                                            )
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                );
                              }),
                          ],
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        );
      }),
    );
  }
}
