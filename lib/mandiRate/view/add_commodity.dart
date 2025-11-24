import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/mandiRate/controller/mandi_rate_controller.dart';
import 'package:meerolink/mandiRate/model/state_commodity.dart' as sc;
import 'package:meerolink/mandiRate/view/filter_screen.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/noDataFound.dart';

import '../../widgets/custom_widgets.dart';
import '../widget/poweredby.dart';

class AddCommodity extends StatefulWidget {
  const AddCommodity({super.key});

  @override
  State<AddCommodity> createState() => _AddCommodityState();
}

class _AddCommodityState extends State<AddCommodity> {
  final _cropselectionController = TextEditingController();
  final _controller = Get.find<MandiRateController>();
  bool isStateSelected = false, isCropSelected = false;
  final _key = GlobalKey<FormState>();
  final formatCurrency =
      NumberFormat.simpleCurrency(locale: 'hi', decimalDigits: 0);
  // var dropDownButtonStyle = InputDecoration(

  //     fillColor: Colors.white,
  //     filled: true,
  //     suffixIconConstraints: BoxConstraints(),
  //     contentPadding: EdgeInsets.only(left: 5, top: 15, bottom: 15, right: 5),
  //     focusedErrorBorder: blueOutlineinputborder(),
  //     errorBorder: blueOutlineinputborder(),
  //     enabledBorder: blueOutlineinputborder(),
  //     focusedBorder: blueOutlineinputborder());
  RxBool get checkValue {
    if (_cropselectionController.value.text.isNotEmpty) {
      return true.obs;
    }
    return false.obs;
  }

