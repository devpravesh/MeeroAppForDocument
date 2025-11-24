import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/mandiRate/controller/mandi_rate_controller.dart';
import 'package:meerolink/mandiRate/view/add_commodity.dart';
import 'package:meerolink/mandiRate/view/mandi_rate_details.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../widget/poweredby.dart';

class WishList extends StatefulWidget {
  const WishList({super.key});

  @override
  State<WishList> createState() => _WishListState();
}

class _WishListState extends State<WishList> {
  //var _controller = Get.put(MandiRateController());
  final _controller = Get.find<MandiRateController>();
  ScrollController? hideButtonController;
  final RxBool _isVisible = true.obs;
  @override
  void initState() {
    _controller.getWatchListMandiRate();
    hideButtonController = ScrollController();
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

    super.initState();
  }

  @override
  void dispose() {
    _controller.watchListMandiRate.clear();
    _controller.isError = false;

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        floatingActionButton: Obx(
          () => Visibility(
            visible: _isVisible.value,
            child: FloatingActionButton(
              onPressed: () {
                Get.to(const AddCommodity());
              },
              backgroundColor: MLColors.newAppBarColor,
              child: const Icon(
                Icons.add,
                color: Colors.white,
              ),
            ),
          ),
        ),
        drawer: Drawer(
          child: MLDrawer(),
        ),
        appBar: AppBar(
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
          title: Label(
            label: 'watchList'.tr,
            fontSize: 20,
            color: Colors.white,
            //fontWeight: FontWeight.bold,
          ),
          backgroundColor: MLColors.newAppBarColor,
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
        bottomNavigationBar: Container(
            // decoration: BoxDecoration(
            // border: Border.all(width: 0.5, color: Colors.grey)),
            child: const PoweredBy()),
        body: Obx(() {
          return _controller.isWatchListLoading.value
              ? const Center(
                  child: CircularProgressIndicator(
                    color: MLColors.blue,
                  ),
                )
              : _controller.isError
                  ? SizedBox(
                      height: Get.height,
                      width: Get.width,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const NoDataFound(),
                          MLButton(
                            onTap: () async {
                              _controller.isWatchListLoading.value = true;
                              await _controller.getWatchListMandiRate();
                            },
                            text: 'retry'.tr,
                          )
                        ],
                      ))
                  : SizedBox(
                      height: Get.height,
                      width: Get.width,
                      child: _controller.watchListMandiRate.isEmpty
                          ? NoDataFound(
                              errormsg:
                                  'noCommoditiesAddedInWatchlistPleaseAddCommoditiesToWatchList'
                                      .tr,
                            )

                          // Center(
                          //     child: Padding(
                          //       padding: const EdgeInsets.all(8.0),
                          //       child: Label(
                          //         label:
                          //             'noCommoditiesAddedInWatchlistPleaseAddCommoditiesToWatchList'
                          //                 .tr,
                          //         textAlign: TextAlign.center,
                          //       ),
                          //     ),
                          //   )
                          : ListView.builder(
                              controller: hideButtonController,
                              itemBuilder: (context, index) {
                                return wishListCard(
                                    _controller.watchListMandiRate[index],
                                    context);
                              },
                              itemCount: _controller.watchListMandiRate.length,
                            ),
                    );
        }));
  }
}

