import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:meerolink/new_advisory/controller/advisory_controller_farmer.dart';
import 'package:meerolink/utils/Widget/button.dart';

import '../../Dashboard/controller/dashboardcontroller.dart';
import '../../FPO/Controller/fpoController.dart';
import '../../FPO/widgets/label.dart';
import '../../utils/Drawers/MLDrawer.dart';
import '../../utils/Widget/loading.dart';
import '../../utils/constants.dart';
import '../../utils/noDataFound.dart';
import 'index.dart';

class FarmerListForAgronomist extends StatefulWidget {
  const FarmerListForAgronomist({super.key});

  @override
  State<FarmerListForAgronomist> createState() =>
      _FarmerListForAgronomistState();
}

class _FarmerListForAgronomistState extends State<FarmerListForAgronomist> {
  var controller = Get.put(FPOController());
  final _advisoryController = Get.put(AdvisoryController());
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
                farmerStatus != null ? farmerStatus!.statusId : "")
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

  FarmerStatus? farmerStatus;
  ScrollController? _hideButtonController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: customAppBar('Farmers'.tr, action: [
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
        ]),
        drawer: Drawer(
          child: MLDrawer(),
        ),
        body: NotificationListener<ScrollNotification>(
          onNotification: _onScrollNotification,
          child: FutureBuilder(
              future: controller.getFarmerList(
                  farmerStatus != null ? farmerStatus!.statusId : ""),
              builder: (BuildContext context, AsyncSnapshot snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingBox();
                } else if (snapshot.connectionState == ConnectionState.done) {
                  if (snapshot.hasError) {
                    return RefreshIndicator(
                      onRefresh: () async {
                        setState(
                            () {}); // Ensure state refresh happens immediately
                        await Future.delayed(const Duration(seconds: 2));
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: SizedBox(
                          height: MediaQuery.of(context).size.height *
                              0.7, // Ensure space for pull-to-refresh
                          child: Center(
                            child: NoDataFound(
                              errormsg: snapshot.error.toString(),
                            ),
                          ),
                        ),
                      ),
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
                                    Obx(
                                      () => Container(
                                        margin: const EdgeInsets.all(10),
                                        child: Column(
                                          children: [
                                            ///? Search Farmer Widget
                                            if (controller.showFilter.value)
                                              Column(
                                                children: [
                                                  TextField(
                                                    controller: controller
                                                        .searchStringController,
                                                    onChanged: (value) {},
                                                    decoration: InputDecoration(
                                                      labelText:
                                                          'Search Farmer'.tr,
                                                      prefixIcon: const Icon(
                                                          Icons.search),
                                                      suffixIcon: InkWell(
                                                        onTap: () {
                                                          if (controller
                                                              .searchStringController
                                                              .text
                                                              .isNotEmpty) {
                                                            setState(() {
                                                              controller
                                                                  .searchStringController
                                                                  .text = '';
                                                            });
                                                          }
                                                        },
                                                        child: const Icon(Icons
                                                            .clear_rounded),
                                                      ),
                                                      border:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    height: 10,
                                                  ),
                                                  Align(
                                                    alignment:
                                                        Alignment.bottomRight,
                                                    child: FilterButton(
                                                      onPressed: () {
                                                        if (controller
                                                            .searchStringController
                                                            .text
                                                            .isNotEmpty) {
                                                          setState(() {});
                                                        }
                                                      },
                                                      text: "Search".tr,
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    height: 10,
                                                  ),
                                                ],
                                              ),
                                            snapshot.data!.isEmpty
                                                ? SizedBox(
                                                    height: Get.height * 0.4,
                                                    child: Center(
                                                      child: Column(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          const SizedBox(
                                                            height: 10,
                                                          ),
                                                          Text("No Data".tr),
                                                        ],
                                                      ),
                                                    ),
                                                  )
                                                : Column(
                                                    children: [
                                                      Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(10),
                                                        color: Colors.green,
                                                        child: Row(
                                                          children: [
                                                            Expanded(
                                                                child: Label(
                                                              label:
                                                                  "${"Farmer Name".tr} (${controller.farmerCount})",
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color:
                                                                  Colors.white,
                                                              textAlign:
                                                                  TextAlign
                                                                      .start,
                                                            )),
                                                          ],
                                                        ),
                                                      ),
                                                      Container(
                                                        width: Get.width,
                                                        decoration:
                                                            const BoxDecoration(
                                                          border: Border(
                                                            left: BorderSide(
                                                                color: Colors
                                                                    .grey),
                                                            right: BorderSide(
                                                                color: Colors
                                                                    .grey),
                                                            bottom: BorderSide(
                                                                color: Colors
                                                                    .grey),
                                                          ),
                                                        ),
                                                        child:
                                                            ListView.separated(
                                                                separatorBuilder:
                                                                    (context,
                                                                            index) =>
                                                                        const Divider(),
                                                                physics:
                                                                    const NeverScrollableScrollPhysics(),
                                                                itemCount:
                                                                    snapshot
                                                                        .data!
                                                                        .length,
                                                                shrinkWrap:
                                                                    true,
                                                                itemBuilder:
                                                                    (context,
                                                                        index) {
                                                                  if (snapshot
                                                                      .data!
                                                                      .isEmpty) {
                                                                    return Expanded(
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.bottomCenter,
                                                                        child: Text(
                                                                            "No Data".tr),
                                                                      ),
                                                                    );
                                                                  } else {
                                                                    return GestureDetector(
                                                                      onTap:
                                                                          () {
                                                                        Get.find<DashboardController>().farmerId = snapshot
                                                                            .data![index]
                                                                            .farmerId;

                                                                        _advisoryController.getDataForOfflineAdvisory(snapshot
                                                                            .data![index]
                                                                            .farmerId);
                                                                        Get.to(() =>
                                                                            AdvisoryIndex(
                                                                              farmerName: "${snapshot.data![index].firstName!} ${snapshot.data![index].lastName!}",
                                                                            ));
                                                                      },
                                                                      child:
                                                                          Container(
                                                                        padding: const EdgeInsets
                                                                            .all(
                                                                            10),
                                                                        child:
                                                                            Row(
                                                                          children: [
                                                                            CircleAvatar(
                                                                              backgroundImage: NetworkImage('${snapshot.data![index].filePath}'),
                                                                            ),
                                                                            const SizedBox(
                                                                              width: 5,
                                                                            ),
                                                                            Expanded(
                                                                              child: Text("${snapshot.data![index].firstName!} ${snapshot.data![index].middleName!} ${snapshot.data![index].lastName!} \n(${snapshot.data![index].mobile ?? ""})"),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    );
                                                                  }
                                                                }),
                                                      ),
                                                    ],
                                                  ),
                                            !controller
                                                    .isFarmersNextLoading.value
                                                ? const SizedBox.shrink()
                                                : const LinearProgressIndicator(),
                                          ],
                                        ),
                                      ),
                                    ),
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
}