  @override
  void dispose() {
    _controller.districtId = '';
    _controller.district.value = '';
    _controller.variety.value = '';
    _controller.grade.value = '';
    _controller.market.value = '';
    _controller.stateId = 0;
    _controller.commodity = '';
    _controller.selectedIndex = -1;
    _controller.clearChip();
    _controller.mandiCommoditiesList.clear();
    _controller.districtList.clear();
    _controller.varietyList.clear();
    _controller.gradeList.clear();
    _controller.mandiList.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
          backgroundColor: MLColors.blue,
          actions: [
            IconButton(
                onPressed: () {
                  Get.to(const FilterScreen(), transition: Transition.downToUp);
                },
                icon: const Icon(
                  Icons.filter_alt,
                  color: Colors.white,
                ))
          ],
          title: Label(
            label: 'addToWatchList'.tr,
            color: Colors.white,
            //  fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
          bottom: PreferredSize(
              preferredSize: Size(Get.width, Get.height * 0.05),
              child: Container(
                  color: const Color.fromARGB(255, 245, 235, 202),
                  width: Get.width,
                  child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 2, horizontal: 5),
                      child: Text(
                        "mandiDisclaimer".tr,
                        style: const TextStyle(
                            color: Colors.red, fontWeight: FontWeight.bold),
                      )))),
        ),
        bottomNavigationBar: const PoweredBy(),
        body: FutureBuilder(
            future: _controller.getStateCropList(),
            builder: ((context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                if (snapshot.hasError) {
                  return const NoDataFound();
                } else if (snapshot.hasData) {
                  return SizedBox(
                    height: Get.height,
                    width: Get.width,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Form(
                            key: _key,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(
                                  height: 10,
                                ),
                                DropdownButtonFormField(
                                  isExpanded: true,
                                  validator: (value) {
                                    if (value != null) {
                                      return null;
                                    } else {
                                      return 'Please Select State'.tr;
                                    }
                                  },
                                  // dropdownStyleData: DropdownStyleData(
                                  //   // padding: EdgeInsets.zero,
                                  //   decoration: BoxDecoration(
                                  //       borderRadius: BorderRadius.circular(10),
                                  //       color: Colors.white),
                                  // ),
                                  decoration: InputDecoration(
                                    fillColor: Colors.white,
                                    filled: true,
                                    // suffixIconConstraints:
                                    //     const BoxConstraints(),
                                    contentPadding: const EdgeInsets.only(
                                        left: 20,
                                        top: 15,
                                        bottom: 15,
                                        right: 5),
                                    // labelStyle: TextStyle(),
                                    focusedErrorBorder:
                                        blueOutlineinputborder(),
                                    errorBorder: blueOutlineinputborder(),
                                    enabledBorder: blueOutlineinputborder(),
                                    focusedBorder: blueOutlineinputborder(),
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                    label: requiredField('selectState'.tr),
                                    // Text(
                                    //   'selectState'.tr,
                                    //   // style: const TextStyle(),
                                    //   // textAlign: TextAlign.center,
                                    // ),
                                  ),
                                  // hint: Text(
                                  //   'selectState'.tr,
                                  //   style: const TextStyle(
                                  //     fontSize: 14,
                                  //   ),
                                  //   textAlign: TextAlign.start,
                                  // ),
                                  items: _controller.stateList.map((items) {
                                    var item = items as sc.State;
                                    return DropdownMenuItem(
                                      value: items,
                                      child: Text(
                                        item.stateName ?? '',
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            color: Colors.black,
                                            // MLColors.newAppBarColor,
                                            fontWeight: FontWeight.w500),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    var state = value as sc.State;
                                    _controller.isDistrictLoading.value = true;
                                    _controller.stateId = state.stateId ?? 0;
                                    _controller.getDistrictList();
                                    _controller.mandiList.clear();
                                    _controller.districtId = '';
                                    _controller.district.value = '';
                                    _controller.filterDistrict.value = '';
                                    _controller.districtSelectedIndex = -1;
                                    _controller.mandiSelectedIndex = -1;
                                    _controller.market.value = '';
                                  },
                                ),
                                const SizedBox(
                                  height: 10,
                                ),
                                TypeAheadFormField(
                                  // keepSuggestionsOnLoading: true,
                                  // key: _key,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'pleaseSelectCrop'.tr;
                                    }
                                    return null;
                                  },
                                  // validator: (value) {
                                  //   if (value != null) {
                                  //     return null;
                                  //   } else if (_cropselectionController
                                  //           .text.isEmpty ||
                                  //       value!.isEmpty) {
                                  //     return 'Please Select Crop';
                                  //   } else {
                                  //     return 'Please Select Crop';
                                  //   }
                                  // },
                                  textFieldConfiguration:
                                      TextFieldConfiguration(
                                          controller: _cropselectionController,
                                          decoration: InputDecoration(
                                              suffixIcon: Obx(
                                                () => checkValue.isTrue
                                                    ? InkWell(
                                                        onTap: () {
                                                          _cropselectionController
                                                              .clear();
                                                          // setState(() {});
                                                        },
                                                        child: const Padding(
                                                          padding:
                                                              EdgeInsets.only(
                                                                  right: 8),
                                                          child:
                                                              Icon(Icons.clear),
                                                        ))
                                                    : const Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                                right: 5),
                                                        child: Icon(
                                                            Icons
                                                                .arrow_drop_down_sharp,
                                                            color: Colors.black,
                                                            size: 25),
                                                      ),
                                              ),
                                              fillColor: Colors.white,
                                              label: requiredField(
                                                  'selectCrop'), //'selectCrop'.tr,
                                              hintStyle: const TextStyle(
                                                fontSize: 14,
                                              ),
                                              floatingLabelBehavior:
                                                  FloatingLabelBehavior.always,
                                              suffixIconConstraints:
                                                  const BoxConstraints(),
                                              contentPadding:
                                                  const EdgeInsets.only(
                                                      left: 20,
                                                      top: 15,
                                                      bottom: 15,
                                                      right: 5),
                                              focusedErrorBorder:
                                                  blueOutlineinputborder(),
                                              errorBorder:
                                                  blueOutlineinputborder(),
                                              enabledBorder:
                                                  blueOutlineinputborder(),
                                              focusedBorder:
                                                  blueOutlineinputborder(),
                                              border: blueOutlineinputborder(),
                                              disabledBorder:
                                                  blueOutlineinputborder()),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w500)),
                                  suggestionsCallback: (pattern) {
                                    return _controller.cropList.where((item) =>
                                        item.commodity
                                            .toLowerCase()
                                            .contains(pattern.toLowerCase()));
                                  },
                                  itemBuilder: (context, suggestion) {
                                    return ListTile(
                                      tileColor: Colors.white,
                                      title: Text(
                                        suggestion.commodity ?? "",
                                      ),
                                    );
                                  },
                                  onSuggestionSelected: (suggestion) {
                                    var commodity = suggestion as sc.Commodity;
                                    _controller.commodity =
                                        commodity.id.toString();
                                    _cropselectionController.text =
                                        commodity.commodity ?? '';
                                    _controller.isVarietyLoading.value = true;
                                    _controller.getVariety();
                                    _controller.gradeList.clear();
                                    _controller.varietySelectedIndex = -1;
                                    _controller.gradeSelectedIndex = -1;
                                    _controller.variety.value = '';
                                    _controller.grade.value = '';
                                    _controller.filterVariety.value = '';
                                    _controller.filterGrade.value = '';
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Obx(() {
                          return (_controller.filterVariety.value.isNotEmpty ||
                                  _controller.filterGrade.value.isNotEmpty ||
                                  _controller.filterMarket.value.isNotEmpty ||
                                  _controller.filterDistrict.value.isNotEmpty)
                              ? Align(
                                  alignment: Alignment.centerLeft,
                                  child: SingleChildScrollView(
                                    //padding: EdgeInsets.zero,
                                    scrollDirection: Axis.horizontal,
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const SizedBox(
                                                width: 10,
                                              ),
                                              _controller.filterDistrict.value
                                                      .isNotEmpty
                                                  ? Chip(
                                                      side: const BorderSide(
                                                          color: MLColors.blue),
                                                      backgroundColor:
                                                          Colors.white,
                                                      shape:
                                                          const RoundedRectangleBorder(
                                                        side: BorderSide(
                                                            color:
                                                                MLColors.blue),
                                                        borderRadius:
                                                            BorderRadius.all(
                                                                Radius.circular(
                                                                    10)),
                                                      ),
                                                      label: Label(
                                                        label: _controller
                                                            .filterDistrict
                                                            .value,
                                                      ),
                                                    )
                                                  : const SizedBox(),
                                              _controller.filterDistrict.value
                                                      .isNotEmpty
                                                  ? const SizedBox(
                                                      width: 10,
                                                    )
                                                  : const SizedBox(),
                                              _controller.filterMarket.value
                                                      .isNotEmpty
                                                  ? Chip(
                                                      backgroundColor:
                                                          Colors.white,
                                                      side: const BorderSide(
                                                          color: MLColors.blue),
                                                      shape: const RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.all(
                                                                  Radius
                                                                      .circular(
                                                                          10))),
                                                      label: Label(
                                                        label: _controller
                                                            .filterMarket.value,
                                                      ),
                                                    )
                                                  : const SizedBox(),
                                              _controller.filterMarket.value
                                                      .isNotEmpty
                                                  ? const SizedBox(
                                                      width: 10,
                                                    )
                                                  : const SizedBox(),
                                              _controller.filterVariety.value
                                                      .isNotEmpty
                                                  ? Chip(
                                                      backgroundColor:
                                                          Colors.white,
                                                      side: const BorderSide(
                                                          color: MLColors.blue),
                                                      shape: const RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.all(
                                                                  Radius
                                                                      .circular(
                                                                          10))),
                                                      label: Label(
                                                        label: _controller
                                                            .filterVariety
                                                            .value,
                                                      ),
                                                      // backgroundColor: Colors.blue,
                                                    )
                                                  : const SizedBox(),
                                              _controller.filterVariety.value
                                                      .isNotEmpty
                                                  ? const SizedBox(
                                                      width: 10,
                                                    )
                                                  : const SizedBox(),
                                              _controller.filterGrade.value
                                                      .isNotEmpty
                                                  ? Chip(
                                                      backgroundColor:
                                                          Colors.white,
                                                      side: const BorderSide(
                                                          color: MLColors.blue),
                                                      shape: const RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.all(
                                                                  Radius
                                                                      .circular(
                                                                          10))),
                                                      label: Label(
                                                        label: _controller
                                                            .filterGrade.value,
                                                      ),
                                                    )
                                                  : const SizedBox(),
                                              const SizedBox(
                                                width: 10,
                                              ),
                                            ]),
                                      ),
                                    ),
                                  ),
                                )
                              : const SizedBox();
                        }),
                        Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: SizedBox(
                              width: Get.width * 0.4,
                              height: Get.height * 0.06,
                              child: MLButton(
                                onTap: () {
                                  if (_key.currentState!.validate()) {
                                    _controller
                                        .isMandiCommoditiesLoading.value = true;
                                    _controller.getMandiCommodities();
                                  }
                                },
                                text: 'Continue'.tr,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Obx(() {
                          return _controller.isMandiCommoditiesLoading.value
                              ? const Expanded(
                                  child: Center(
                                    child: CircularProgressIndicator(
                                        color: MLColors.blue),
                                  ),
                                )
                              : _controller.mandiCommoditiesList.isEmpty
                                  ? Expanded(
                                      child: Center(
                                        child: Label(
                                          color: Colors.black,
                                          //MLColors.blue,
                                          fontWeight: FontWeight.w600,
                                          label:
                                              'pleaseSelectAppropriateStateAndCropToSeeMandiItems'
                                                  .tr,
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    )
                                  : Expanded(
                                      child: ListView.builder(
                                          shrinkWrap: true,
                                          itemCount: _controller
                                              .mandiCommoditiesList.length,
                                          itemBuilder: (context, index) {
                                            return
                                                //  _controller
                                                //                             .mandiCommoditiesList[
                                                //                                 index]
                                                //                             .grade=='NA'||_controller
                                                //                             .mandiCommoditiesList[
                                                //                                 index]
                                                //                             .grade =='Other' ? const SizedBox():
                                                Container(
                                              padding: const EdgeInsets.all(10),
                                              margin: const EdgeInsets.all(10),
                                              decoration: BoxDecoration(
                                                  color: Colors.grey.shade100,
                                                  // Colors.white,
                                                  borderRadius:
                                                      const BorderRadius.all(
                                                          Radius.circular(10))),
                                              child: Column(
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Expanded(
                                                        flex: 2,
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Label(
                                                              label:
                                                                  'district'.tr,
                                                              fontSize: 12,
                                                              // color:
                                                              //     klabelHeader,
                                                              // MLColors
                                                              //     .newAppBarColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                            ),
                                                            // Label(
                                                            //     label:
                                                            //         ': '),
                                                            Label(
                                                              textAlign:
                                                                  TextAlign
                                                                      .justify,
                                                              label: _controller
                                                                      .mandiCommoditiesList[
                                                                          index]
                                                                      .districtName ??
                                                                  '',
                                                              fontSize: 14,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Label(
                                                              label:
                                                                  'variety'.tr,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              fontSize: 12,
                                                              color:
                                                                  Colors.black,
                                                              //  MLColors
                                                              //     .newAppBarColor,
                                                            ),
                                                            // Label(
                                                            //     label:
                                                            //         ': '),
                                                            Label(
                                                              label: _controller
                                                                      .mandiCommoditiesList[
                                                                          index]
                                                                      .variety ??
                                                                  '',
                                                              fontSize: 14,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Expanded(
                                                        flex: 2,
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Label(
                                                              label: 'mandi'.tr,
                                                              fontSize: 12,
                                                              color:
                                                                  Colors.black,
                                                              //  MLColors
                                                              //     .newAppBarColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                            ),
                                                            // Label(
                                                            //     label:
                                                            //         ': '),
                                                            Label(
                                                              label: _controller
                                                                      .mandiCommoditiesList[
                                                                          index]
                                                                      .market ??
                                                                  '',
                                                              fontSize: 14,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Label(
                                                              label: 'grade'.tr,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              fontSize: 12,
                                                              color:
                                                                  Colors.black,
                                                              //  MLColors
                                                              //     .newAppBarColor,
                                                            ),
                                                            // Label(
                                                            //     label:
                                                            //         ': '),
                                                            Label(
                                                              label: _controller
                                                                      .mandiCommoditiesList[
                                                                          index]
                                                                      .grade ??
                                                                  '',
                                                              fontSize: 14,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      // ],
                                                      // ),
                                                      //   ),
                                                    ],
                                                  ),
                                                  const Divider(
                                                    thickness: 0.5,
                                                  ),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Flexible(
                                                        child: Column(
                                                          // crossAxisAlignment:
                                                          //     CrossAxisAlignment
                                                          //         .start,
                                                          children: [
                                                            Label(
                                                              label: 'Min'.tr,
                                                              fontSize: 12,
                                                              color:
                                                                  Colors.black,
                                                              // MLColors
                                                              //     .newAppBarColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                            ),
                                                            // Label(label: ': '),
                                                            Label(
                                                              textAlign:
                                                                  TextAlign
                                                                      .justify,
                                                              label: _controller
                                                                          .mandiCommoditiesList[
                                                                              index]
                                                                          .minPrice !=
                                                                      null
                                                                  ? formatCurrency.format(double.parse(
                                                                      _controller
                                                                              .mandiCommoditiesList[index]
                                                                              .minPrice ??
                                                                          0.0))
                                                                  : 'NA',
                                                              fontSize: 14,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      Flexible(
                                                        child: Column(
                                                          // crossAxisAlignment:
                                                          //     CrossAxisAlignment
                                                          //         .center,
                                                          children: [
                                                            Label(
                                                              label: 'Avg'.tr,
                                                              fontSize: 12,
                                                              color:
                                                                  Colors.black,
                                                              // MLColors
                                                              //     .newAppBarColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                            ),
                                                            // Label(label: ': '),
                                                            Label(
                                                              textAlign:
                                                                  TextAlign
                                                                      .justify,
                                                              label: _controller
                                                                          .mandiCommoditiesList[
                                                                              index]
                                                                          .modalPrice !=
                                                                      null
                                                                  ? formatCurrency.format(double.parse(
                                                                      _controller
                                                                              .mandiCommoditiesList[index]
                                                                              .modalPrice ??
                                                                          0.0))
                                                                  : 'NA',
                                                              fontSize: 14,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      Flexible(
                                                        child: Column(
                                                          // crossAxisAlignment:
                                                          //     CrossAxisAlignment
                                                          //         .end,
                                                          children: [
                                                            Label(
                                                              label: 'Max'.tr,
                                                              fontSize: 12,
                                                              color:
                                                                  Colors.black,
                                                              // MLColors
                                                              //     .newAppBarColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                            ),
                                                            // Label(label: ' : '),
                                                            Label(
                                                              textAlign:
                                                                  TextAlign
                                                                      .justify,
                                                              label: _controller
                                                                          .mandiCommoditiesList[
                                                                              index]
                                                                          .maxPrice !=
                                                                      null
                                                                  ? formatCurrency.format(double.parse(
                                                                      _controller
                                                                              .mandiCommoditiesList[index]
                                                                              .maxPrice ??
                                                                          0.0))
                                                                  : 'NA',
                                                              fontSize: 14,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const Divider(
                                                    thickness: 0.5,
                                                  ),
                                                  // const SizedBox(
                                                  //   height: 10,
                                                  // ),
                                                  _controller
                                                                  .mandiCommoditiesList[
                                                                      index]
                                                                  .isExists ==
                                                              'Y' ||
                                                          _controller
                                                                  .selectedIndex ==
                                                              index
                                                      ? Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            Expanded(
                                                              child: Row(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  // Expanded(
                                                                  //   child:
                                                                  //       Label(
                                                                  //     label:
                                                                  //         '${'Date'.tr}',
                                                                  //     fontWeight:
                                                                  //         FontWeight
                                                                  //             .bold,
                                                                  //     fontSize:
                                                                  //         14,
                                                                  //     color: Colors
                                                                  //         .black,
                                                                  //     //  MLColors
                                                                  //     //     .newAppBarColor,
                                                                  //   ),
                                                                  // ),
                                                                  // Label(
                                                                  //     label:
                                                                  //         ': '),
                                                                  Expanded(
                                                                    child:
                                                                        Label(
                                                                      label: _controller
                                                                              .mandiCommoditiesList[index]
                                                                              .arrivalDateLang ??
                                                                          '',
                                                                      fontSize:
                                                                          14,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            Expanded(
                                                                child: Align(
                                                              alignment: Alignment
                                                                  .centerRight,
                                                              child: Row(
                                                                children: [
                                                                  const Icon(
                                                                    Icons.check,
                                                                    color: Colors
                                                                        .green,
                                                                  ),
                                                                  Flexible(
                                                                    child:
                                                                        Label(
                                                                      label:
                                                                          'addedToWatchList'
                                                                              .tr,
                                                                      fontSize:
                                                                          14,
                                                                      textAlign:
                                                                          TextAlign
                                                                              .center,
                                                                    ),
                                                                  )
                                                                ],
                                                              ),
                                                            ))
                                                          ],
                                                        )
                                                      : Row(
                                                          children: [
                                                            Expanded(
                                                              child: Label(
                                                                label: _controller
                                                                        .mandiCommoditiesList[
                                                                            index]
                                                                        .arrivalDateLang ??
                                                                    'NA'.tr,
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                            ),
                                                            Align(
                                                              alignment: Alignment
                                                                  .centerRight,
                                                              child:
                                                                  GestureDetector(
                                                                onTap: () {
                                                                  //Add data to wishList
                                                                  // _controller.
                                                                  _controller
                                                                          .watchListPostId =
                                                                      _controller
                                                                          .mandiCommoditiesList[
                                                                              index]
                                                                          .id;
                                                                  // _controller
                                                                  //     .isMandiCommoditiesLoading
                                                                  //     .value = true;
                                                                  _controller
                                                                      .addItemToWatchListMandiRate();
                                                                  _controller
                                                                          .selectedIndex =
                                                                      index;
                                                                },
                                                                child:
                                                                    Container(
                                                                  width:
                                                                      Get.width *
                                                                          0.4,
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          5),
                                                                  decoration: const BoxDecoration(
                                                                      borderRadius:
                                                                          BorderRadius.all(Radius.circular(
                                                                              12)),
                                                                      color: MLColors
                                                                          .blue),
                                                                  child: Row(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .center,
                                                                    children: [
                                                                      const Icon(
                                                                        Icons
                                                                            .add,
                                                                        color: Colors
                                                                            .white,
                                                                        size:
                                                                            20,
                                                                      ),
                                                                      Label(
                                                                        label: 'addToWatchList'
                                                                            .tr,
                                                                        color: Colors
                                                                            .white,
                                                                        fontSize:
                                                                            14,
                                                                      )
                                                                    ],
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        )
                                                ],
                                              ),
                                            );
                                          }));
                        })
                      ],
                    ),
                  );
                }
              }
              return const Center(
                child: CircularProgressIndicator(),
              );
            })));
  }
}
