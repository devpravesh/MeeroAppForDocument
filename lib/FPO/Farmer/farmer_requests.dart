import 'package:meerolink/FPO/Models/pendingfarmerrequestforfpo.dart';
import 'package:meerolink/FPO/Services/services.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/Widget/loading.dart';
import '../../utils/noDataFound.dart';
import 'widget/requested_farmer_card.dart';
import 'widget/requested_farmer_detailspage.dart';

class FarmersRequest extends StatefulWidget {
  const FarmersRequest({super.key});

  @override
  State<FarmersRequest> createState() => _FarmersRequestState();
}

class _FarmersRequestState extends State<FarmersRequest> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar("Farmers Requests".tr),
      drawer: Drawer(
        child: MLDrawer(),
      ),
      body: FutureBuilder<PendindFarmerRequestForFpoModel>(
        future: FPOServices().getPendingFarmerRequestForFPO(),
        builder:
            (context, AsyncSnapshot<PendindFarmerRequestForFpoModel> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingBox();
          } else if (snapshot.connectionState == ConnectionState.done) {
            if (snapshot.data == null) {
              return NoDataFound(
                errormsg: "No Records Found!!!".tr,
              );
            } else if (snapshot.hasError) {
              return NoDataFound(
                errormsg: snapshot.error.toString(),
              );
            } else if (snapshot.hasData) {
              var snaps = snapshot.data!.farmer!;

              return snaps.isEmpty
                  ? NoDataFound(
                      errormsg: "No Records Found!!!".tr,
                    )
                  : ListView.builder(
                      itemCount: snaps.length,
                      itemBuilder: (context, index) {
                        var snap = snaps[index];
                        return Column(
                          children: [
                            Container(
                              margin: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(12))),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8.0),
                              child: ListTile(
                                onTap: () {
                                  Get.to(
                                    () => RequestedFarmerDetailPage(
                                      farmerId: snap.farmerId!,
                                      id: snap.id,
                                    ),
                                  )!
                                      .then((value) {
                                    setState(() {});
                                  });
                                },
                                //textColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                      color: Colors.transparent, width: 1),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                title: Text(
                                  snap.farmerName ?? "",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                subtitle: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.location_on_outlined,
                                          color: Colors.black,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          snap.cityName ?? "",
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                    Tooltip(
                                      message: "Created On".tr,
                                      child: Row(
                                        children: [
                                          const Icon(
                                            CupertinoIcons.calendar,
                                            color: Colors.black,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            snap.createDateLang!,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                            // customDivider()
                          ],
                        );
                      },
                    );
            } else {
              return Text("Something Went Wrong!!!".tr);
            }
          } else {
            return Text("Something Went Wrong!!!".tr);
          }
        },
      ),
    );
  }
}
