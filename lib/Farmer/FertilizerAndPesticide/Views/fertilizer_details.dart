import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meerolink/Farmer/FertilizerAndPesticide/Services/services.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';
import 'package:meerolink/utils/constants.dart';

import '../../../utils/Widget/loading.dart';
import '../../../utils/noDataFound.dart';
import '../Models/fertilizer_detail.dart';

class ViewFertilizer extends StatelessWidget {
  const ViewFertilizer({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar("View Fertilizer".tr),
      body: FutureBuilder(
        future: FertilizerServices().getFertilizerdetails(id),
        builder: (context, AsyncSnapshot<FertilizerDetailModel> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingBackgroungBox();
          } else if (snapshot.connectionState == ConnectionState.done) {
            if (snapshot.data == null) {
              return NoDataFound(
                errormsg: "Details Not Found".tr,
              );
            } else if (snapshot.hasError) {
              return NoDataFound(
                errormsg: snapshot.error.toString(),
              );
            } else if (snapshot.hasData) {
              if (snapshot.data!.viewById!.isEmpty) {
                return NoDataFound(
                  errormsg: "Details Not Found".tr,
                );
              } else {
                return Container(
                  decoration: BoxDecoration(
                    // knewBackgroundColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        customeTextRow(
                            title: "Farmblock".tr,
                            text: snapshot.data!.viewById![0].farmBlock
                                .toString()),
                        // const Divider(
                        //   thickness: 0.5,
                        // ),
                        customeTextRow(
                            title: "Crop Variety".tr,
                            text: snapshot.data!.viewById![0].cropVarietyName
                                .toString()),
                        // const Divider(
                        //   thickness: 0.5,
                        // ),
                        customeTextRow(
                            title: "Type".tr,
                            text: snapshot.data!.viewById![0].recordType
                                .toString()),
                        // const Divider(
                        //   thickness: 0.5,
                        // ),
                        customeTextRow(
                            title: "Fertilizer Name".tr,
                            text: snapshot.data!.viewById![0].consumeName
                                .toString()),
                        // const Divider(
                        //   thickness: 0.5,
                        // ),
                        customeTextRow(
                            title: "Date".tr,
                            text: snapshot
                                .data!.viewById![0].consumptionDateLang),
                        // const Divider(
                        //   thickness: 0.5,
                        // ),
                        customeTextRow(
                            title: "Area Covered (in Acre)".tr,
                            text: snapshot.data!.viewById![0].areaCovered
                                .toString()),
                        // const Divider(
                        //   thickness: 0.5,
                        // ),
                        customeTextRow(
                            title: "Quantity".tr,
                            text: snapshot.data!.viewById![0].quantity
                                .toString()),
                        if (snapshot.data!.viewById![0].cost != null &&
                            snapshot.data!.viewById![0].cost!.isNotEmpty)
                          customeTextRow(
                              title: "cost".tr,
                              text:
                                  snapshot.data!.viewById![0].cost.toString()),
                      ],
                    ),
                  ),
                );
              }
            } else {
              return Text("Something went wrong!!!".tr);
            }
          } else {
            return Text("Something went wrong!!!".tr);
          }
        },
      ),
    );
  }

  // Widget _texOfRow(label, data) {
  //   return Row(
  //     children: [
  //       Expanded(
  //         child: Text(label,
  //             style: const TextStyle(
  //                 color: Colors.black, fontWeight: FontWeight.w600)),
  //       ),
  //       //const Spacer(),
  //       Expanded(
  //         flex: 2,
  //         // width: Get.width * 0.47,
  //         child: Text(
  //           ': $data',
  //           maxLines: 3,
  //           style: const TextStyle(color: Colors.black),
  //         ),
  //       ),
  //     ],
  //   );
  // }
}
