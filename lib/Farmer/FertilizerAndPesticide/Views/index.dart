import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/Farmer/FertilizerAndPesticide/Controller/controller.dart';
import 'package:meerolink/Farmer/FertilizerAndPesticide/Models/fertilizerlistmodel.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../utils/colors.dart';
import '../Services/services.dart';
import 'add_fertilizer.dart';
import 'fertilizer_details.dart';

class FertilizerAndPesticideIndexPage extends StatefulWidget {
  const FertilizerAndPesticideIndexPage({super.key});

  @override
  State<FertilizerAndPesticideIndexPage> createState() =>
      _FertilizerAndPesticideIndexPageState();
}

class _FertilizerAndPesticideIndexPageState
    extends State<FertilizerAndPesticideIndexPage> {
  final TextEditingController _fromdateController = TextEditingController();
  final TextEditingController _todateController = TextEditingController();
  final RxBool _isVisible = true.obs;
  var controller = Get.find<FertilizerController>();
  @override
  void initState() {
    super.initState();
    _hideButtonController = ScrollController();
    _hideButtonController!.addListener(() {
      if (_hideButtonController!.position.userScrollDirection ==
          ScrollDirection.reverse) {
        if (_isVisible.isTrue) {
          _isVisible(false);
        }
      } else {
        if (_hideButtonController!.position.userScrollDirection ==
            ScrollDirection.forward) {
          if (_isVisible.isFalse) {
            _isVisible(true);
          }
        }
      }
    });
  }

  ScrollController? _hideButtonController;
  final _formkey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(
        'Fertilizer and Pesticide'.tr,
        action: [
          Obx(() {
            return controller.showFilter.value == false
                ? Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: GestureDetector(
                        onTap: () {
                          controller.showFilter.value = true;
                        },
                        child: const Icon(
                          Icons.filter_alt,
                          color: Colors.white,
                        )),
                  )
                : Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: GestureDetector(
                        onTap: () {
                          controller.showFilter.value = false;
                        },
                        child: const Icon(
                          Icons.filter_alt_off,
                          color: Colors.white,
                        )),
                  );
          })
        ],
      ),

      //customAppBar("Fertilizer and Pesticide".tr),
      drawer: Drawer(
        child: MLDrawer(),
      ),
      floatingActionButton: Obx(() => Visibility(
            visible: _isVisible.value,
            child: FloatingActionButton(
              backgroundColor: kSecondaryColor,
              foregroundColor: Colors.white,
              onPressed: () {
                // Respond to button press
                Get.to(() => AddFertilizer())!.then((value) {
                  setState(() {});
                });
              },
              child: const Icon(Icons.add),
            ),
          )),
      body: Column(
        children: [
          Obx(() {
            return controller.showFilter.value == false
                ? const SizedBox()
                : Container(
                    margin: const EdgeInsets.only(top: 10),
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        Form(
                          key: _formkey,
                          child: Row(
                            children: [
                              Flexible(
                                  child: TextFormField(
                                controller: _fromdateController,
                                readOnly: true,
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return "Please select date".tr;
                                  }
                                  return null;
                                },
                                onTap: () async {
                                  DateTime? pickedDate = await showDatePicker(
                                      context: context,
                                      initialDate: DateTime.now(),
                                      firstDate: DateTime(1970),
                                      lastDate: DateTime.now());

                                  if (pickedDate != null) {
                                    String formattedDate =
                                        DateFormat('dd-MMM-yyyy')
                                            .format(pickedDate);

                                    _fromdateController.text = formattedDate;
                                  }
                                },
                                decoration: InputDecoration(
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                    label: Text('From Date'.tr),
                                    contentPadding: const EdgeInsets.all(10),
                                    border: blueOutlineinputborder(),
                                    focusedBorder: blueOutlineinputborder(),
                                    enabledBorder: blueOutlineinputborder(),
                                    suffixIcon:
                                        const Icon(Icons.calendar_month)),
                              )),
                              const SizedBox(
                                width: 10,
                              ),
                              Flexible(
                                  child: TextFormField(
                                controller: _todateController,
                                readOnly: true,
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return "Please select date".tr;
                                  }
                                  return null;
                                },
                                onTap: () async {
                                  DateTime? pickedDate = await showDatePicker(
                                      context: context,
                                      initialDate: DateTime.now(),
                                      firstDate: DateTime(1970),
                                      lastDate: DateTime.now());

                                  if (pickedDate != null) {
                                    String formattedDate =
                                        DateFormat('dd-MMM-yyyy')
                                            .format(pickedDate);

                                    _todateController.text = formattedDate;
                                  }
                                },
                                decoration: InputDecoration(
                                    contentPadding: const EdgeInsets.all(10),
                                    border: blueOutlineinputborder(),
                                    focusedBorder: blueOutlineinputborder(),
                                    enabledBorder: blueOutlineinputborder(),
                                    label: Text(
                                      'To Date'.tr,
                                    ),
                                    suffixIcon:
                                        const Icon(Icons.calendar_month),
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always),
                              )),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: SizedBox(
                              width: Get.width * 0.8,
                              child: Row(
                                children: [
                                  Flexible(
                                    child: MLButton(
                                      onTap: () {
                                        _fromdateController.clear();
                                        _todateController.clear();
                                        setState(() {});
                                      },
                                      text: "Clear filter".tr,
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 10,
                                  ),
                                  Flexible(
                                      child: MLButton(
                                    onTap: () {
                                      if (_formkey.currentState!.validate()) {
                                        setState(() {});
                                      }

                                      //Get.back();
                                    },
                                    text: "Submit".tr,
                                  ))
                                ],
                              )),
                        )
                      ],
                    ),
                  );
          }),
          Flexible(
            child: Container(
              //margin: const EdgeInsets.all(kDefaultPadding),
              decoration: BoxDecoration(
                // color: knewBackgroundColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: FutureBuilder(
                  future: FertilizerServices().getFertilizers(
                      _fromdateController.text, _todateController.text),
                  builder:
                      (context, AsyncSnapshot<FertilizerListModel> snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const LoadingBackgroungBox();
                    } else if (snapshot.connectionState ==
                        ConnectionState.done) {
                      if (snapshot.data == null) {
                        return NoDataFound(
                          errormsg: "Fertilizers and Pesticides Not Found".tr,
                        );
                      } else if (snapshot.hasError) {
                        return NoDataFound(
                          errormsg: snapshot.error.toString(),
                        );
                      } else if (snapshot.hasData) {
                        if (snapshot.data!.fertillizers!.isEmpty) {
                          return NoDataFound(
                            errormsg: "Fertilizers and Pesticides Not Found".tr,
                          );
                          // Center(
                          //   child: Label(
                          //       label:
                          //           "Fertilizers and Pesticides Not Found".tr),
                          // );
                          // NoDataFound(
                          //   errormsg: "Fertilizers and Pesticides Not Found".tr,
                          // );
                        } else {
                          return SizedBox(
                            // height: Get.height -
                            //     (AppBar().preferredSize.height +
                            //         MediaQuery.of(context).padding.top),
                            width: Get.width,
                            child: Container(
                              margin: const EdgeInsets.all(10),
                              child: Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(5),
                                    color: Colors.green,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Padding(
                                            padding:
                                                const EdgeInsets.only(left: 10),
                                            child: Label(
                                              label: 'Type'.tr,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                                right: 10),
                                            child: Label(
                                              label: 'date'.tr,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        border: Border(
                                          left: BorderSide(color: Colors.grey),
                                          right: BorderSide(color: Colors.grey),
                                          bottom:
                                              BorderSide(color: Colors.grey),
                                        ),
                                      ),
                                      child: ListView.separated(
                                          controller: _hideButtonController,
                                          padding:
                                              const EdgeInsets.only(top: 5),
                                          shrinkWrap: true,
                                          separatorBuilder: (context, index) =>
                                              const Divider(),
                                          itemCount: snapshot
                                              .data!.fertillizers!.length,
                                          itemBuilder: (context, index) {
                                            var snap = snapshot
                                                .data!.fertillizers![index];
                                            return GestureDetector(
                                              onTap: () {
                                                Get.to(() => ViewFertilizer(
                                                      id: snap.id!,
                                                    ));
                                              },
                                              child: Row(
                                                // mainAxisAlignment:
                                                //     MainAxisAlignment
                                                //         .spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 10),
                                                      child: Label(
                                                        label: snap.recordType!,
                                                        textAlign:
                                                            TextAlign.center,
                                                      ),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              right: 10),
                                                      child: Label(
                                                        label:
                                                            snap.consumptionDateLang ??
                                                                'NA',
                                                        textAlign:
                                                            TextAlign.center,
                                                      ),
                                                    ),
                                                  )
                                                ],
                                              ),
                                            );
                                          }),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          );
                        }
                      }
                      return Text("Something Went Wrong!!!".tr);
                    } else {
                      return Text("Something Went Wrong!!!".tr);
                    }
                  }),
            ),
          ),
        ],
      ),
    );
  }
}
