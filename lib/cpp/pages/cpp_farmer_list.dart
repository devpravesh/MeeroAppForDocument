import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/FPO/Controller/fpoController.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/Widget/appbarbottomtext.dart';
import 'package:meerolink/utils/constants.dart';

import '../../utils/Widget/loading.dart';
import '../../utils/colors.dart';
import '../../utils/noDataFound.dart';
import 'cpp_page.dart';

class CppFarmerList extends StatefulWidget {
  const CppFarmerList({super.key});

  @override
  State<CppFarmerList> createState() => _CppFarmerListState();
}

class _CppFarmerListState extends State<CppFarmerList> {
  var controller = Get.put(FPOController());
  // final TextEditingController _textEditingController = TextEditingController();
  final RxBool _isVisible = true.obs;
  bool _onScrollNotification(ScrollNotification notification) {
    if (notification is ScrollEndNotification &&
        notification.metrics.extentAfter == 0) {
      // User has scrolled to the end, fetch the next page
      // log("Drag");
      if (controller.farmerIndexlist[0].lastPage! != true) {
        controller.currentPage++;
        controller
            .getNextFarmerList(
                farmerStatus != null ? farmerStatus!.statusId : "3")
            .then((value) {
          // setState(() {});
        });
        // log(controller.currentPage.toString());
      }
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    if (Get.find<DashboardController>().role != "1") {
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
  }

  final _formkey = GlobalKey<FormState>();
  FarmerStatus? farmerStatus;
  ScrollController? _hideButtonController;
  @override
  Widget build(BuildContext context) {
    // print(Get.find<DashboardController>().role != "14" &&
    //     Get.find<DashboardController>().role != "15" &&
    //     Get.find<DashboardController>().role != "16");
    return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
          backgroundColor: MLColors.blue,
          title: Label(
            label: 'Farmers'.tr,
            color: Colors.white,
            fontSize: 20,
          ),
          actions: [
            Obx(() {
              return controller.isFarmerFilterSelected.value == false
                  ? Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: GestureDetector(
                          onTap: () {
                            controller.isFarmerFilterSelected.value = true;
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
                            controller.isFarmerFilterSelected.value = false;
                          },
                          child: const Icon(
                            Icons.filter_alt_off,
                            color: Colors.white,
                          )),
                    );
            })
          ],
        ),
        //  customAppBar("Farmer".tr),
        // floatingActionButton: Obx(() => Visibility(
        //       visible: _isVisible.value &&
        //           (Get.find<DashboardController>().role != "1" &&
        //               Get.find<DashboardController>().role != "13" &&
        //               Get.find<DashboardController>().role != "14" &&
        //               Get.find<DashboardController>().role != "15" &&
        //               Get.find<DashboardController>().role != "16"),
        //       child: FloatingActionButton.extended(
        //         backgroundColor: MLColors.newAppBarColor,
        //         foregroundColor: Colors.white,
        //         onPressed: () {
        //           Get.toNamed(Routes.sendReferLink);

        //           // Respond to button press
        //         },
        //         icon: const Icon(Icons.link_outlined),
        //         label: Text('Send Link to Farmer'.tr),
        //       ),
        //     )),
        drawer: Drawer(
          child: MLDrawer(),
        ),
        body: NotificationListener<ScrollNotification>(
          onNotification: _onScrollNotification,
          child: FutureBuilder(
              future: controller.getFarmerList(
                  farmerStatus != null ? farmerStatus!.statusId : "3"),
              builder: (BuildContext context, AsyncSnapshot snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingBox();
                } else if (snapshot.connectionState == ConnectionState.done) {
                  // if (controller.farmerIndexlist.isEmpty) {
                  //   return NoDataFound(
                  //     errormsg: "Farmers Not Found".tr,
                  //   );
                  // } else
                  if (snapshot.hasError) {
                    return NoDataFound(
                      errormsg: snapshot.error.toString(),
                    );
                  } else if (snapshot.hasData) {
                    return RefreshIndicator(
                      onRefresh: () async {
                        await Future.delayed(const Duration(seconds: 2));
                        setState(() {});
                      },
                      child: SafeArea(
                          child: CustomScrollView(
                              physics: const ScrollPhysics(),
                              controller: _hideButtonController,
                              shrinkWrap: true,
                              slivers: <Widget>[
                            SliverPadding(
                                padding: const EdgeInsets.all(0),
                                sliver: SliverList(
                                    delegate: SliverChildListDelegate(
                                  [
                                    Obx(() {
                                      return controller.isFarmerFilterSelected
                                                  .value ==
                                              false
                                          ? const SizedBox()
                                          : Column(
                                              children: [
                                                AppBarBottomText(
                                                  text:
                                                      "View Farmer Details".tr,
                                                  height: 40,
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: Column(
                                                    children: [
                                                      Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          const SizedBox(
                                                            height: 10,
                                                          ),
                                                          // SizedBox(
                                                          //     child:
                                                          //         DropdownButtonHideUnderline(
                                                          //   child:
                                                          //       DropdownButtonFormField(
                                                          //     value:
                                                          //         farmerStatus,
                                                          //     decoration:
                                                          //         InputDecoration(
                                                          //       floatingLabelBehavior:
                                                          //           FloatingLabelBehavior
                                                          //               .always,
                                                          //       isDense: true,
                                                          //       hintStyle:
                                                          //           const TextStyle(
                                                          //         color: Colors
                                                          //             .black,
                                                          //       ),
                                                          //       labelText:
                                                          //           "Select Status"
                                                          //               .tr,
                                                          //       border:
                                                          //           blueOutlineinputborder(),
                                                          //       enabledBorder:
                                                          //           blueOutlineinputborder(),
                                                          //       focusedBorder:
                                                          //           blueOutlineinputborder(),
                                                          //     ),
                                                          //     // iconEnabledColor:
                                                          //     //     Colors.black,
                                                          //     style:
                                                          //         const TextStyle(
                                                          //       color: Colors
                                                          //           .black,
                                                          //     ),
                                                          //     items: farmerstatus
                                                          //         .map<DropdownMenuItem>(
                                                          //             (value) {
                                                          //       return DropdownMenuItem(
                                                          //         value: value,
                                                          //         child: Text(
                                                          //           value.status
                                                          //               .toString(),
                                                          //         ),
                                                          //       );
                                                          //     }).toList(),
                                                          //     onChanged:
                                                          //         (value) {
                                                          //       farmerStatus =
                                                          //           value;
                                                          //       setState(() {});
                                                          //     },
                                                          //   ),
                                                          // )),
                                                        ],
                                                      ),
                                                      // const SizedBox(
                                                      //   height: 15,
                                                      // ),
                                                      Form(
                                                        key: _formkey,
                                                        child: TextFormField(
                                                          validator: (value) {
                                                            if (value!
                                                                .isEmpty) {
                                                              return "PleaseEnterToSearchFarmer"
                                                                  .tr;
                                                            }
                                                            return null;
                                                          },
                                                          onChanged: (value) {
                                                            if (value.isEmpty) {
                                                              setState(() {});
                                                            }
                                                          },
                                                          controller: controller
                                                              .searchStringController,
                                                          decoration:
                                                              InputDecoration(
                                                                  enabledBorder:
                                                                      blueOutlineinputborder(),
                                                                  floatingLabelBehavior:
                                                                      FloatingLabelBehavior
                                                                          .always,
                                                                  suffixIcon: const Icon(
                                                                      CupertinoIcons
                                                                          .search),
                                                                  isDense: true,
                                                                  hintStyle:
                                                                      const TextStyle(
                                                                    color: Colors
                                                                        .black,
                                                                  ),
                                                                  labelText:
                                                                      "Search Farmer"
                                                                          .tr,
                                                                  border:
                                                                      blueOutlineinputborder(),
                                                                  focusedBorder:
                                                                      blueOutlineinputborder()),
                                                        ),
                                                      ),
                                                      const SizedBox(
                                                        height: 10,
                                                      ),
                                                      Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .end,
                                                        children: [
                                                          OutlinedButton(
                                                              style: OutlinedButton
                                                                  .styleFrom(
                                                                      shape: const RoundedRectangleBorder(
                                                                          borderRadius: BorderRadius.all(Radius.circular(
                                                                              10))),
                                                                      side:
                                                                          const BorderSide(
                                                                        color: Colors
                                                                            .transparent,
                                                                      ),
                                                                      backgroundColor:
                                                                          kSecondaryColor,
                                                                      foregroundColor:
                                                                          Colors
                                                                              .white),
                                                              onPressed: () {
                                                                farmerStatus =
                                                                    null;
                                                                controller
                                                                    .searchStringController
                                                                    .clear();
                                                                setState(() {});
                                                              },
                                                              child: Text(
                                                                  "Clear".tr)),
                                                          const SizedBox(
                                                            width: 20,
                                                          ),
                                                          OutlinedButton(
                                                              style: OutlinedButton
                                                                  .styleFrom(
                                                                      shape: const RoundedRectangleBorder(
                                                                          borderRadius: BorderRadius.all(Radius.circular(
                                                                              10))),
                                                                      side:
                                                                          const BorderSide(
                                                                        color: Colors
                                                                            .transparent,
                                                                      ),
                                                                      backgroundColor:
                                                                          MLColors
                                                                              .newAppBarColor,
                                                                      foregroundColor:
                                                                          Colors
                                                                              .white),
                                                              onPressed: () {
                                                                if (_formkey
                                                                    .currentState!
                                                                    .validate()) {
                                                                  if (controller
                                                                      .searchStringController
                                                                      .text
                                                                      .isNotEmpty) {
                                                                    setState(
                                                                        () {});
                                                                  }
                                                                }
                                                              },
                                                              child: Text(
                                                                  "Search".tr)),
                                                        ],
                                                      ),
                                                      // const Divider(),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            );
                                    }),
                                    // AppBarBottomText(
                                    //   text: "Farmer Name".tr,
                                    //   text1: "Status".tr,
                                    //   height: 40,
                                    //   design: AppBarDesign.greenDesignwithTextRow,
                                    // ),
                                    snapshot.data!.isEmpty
                                        ? SizedBox(
                                            height: Get.height * 0.4,
                                            child: Center(
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  const SizedBox(
                                                    height: 10,
                                                  ),
                                                  Text("No Data".tr),
                                                ],
                                              ),
                                            ),
                                          )
                                        : Obx(
                                            () => Container(
                                              margin: const EdgeInsets.all(10),
                                              child: Column(
                                                children: [
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            10),
                                                    color: Colors.green,
                                                    child: Row(
                                                      children: [
                                                        Expanded(
                                                            child: Label(
                                                          label:
                                                              "${"Farmer Name".tr} (${controller.farmerCount})",
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.white,
                                                          textAlign:
                                                              TextAlign.start,
                                                        )),
                                                        // Expanded(
                                                        //     child: Label(
                                                        //   label: "Status".tr,
                                                        //   fontWeight:
                                                        //       FontWeight.bold,
                                                        //   color: Colors.white,
                                                        //   textAlign:
                                                        //       TextAlign.end,
                                                        // )),
                                                      ],
                                                    ),
                                                  ),
                                                  Container(
                                                    // height: Get.height -
                                                    //     (MediaQuery.of(context)
                                                    //             .padding
                                                    //             .top +
                                                    //         AppBar()
                                                    //             .preferredSize
                                                    //             .height +
                                                    //         Get.height * 0.12),
                                                    width: Get.width,
                                                    decoration:
                                                        const BoxDecoration(
                                                      border: Border(
                                                        left: BorderSide(
                                                            color: Colors.grey),
                                                        right: BorderSide(
                                                            color: Colors.grey),
                                                        bottom: BorderSide(
                                                            color: Colors.grey),
                                                      ),
                                                    ),
                                                    child: ListView.separated(
                                                        separatorBuilder:
                                                            (context, index) =>
                                                                const Divider(),
                                                        physics:
                                                            const NeverScrollableScrollPhysics(),
                                                        itemCount: snapshot
                                                            .data!.length,
                                                        shrinkWrap: true,
                                                        itemBuilder:
                                                            (context, index) {
                                                          if (snapshot
                                                              .data!.isEmpty) {
                                                            return Expanded(
                                                              child: Align(
                                                                alignment: Alignment
                                                                    .bottomCenter,
                                                                child: Text(
                                                                    "No Data"
                                                                        .tr),
                                                              ),
                                                            );
                                                          } else {
                                                            return GestureDetector(
                                                              onTap: () {
                                                                Get.to(
                                                                  () => CppPage(
                                                                    farmerId: snapshot
                                                                        .data![
                                                                            index]
                                                                        .farmerId,
                                                                  ),
                                                                  //     arguments: [
                                                                  //   snapshot
                                                                  //       .data![
                                                                  //           index]
                                                                  //       .farmerId!,
                                                                  //   snapshot
                                                                  //       .data![
                                                                  //           index]
                                                                  //       .recType,
                                                                  //   Get.find<
                                                                  //           DashboardController>()
                                                                  //       .companyId
                                                                  // ]
                                                                )!
                                                                    .then(
                                                                        (value) {
                                                                  setState(
                                                                      () {});
                                                                });
                                                              },
                                                              child: Container(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .all(
                                                                        10),
                                                                child: Row(
                                                                  children: [
                                                                    Expanded(
                                                                      child:
                                                                          Row(
                                                                        children: [
                                                                          CircleAvatar(
                                                                            backgroundImage:
                                                                                NetworkImage('${snapshot.data![index].filePath!}'),
                                                                          ),
                                                                          const SizedBox(
                                                                            width:
                                                                                5,
                                                                          ),
                                                                          Text(
                                                                              "${snapshot.data![index].firstName!} ${snapshot.data![index].middleName!} ${snapshot.data![index].lastName!} \n(${snapshot.data![index].mobile ?? ""})"),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                    // Align(
                                                                    //   alignment:
                                                                    //       Alignment
                                                                    //           .centerRight,
                                                                    //   child: Tooltip(
                                                                    //       message: snapshot
                                                                    //           .data![
                                                                    //               index]
                                                                    //           .recType!,
                                                                    //       child: statusIcons(snapshot
                                                                    //           .data![index]
                                                                    //           .recType!)),
                                                                    // )
                                                                  ],
                                                                ),
                                                              ),
                                                            );
                                                          }
                                                        }),
                                                  ),
                                                  !controller
                                                          .isFarmersNextLoading
                                                          .value
                                                      ? const SizedBox.shrink()
                                                      : const LinearProgressIndicator(),
                                                ],
                                              ),
                                            ),
                                          )
                                    // const SizedBox(
                                    //   height: 20,
                                    // )
                                  ],
                                )))
                          ])),
                    );
                  } else {
                    return Text('Empty data'.tr);
                  }
                } else {
                  return Text('State: ${snapshot.connectionState}');
                }
              }),
        ));
  }

  Icon statusIcons(recType) {
    switch (recType) {
      case "Approved":
        return const Icon(
          Icons.check_box_outlined,
          color: Colors.green,
        );

      case "Rejected":
        return const Icon(
          Icons.cancel_presentation_rounded,
          color: Colors.red,
        );
      case "Pending for Admin Approval":
        return const Icon(
          Icons.edit_square,
          color: Colors.red,
        );
      case "Pending for FPO Approval":
        return const Icon(
          Icons.edit_square,
          color: Colors.green,
        );
      default:
        return const Icon(
          Icons.edit_square,
          color: Colors.green,
        );
    }
  }
}
