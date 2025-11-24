import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/mandiRate/controller/mandi_rate_controller.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  final _controller = Get.find<MandiRateController>();
  ScrollController? hideButtonController;
  ScrollController? hideMandiController;
  ScrollController? hideVarietyController;
  final RxBool _isVisible = true.obs;
  final RxBool _isMandiVisible = true.obs;
  final RxBool _isVarietyVisible = true.obs;
  final RxBool isFilterAppliedButton = false.obs;

  @override
  void initState() {
    _controller.getDistrictList();

    hideButtonController = ScrollController();
    hideMandiController = ScrollController();
    hideVarietyController = ScrollController();

    hideButtonController!.addListener(() {
      if (hideButtonController!.position.userScrollDirection ==
          ScrollDirection.reverse) {
        if (_isVisible.isTrue) {
          _isVisible(false);
        }
      } else {
        if (hideButtonController!.position.userScrollDirection ==
            ScrollDirection.forward) {
          if (_isVisible.isFalse) {
            _isVisible(true);
          }
        }
      }
    });

    hideMandiController!.addListener(() {
      if (hideMandiController!.position.userScrollDirection ==
          ScrollDirection.reverse) {
        if (_isMandiVisible.isTrue) {
          _isMandiVisible(false);
        }
      } else {
        if (hideMandiController!.position.userScrollDirection ==
            ScrollDirection.forward) {
          if (_isMandiVisible.isFalse) {
            _isMandiVisible(true);
          }
        }
      }
    });

    hideVarietyController!.addListener(() {
      if (hideVarietyController!.position.userScrollDirection ==
          ScrollDirection.reverse) {
        if (_isVarietyVisible.isTrue) {
          _isVarietyVisible(false);
        }
      } else {
        if (hideVarietyController!.position.userScrollDirection ==
            ScrollDirection.forward) {
          if (_isVarietyVisible.isFalse) {
            _isVarietyVisible(true);
          }
        }
      }
    });

    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  int filterTypeSelected = 0;
  int itemSelected = -1;
  List<String> filterType = [
    'district'.tr,
    'mandi'.tr,
    'variety'.tr,
    'grade'.tr
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: Obx(
        () => Visibility(
          visible: filterTypeSelected == 0
              ? _isVisible.value
              : filterTypeSelected == 1
                  ? _isMandiVisible.value
                  : _isVarietyVisible.value,
          child: SizedBox(
            width: Get.width * 0.6,
            height: Get.height * 0.07,
            child: isFilterAppliedButton.value
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: MLButton(
                          onTap: () async {
                            isFilterAppliedButton.value = true;
                            if (_controller.stateId != 0 &&
                                _controller.commodity.isNotEmpty) {
                              _controller.districtId = '';
                              _controller.district.value = '';
                              _controller.market.value = '';
                              _controller.grade.value = '';
                              _controller.variety.value = '';
                              _controller.clearChip();
                              _controller.districtSelectedIndex = -1;
                              _controller.mandiSelectedIndex = -1;
                              _controller.varietySelectedIndex = -1;
                              _controller.gradeSelectedIndex = -1;
                              _controller.isMandiCommoditiesLoading.value =
                                  true;
                              _controller.gradeList.clear();
                              _controller.mandiList.clear();
                              await _controller.getMandiCommodities();
                              isFilterAppliedButton.value = false;
                              Get.close(1);
                            } else {
                              setState(() async {
                                _controller.districtId = '';
                                _controller.district.value = '';
                                _controller.market.value = '';
                                _controller.grade.value = '';
                                _controller.variety.value = '';
                                _controller.clearChip();
                                _controller.districtSelectedIndex = -1;
                                _controller.mandiSelectedIndex = -1;
                                _controller.varietySelectedIndex = -1;
                                _controller.gradeSelectedIndex = -1;
                                _controller.gradeList.clear();
                                _controller.mandiList.clear();
                                isFilterAppliedButton.value = false;
                                // await _controller.getMandiCommodities();
                              });
                            }
                          },
                          text: 'reset'.tr,
                        ),
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      Expanded(
                        child: MLButton(
                          onTap: () async {
                            isFilterAppliedButton.value = true;
                            if (_controller.stateId != 0 &&
                                _controller.commodity.isNotEmpty) {
                              _controller.isMandiCommoditiesLoading.value =
                                  true;

                              _controller.filterGrade.value =
                                  _controller.tempFilterGrade.value;

                              _controller.filterVariety.value =
                                  _controller.tempFilterVariety.value;
                              _controller.filterMarket.value =
                                  _controller.tempFilterMarket.value;
                              _controller.filterDistrict.value =
                                  _controller.tempFilterDistrict.value;

                              await _controller.getMandiCommodities();
                              isFilterAppliedButton.value = false;
                              Get.close(1);
                            } else {
                              isFilterAppliedButton.value = false;

                              Get.close(1);
                            }
                          },
                          text: 'apply'.tr,
                        ),
                      )
                    ],
                  ),
          ),
        ),
      ),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: MLColors.newAppBarColor,
        centerTitle: true,
        title: Label(
          label: 'filter'.tr,
          color: Colors.white,
          fontSize: 20,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: GestureDetector(
              onTap: () {
                Get.close(1);
              },
              child: const Icon(
                Icons.clear,
                color: Colors.white,
              ),
            ),
          )
        ],
      ),
      body: SizedBox(
        height: Get.height,
        width: Get.width,
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Container(
                  // color: Colors.white,
                  // decoration:
                  //     BoxDecoration(border: Border.all(color: Colors.grey)),
                  // color: MLColors.lightBlueColor,
                  height: Get.height,
                  child: ListView.builder(
                    //  separatorBuilder: (context, index) => const Divider(),
                    itemCount: filterType.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        title: Label(
                          label: filterType[index],
                          fontWeight: FontWeight.bold,
                        ),
                        tileColor: filterTypeSelected == index
                            ? Colors.grey.shade100
                            : null,
                        onTap: () {
                          setState(() {
                            filterTypeSelected = index;
                            itemSelected = -1;
                          });
                        },
                      );

                      //  GestureDetector(
                      //   onTap: () {
                      //     setState(() {
                      //       filterTypeSelected = index;
                      //       itemSelected = -1;
                      //     });
                      //   },
                      //   child: Container(
                      //     //  padding: const EdgeInsets.fromLTRB(5, 10, 0, 10),
                      //     decoration: BoxDecoration(
                      //         color: filterTypeSelected == index
                      //             ? Colors.white
                      //             : null),
                      //     child: Label(label: filterType[index]),
                      //   ),
                      // );
                    },
                  )),
            ),
            // Container(
            //   height: Get.height,
            //   width: 1,
            //   color: MLColors.blue,
            // ),
            Expanded(
              flex: 6,
              child: Container(
                  color: Colors.grey.shade100,
                  // Colors.white,
                  height: Get.height,
                  child: filterTypeSelected == 0
                      ? districtList()
                      : filterTypeSelected == 1
                          ? mandiList()
                          : filterTypeSelected == 2
                              ? varietyList()
                              : gradeList()),
            )
          ],
        ),
      ),
    );
  }

  Widget districtList() {
    return Obx(() {
      return _controller.isDistrictLoading.value
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _controller.districtList.isEmpty
              ? Center(
                  child: Label(
                      label:
                          'noDistrictFoundPleaseEnsureYouHaveSelectedState'.tr,
                      textAlign: TextAlign.center),
                )
              : StatefulBuilder(builder: ((context, setState) {
                  return ListView.separated(
                    controller: hideButtonController,
                    separatorBuilder: (context, index) => const Divider(),
                    itemCount: _controller.districtList.length,
                    // gradeList.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _controller.districtSelectedIndex = index;
                            _controller.districtId = _controller
                                .districtList[index].districtId
                                .toString();
                            _controller.district.value = _controller
                                .districtList[index].districtId
                                .toString();
                            _controller.tempFilterDistrict.value =
                                _controller.districtList[index].districtName;
                            _controller.mandiSelectedIndex = -1;
                            _controller.market.value = '';
                            _controller.filterMarket.value = '';
                            _controller.tempFilterMarket.value = '';
                            _controller.isMandiLoading.value = true;
                            _controller.getMandiList();
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(5, 10, 0, 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Label(
                                  label: _controller
                                      .districtList[index].districtName),
                              _controller.districtSelectedIndex == index
                                  ? const Padding(
                                      padding: EdgeInsets.only(right: 10),
                                      child: Icon(
                                        Icons.check,
                                        color: Colors.green,
                                      ),
                                    )
                                  : const SizedBox()
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }));
    });
  }

  Widget mandiList() {
    return Obx(() {
      return _controller.isMandiLoading.value
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _controller.mandiList.isEmpty
              ? Center(
                  child: Label(
                    label: 'noMandiFoundPleaseEnsureThatYouHaveSelectedDistrict'
                        .tr,
                    textAlign: TextAlign.center,
                  ),
                )
              : StatefulBuilder(builder: ((context, setState) {
                  return ListView.separated(
                    controller: hideMandiController,
                    separatorBuilder: (context, index) => const Divider(),
                    itemCount: _controller.mandiList.length,
                    // gradeList.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _controller.mandiSelectedIndex = index;
                            _controller.market.value =
                                _controller.mandiList[index].Id.toString();
                            _controller.tempFilterMarket.value =
                                _controller.mandiList[index].market;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(5, 10, 0, 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                  flex: 2,
                                  child: Label(
                                      label:
                                          _controller.mandiList[index].market)),
                              _controller.mandiSelectedIndex == index
                                  ? const Expanded(
                                      flex: 1,
                                      child: Padding(
                                        padding: EdgeInsets.only(right: 10),
                                        child: Icon(
                                          Icons.check,
                                          color: Colors.green,
                                        ),
                                      ),
                                    )
                                  : const SizedBox()
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }));
    });
  }

  Widget varietyList() {
    return Obx(() {
      return _controller.isVarietyLoading.value
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _controller.varietyList.isEmpty
              ? Center(
                  child: Label(
                      label: 'noVarietyFoundPleaseEnsureYouHaveSelectedCrop'.tr,
                      textAlign: TextAlign.center),
                )
              : StatefulBuilder(builder: ((context, setState) {
                  return ListView.builder(
                    controller: hideVarietyController,
                    itemCount: _controller.varietyList.length,
                    // gradeList.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _controller.varietySelectedIndex = index;
                            _controller.variety.value = _controller
                                .varietyList[index].varietyId
                                .toString();
                            _controller.tempFilterVariety.value =
                                _controller.varietyList[index].variety;
                            _controller.gradeSelectedIndex = -1;
                            _controller.grade.value = '';
                            _controller.filterGrade.value = '';
                            _controller.tempFilterGrade.value = '';

                            _controller.isGradeLoading.value = true;
                            _controller.getGrade();
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(5, 10, 0, 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Label(
                                  label:
                                      _controller.varietyList[index].variety),
                              _controller.varietySelectedIndex == index
                                  ? const Padding(
                                      padding: EdgeInsets.only(right: 10),
                                      child: Icon(
                                        Icons.check,
                                        color: Colors.green,
                                      ),
                                    )
                                  : const SizedBox()
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }));
    });
  }

  Widget gradeList() {
    return Obx(() {
      return _controller.isGradeLoading.value
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _controller.gradeList.isEmpty
              ? Center(
                  child: Label(
                    label: 'noGradeFoundPleaseEnsureYouHaveSelectedVariety'.tr,
                    textAlign: TextAlign.center,
                  ),
                )
              : StatefulBuilder(builder: ((context, setState) {
                  return ListView.builder(
                    controller: hideButtonController,
                    itemCount: _controller.gradeList.length,
                    // gradeList.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _controller.gradeSelectedIndex = index;
                            _controller.grade.value =
                                _controller.gradeList[index].gradeId.toString();
                            _controller.tempFilterGrade.value =
                                _controller.gradeList[index].grade;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(5, 10, 0, 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                  child: Label(
                                      label:
                                          _controller.gradeList[index].grade)),
                              _controller.gradeSelectedIndex == index
                                  ? const Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.only(right: 10),
                                        child: Icon(
                                          Icons.check,
                                          color: Colors.green,
                                        ),
                                      ),
                                    )
                                  : const SizedBox()
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }));
    });
  }
}