Widget wishListCard(var item, BuildContext context) {
  var controller = Get.find<MandiRateController>();
  final formatCurrency =
      NumberFormat.simpleCurrency(locale: 'hi', decimalDigits: 0);
  return Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Stack(children: [
      GestureDetector(
        onTap: () {
          controller.mandiRateDetailId = item.id.toString();

          Get.to(() => const MandiRateDetails());
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          margin: const EdgeInsets.only(top: 5, right: 5, left: 10),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            // Colors.white,
            borderRadius: const BorderRadius.all(Radius.circular(15)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Label(
                label: item.arrivalDateLang ?? 'NA',
                fontSize: 12,
                // textAlign: TextAlign.c,
                fontWeight: FontWeight.w600,
              ),
              const Divider(
                color: Colors.grey,
                thickness: 0.5,
              ),
              Row(
                children: [
                  Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Label(
                            label: item.commodity ?? 'NA',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            textAlign: TextAlign.center,
                          ),
                          // item.variety == 'FAQ' ||
                          //         item.variety == 'Other' ||
                          //         item.variety == 'NA'
                          //     ? const SizedBox()
                          //     :
                          Label(
                            label: item.variety ?? 'NA',
                            fontSize: 12,
                            textAlign: TextAlign.center,
                            fontWeight: FontWeight.w600,
                          ),
                          // item.grade == 'FAQ' ||
                          //         item.grade == 'Other' ||
                          //         item.grade == 'NA'
                          //     ? const SizedBox()
                          //     :
                          Label(
                            label: item.grade ?? 'NA',
                            fontSize: 12,
                            textAlign: TextAlign.center,
                          )
                        ],
                      )),
                  Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Label(
                            label: item.stateName ?? 'NA',
                            textAlign: TextAlign.center,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                          Label(
                            label: item.districtName ?? 'NA',
                            fontSize: 12,
                            textAlign: TextAlign.center,
                            fontWeight: FontWeight.w600,
                          ),
                          Label(
                            label: item.market ?? 'NA',
                            fontSize: 12,
                            textAlign: TextAlign.center,
                          )
                        ],
                      )),
                  Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              // Flexible(
                              //     child: Label(
                              //   label: 'Avg'.tr,
                              //   fontSize: 12,
                              //   color: Colors.black,
                              //   fontWeight: FontWeight.bold,
                              // )),
                              // Label(
                              //   label: ':',
                              //   fontWeight: FontWeight.bold,
                              // ),
                              Flexible(
                                child: Label(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    label: item.modalPrice != null
                                        ? formatCurrency.format(double.parse(
                                            item.modalPrice ?? 0.0))
                                        : ''),
                              )
                            ],
                          ),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Flexible(
                                  child: Label(
                                label: 'Min'.tr,
                                fontSize: 12,
                              )),
                              Label(label: ':'),
                              Flexible(
                                child: Label(
                                    fontSize: 12,
                                    label: item.minPrice != null
                                        ? formatCurrency.format(
                                            double.parse(item.minPrice ?? 0.0))
                                        : ''),
                              )
                            ],
                          ),
                          // Row(
                          //   children: [
                          //     Label(label: 'Min'),
                          //     Label(label: ':'),
                          //     Label(
                          //         label: item.minPrice != null
                          //             ? formatCurrency.format(
                          //                 double.parse(item.minPrice ?? 0.0))
                          //             : '')
                          //   ],
                          // ),
                          // Row(
                          //   mainAxisAlignment: MainAxisAlignment.center,
                          //   children: [
                          //     Flexible(
                          //         child: Label(
                          //       label: 'Avg',
                          //       fontSize: 12,
                          //     )),
                          //     Label(label: ':'),
                          //     Flexible(
                          //       child: Label(
                          //           fontSize: 12,
                          //           label: item.modalPrice != null
                          //               ? formatCurrency.format(double.parse(
                          //                   item.modalPrice ?? 0.0))
                          //               : ''),
                          //     )
                          //   ],
                          // ),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Flexible(
                                  child: Label(
                                label: 'Max'.tr,
                                fontSize: 12,
                              )),
                              Label(label: ':'),
                              Flexible(
                                child: Label(
                                    fontSize: 12,
                                    label: item.maxPrice != null
                                        ? formatCurrency.format(
                                            double.parse(item.maxPrice ?? 0.0))
                                        : ''),
                              )
                            ],
                          ),
                          // Label(
                          //   color: Colors.green,
                          //   label: item.modalPrice != null
                          //       ? formatCurrency
                          //           .format(double.parse(item.modalPrice ?? 0.0))
                          //       : '',
                          //   fontSize: 14,
                          //   fontWeight: FontWeight.bold,
                          //   textAlign: TextAlign.center,
                          // ),
                          // const Padding(
                          //   padding: EdgeInsets.only(right: 5),
                          //   child: Divider(
                          //     color: Colors.grey,
                          //   ),
                          // ),
                          // Label(
                          //   label: item.arrivalDate ?? 'NA',
                          //   fontSize: 12,
                          //   textAlign: TextAlign.center,
                          //   fontWeight: FontWeight.w600,
                          // ),
                        ],
                      )),
                ],
              ),
            ],
          ),
        ),
      ),
      GestureDetector(
        onTap: () {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                backgroundColor: Colors.white,
                alignment: Alignment.center,
                title: Label(
                  label: 'removeItem'.tr,
                  color: MLColors.blue,
                  fontWeight: FontWeight.bold,
                  textAlign: TextAlign.center,
                ),
                content: Label(
                  label: 'DoYouWantToRemoveItemFromWatchList'.tr,
                  textAlign: TextAlign.center,
                ),
                actions: [
                  ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: MLColors.blue),
                      onPressed: () async {
                        controller.removeWatchListItemId = item.id;
                        controller.isWatchListLoading.value = true;
                        await controller.removeItemFromWatchListMandiRate();
                        Get.close(1);
                      },
                      child: Label(
                        label: 'Yes'.tr,
                        color: Colors.white,
                      )),
                  ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: MLColors.blue),
                      onPressed: () {
                        Get.close(1);
                      },
                      child: Label(
                        label: 'No'.tr,
                        color: Colors.white,
                      )),
                ],
              );
            },
          );
        },
        child: const Align(
            alignment: Alignment.topRight,
            child: Icon(
              Icons.cancel,
              color: Colors.black,
            )),
      ),
    ]),
  );
}
