import 'package:meerolink/Farmer/Controller/farmer_controller.dart';
import 'package:meerolink/WeatherApp/controller/global_controller.dart';
import 'package:meerolink/WeatherApp/screens/weather_home.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/Widget/appbarbottomtext.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';

import '../../WeatherApp/screens/home_screen.dart';
import '../../utils/Widget/loading.dart';
import '../../utils/noDataFound.dart';
import '../../utils/routes.dart';
import '../farmblockdetail.dart';
import '../services/farm_services.dart';

class Farm extends StatefulWidget {
  const Farm({super.key});

  @override
  State<Farm> createState() => _FarmState();
}

class _FarmState extends State<Farm> {
  final FarmerController _controller = Get.find<FarmerController>();
  final RxBool _isVisible = true.obs;
  ScrollController? _hideButtonController;
  @override
  void initState() {
    super.initState();
    _hideButtonController = ScrollController();
    _hideButtonController!.addListener(() {
      // log(_hideButtonController!.position.userScrollDirection.toString());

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

  @override
  void dispose() {
    _hideButtonController!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar("My Farms".tr),
      drawer: Drawer(
        child: MLDrawer(),
      ),
      floatingActionButton: Obx(() => Visibility(
            visible: _isVisible.value,
            child: FloatingActionButton(
              backgroundColor: MLColors.newAppBarColor,
              foregroundColor: Colors.white,
              onPressed: () {
                Get.toNamed(Routes.addfarmblock)!.then((value) {
                  setState(() {});
                });

                // Respond to button press
              },
              child: const Icon(Icons.add),
              //icon: const Icon(CupertinoIcons.plus_app),
              //label: Text('Add Farm'.tr),
            ),
          )),
      body: Column(
        children: [
          AppBarBottomText(
            text: "View Farm".tr,
            height: 40,
          ),
          Expanded(
            child: FutureBuilder(
              future: FarmServices().getFarmList(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingBox();
                } else if (snapshot.connectionState == ConnectionState.done) {
                  if (snapshot.hasError) {
                    return NoDataFound(
                      errormsg: snapshot.error.toString(),
                    );
                  } else if (snapshot.hasData && snapshot.data!.isSuccess) {
                    var snaps = snapshot.data!.data!.farmBlock!;
                    if (snaps.isEmpty) {
                      return NoDataFound(
                          errormsg: "You haven't added a farm yet...".tr);
                    } else {
                      return ListView.builder(
                        controller: _hideButtonController,
                        shrinkWrap: true,
                        // physics: const NeverScrollableScrollPhysics(),
                        itemCount: snaps.length,
                        itemBuilder: (context, index) {
                          var snap = snaps[index];
                          return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: ListTile(
                              tileColor: Colors.grey.shade100,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              onTap: () async {
                                Get.to(() => FarmBlockDetail(
                                        snap.farmBlockId, true))!
                                    .then((value) {
                                  setState(() {});
                                });
                              },
                              // trailing: InkWell(
                              //   onTap: () async {
                              //     await _controller
                              //         .getFarmBlockDetails(snap.farmBlockId)
                              //         .then((value) {
                              //       Get.to(() => FarmBlockDetail(
                              //               snap.farmBlockId, false))!
                              //           .then((value) {
                              //         setState(() {});
                              //       });
                              //     });
                              //   },
                              //   child: Column(
                              //     mainAxisAlignment: MainAxisAlignment.center,
                              //     children: [
                              //       Image.asset(
                              //         'assets/images/edit.png',
                              //         scale: 10,
                              //       ),
                              //     ],
                              //   ),
                              // ),

                              //  IconButton(
                              //   onPressed: () {
                              //     Get.to(() => FarmBlockDetail(
                              //             snap.farmBlockId, false))!
                              //         .then((value) {
                              //       setState(() {});
                              //     });
                              //   },
                              //   icon: const Icon(
                              //     Icons.edit,
                              //     //  CupertinoIcons.pencil_ellipsis_rectangle,
                              //     color: MLColors.newAppBarColor,
                              //   ),
                              // ),
                              title: Text(
                                "${snap.farmBlockName == null || snap.farmBlockName!.isEmpty ? snap.farmBlockExtension! : snap.farmBlockName!} - ${snap.cityName!}",
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Row(
                                children: [
                                  Text("${snap.acerage} ${'Acres'.tr}"),
                                  const Spacer(),
                                  snap.isMoistureSensor != null &&
                                          snap.isMoistureSensor != "No"
                                      ? Image.asset(
                                          "assets/images/metering.png",
                                          scale: 12,
                                          color: MLColors.newBlueColor,
                                        )
                                      : SizedBox(),
                                  TextButton.icon(
                                    icon: const Icon(
                                        CupertinoIcons.cloud_bolt_rain),
                                    style: TextButton.styleFrom(
                                        foregroundColor: kSecondaryColor),
                                    label: Text("View Weather".tr),
                                    onPressed: () {
                                      Get.find<GlobalController>()
                                              .farmblockName
                                              .value =
                                          snap.farmBlockExtension ?? "";

                                      Get.to(
                                        () => WeatherScreen(
                                            farmblockId: snap.farmBlockId!),
                                      );
                                    },
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }
                  } else {
                    return Text("Something Went Wrong!!!".tr);
                  }
                } else {
                  return Text("Something Went Wrong!!!".tr);
                }
              },
            ),
          )
        ],
      ),
    );
  }
}
