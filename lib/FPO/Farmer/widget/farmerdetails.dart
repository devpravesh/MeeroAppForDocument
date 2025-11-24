import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/FPO/Models/listoffarmerdetails.dart';
import 'package:meerolink/FPO/Services/services.dart';
import 'package:meerolink/Farmer/Controller/farmer_controller.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';

import '../../../Farmer/Farm/Additional Info/additional_info_index_page.dart';
import '../../../Farmer/farmblockdetail.dart';
import '../../../utils/fullimageview.dart';

// ignore: must_be_immutable
class FarmerDetailPageWidget extends StatelessWidget {
  FarmerDetailPageWidget(
      {super.key,
      required this.recType,
      required this.farmer,
      this.farmerProductiondata,
      this.farmassets,
      this.farmblock,
      this.fpo,
      this.isRequestedFarmer = false,
      this.id});
  // ignore: prefer_typing_uninitialized_variables
  final recType;
  final Farmer farmer;
  List<FarmerProductionDatum>? farmerProductiondata;
  List<Farmasset>? farmassets;
  List<FarmBlock>? farmblock;
  List<Fpo>? fpo;
  final bool isRequestedFarmer;
  final int? id;
  final ScrollController scrollController = ScrollController();
  final FarmerController _controller = Get.put(FarmerController());

  /// /* if [isRequestedFarmer] true then id is required*/
  ///
  ///
  final RxBool isLoading = false.obs;
  @override
  Widget build(BuildContext context) {
    return Obx(() => Stack(
          children: [
            SafeArea(
              child: SingleChildScrollView(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(
                              height: 5,
                            ),
                            Align(
                              alignment: Alignment.center,
                              child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: InkWell(
                                    onTap: () {
                                      if (farmer.filePath != null) {
                                        Get.to(() => FullScreenImage(
                                              imageUrl: farmer.filePath != null
                                                  ? farmer.filePath!
                                                  : '',
                                            ));
                                      }
                                    },
                                    child: farmer.filePath != null
                                        ? CircleAvatar(
                                            radius: 45,
                                            backgroundImage:
                                                NetworkImage(farmer.filePath!),
                                          )
                                        : Container(
                                            height: 45,
                                            width: 45,
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(Icons.person),
                                          ),
                                  )),
                            ),
                            const SizedBox(height: 16),
                            Column(
                              children: [
                                customeTextRow(
                                    title: 'Name: '.tr,
                                    text:
                                        '${farmer.salutation ?? ""} ${farmer.firstName ?? ""}${farmer.middleName != null && farmer.middleName!.isNotEmpty ? " ${farmer.middleName} " : " "}${farmer.lastName ?? ""}'),
                                //  const Divider(),
                                //const SizedBox(height: 8),
                                farmer.emailId != null &&
                                        farmer.emailId!.isEmpty
                                    ? customeTextRow(
                                        title: 'Email: '.tr, text: "")
                                    : customeTextRow(
                                        title: 'Email: '.tr,
                                        text: farmer.emailId ?? ""),

                                customeTextRow(
                                    title: 'Address:'.tr,
                                    text:
                                        '${farmer.street1 ?? ""}, ${farmer.street2 ?? ""} ${farmer.cityName ?? ""} ${farmer.stateName ?? ""} ${farmer.countryName ?? ""}, ${farmer.pincodeName ?? ""}'),
                                if (farmer.districtName != null &&
                                    farmer.districtName!.isNotEmpty)
                                  customeTextRow(
                                      title: 'District : '.tr,
                                      text: farmer.districtName),
                                if (farmer.blockName != null &&
                                    farmer.blockName!.isNotEmpty)
                                  customeTextRow(
                                      title: 'Block : '.tr,
                                      text: farmer.blockName),
                                if (farmer.panchayatName != null &&
                                    farmer.panchayatName!.isNotEmpty)
                                  customeTextRow(
                                      title: 'Panchayat : '.tr,
                                      text: farmer.panchayatName),
                                if (farmer.villageName != null &&
                                    farmer.villageName!.isNotEmpty)
                                  customeTextRow(
                                      title: 'Village : '.tr,
                                      text: farmer.villageName),
                                farmer.aadharNo != null &&
                                        farmer.aadharNo!.isEmpty
                                    ? customeTextRow(
                                        title: 'Aadhaar No.: '.tr, text: "")
                                    : customeTextRow(
                                        title: 'Aadhaar No.: '.tr,
                                        text: farmer.aadharNo ?? ""),

                                farmer.mobile != null && farmer.mobile!.isEmpty
                                    ? customeTextRow(
                                        title: 'Mobile: '.tr, text: "")
                                    : customeTextRow(
                                        title: 'Mobile: '.tr,
                                        text: farmer.mobile ?? "",
                                      ),
                                farmer.alternateMobile != null &&
                                        farmer.alternateMobile!.isEmpty
                                    ? customeTextRow(
                                        title: 'Alternate Mobile: '.tr,
                                        text: "")
                                    : customeTextRow(
                                        title: 'Alternate Mobile: '.tr,
                                        text: farmer.alternateMobile ?? "",
                                      ),
                                farmer.birthDateLang != null &&
                                        farmer.birthDateLang!.toString().isEmpty
                                    ? customeTextRow(
                                        title: 'Date Of Birth: '.tr, text: "")
                                    : customeTextRow(
                                        title: 'Date Of Birth: '.tr,
                                        text: farmer.birthDateLang),

                                farmer.gender != null &&
                                        farmer.gender!.toString().isEmpty
                                    ? customeTextRow(
                                        title: 'Gender: '.tr, text: "")
                                    : customeTextRow(
                                        title: 'Gender: '.tr,
                                        text: farmer.gender ?? 'NA',
                                      ),

                                farmer.totalacreage != null &&
                                        farmer.totalacreage!.toString().isEmpty
                                    ? customeTextRow(
                                        title: 'Total Acerage: '.tr, text: "")
                                    : customeTextRow(
                                        title: 'Total Acerage: '.tr,
                                        text: farmer.totalacreage ?? "",
                                      ),

                                farmer.createDate != null &&
                                        farmer.createDateLang!
                                            .toString()
                                            .isEmpty
                                    ? customeTextRow(
                                        title: 'Created Date: '.tr, text: "")
                                    : customeTextRow(
                                        title: 'Created Date: '.tr,
                                        text: farmer.createDateLang),

                                Container(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "farmassets".tr,
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                              // backgroundColor:
                                              //     knewTextColor,
                                              side: BorderSide.none,
                                              foregroundColor: knewTextColor),
                                          child: Text(
                                            "additionalinfo".tr,
                                            textAlign: TextAlign.end,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                          onPressed: () {
                                            Get.to(
                                                () => AdditionalInfoIndexPage(
                                                      farmerId: farmer.farmerId,
                                                    ));
                                          })
                                    ],
                                  ),
                                ),
                                const SizedBox(
                                  height: 10,
                                ),
                                farmassets != null && farmassets!.isNotEmpty
                                    ? Table(
                                        columnWidths: const {
                                          0: FlexColumnWidth(6),
                                          1: FlexColumnWidth(2),
                                        },
                                        border: const TableBorder(
                                          top: BorderSide(color: Colors.grey),
                                          left: BorderSide(color: Colors.grey),
                                          right: BorderSide(color: Colors.grey),
                                          bottom:
                                              BorderSide(color: Colors.grey),
                                        ),
                                        children: [
                                          TableRow(
                                              decoration: BoxDecoration(
                                                  color: Colors.green[700],
                                                  border: const Border()),
                                              children: [
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.all(5.0),
                                                  child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text('farmassets'.tr,
                                                            style:
                                                                const TextStyle(
                                                                    color: Colors
                                                                        .white,
                                                                    fontSize:
                                                                        18.0))
                                                      ]),
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.all(5.0),
                                                  child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        Text('Quantity'.tr,
                                                            style:
                                                                const TextStyle(
                                                                    color: Colors
                                                                        .white,
                                                                    fontSize:
                                                                        18.0))
                                                      ]),
                                                ),
                                              ]),
                                          for (var i = 0;
                                              i < farmassets!.length;
                                              i++)
                                            TableRow(
                                                decoration: BoxDecoration(
                                                    border:
                                                        Border.all(width: 0.1)),
                                                children: [
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            5.0),
                                                    child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(farmassets![i]
                                                                  .farmAssetsName ??
                                                              "NA")
                                                        ]),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            5.0),
                                                    child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .center,
                                                        children: [
                                                          Text(farmassets![i]
                                                                  .quantity
                                                                  ?.toString() ??
                                                              "NA")
                                                        ]),
                                                  ),
                                                ]),
                                        ])
                                    : Container(
                                        // height: 10,
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                            border:
                                                Border.all(color: Colors.grey)),
                                        child: Text(
                                          "${"farmassets".tr} ${"Not Available".tr}",
                                          style: const TextStyle(
                                              color: Colors.red),
                                        )),
                                const SizedBox(
                                  height: 10,
                                ),
                                farmblock?.isNotEmpty ?? false
                                    ? Table(
                                        columnWidths: const {
                                          0: FlexColumnWidth(5),
                                          1: FlexColumnWidth(3),
                                          2: FlexColumnWidth(2),
                                        },
                                        border: const TableBorder(
                                          top: BorderSide(color: Colors.grey),
                                          left: BorderSide(color: Colors.grey),
                                          right: BorderSide(color: Colors.grey),
                                          bottom:
                                              BorderSide(color: Colors.grey),
                                        ),
                                        children: [
                                          TableRow(
                                              decoration: BoxDecoration(
                                                  color: Colors.green[700],
                                                  border: const Border()),
                                              children: [
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.all(5.0),
                                                  child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text('Name'.tr,
                                                            style:
                                                                const TextStyle(
                                                                    color: Colors
                                                                        .white,
                                                                    fontSize:
                                                                        18.0))
                                                      ]),
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.all(5.0),
                                                  child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text('City'.tr,
                                                            style:
                                                                const TextStyle(
                                                                    color: Colors
                                                                        .white,
                                                                    fontSize:
                                                                        18.0))
                                                      ]),
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.all(5.0),
                                                  child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        Text('Acre'.tr,
                                                            style:
                                                                const TextStyle(
                                                                    color: Colors
                                                                        .white,
                                                                    fontSize:
                                                                        18.0))
                                                      ]),
                                                ),
                                              ]),
                                          for (var i = 0;
                                              i < farmblock!.length;
                                              i++)
                                            TableRow(
                                                decoration: BoxDecoration(
                                                    border:
                                                        Border.all(width: 0.1)),
                                                children: [
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            5.0),
                                                    child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(farmblock![i]
                                                                  .farmBlockExtension ??
                                                              "")
                                                        ]),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            5.0),
                                                    child: GestureDetector(
                                                      onTap: () async {
                                                        await _controller
                                                            .getFarmBlockDetails(
                                                                farmblock![i]
                                                                    .farmBlockId!);
                                                        Get.to(() =>
                                                            FarmBlockDetail(
                                                                farmblock![i]
                                                                    .farmBlockId!,
                                                                true));
                                                      },
                                                      child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                              farmblock![i]
                                                                      .cityName ??
                                                                  "",
                                                              style: const TextStyle(
                                                                  color:
                                                                      knewTextColor),
                                                            )
                                                          ]),
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            5.0),
                                                    child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .center,
                                                        children: [
                                                          Text(farmblock![i]
                                                                  .acerage ??
                                                              "")
                                                        ]),
                                                  ),
                                                ]),
                                        ])
                                    : Container(
                                        // height: 10,
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                            border:
                                                Border.all(color: Colors.grey)),
                                        child: Text(
                                          "farmblockNotAvailable".tr,
                                          style: const TextStyle(
                                              color: Colors.red),
                                        )),
                              ],
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            if (Get.find<DashboardController>().role != "7")

                              /// for FPO
                              buttonsbasedonCondition(farmer.isManagementUser!)
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (isLoading.value) const LoadingBackgroungBox()
          ],
        ));
  }

  Widget buttonsbasedonCondition(isManagementUser) {
    if (recType == "Pending for FPO Approval") {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              foregroundColor: Colors.white,
              backgroundColor: MLColors.newAppBarColor,
            ),
            onPressed: () async {
              isLoading(true);
              await FPOServices()
                  .updatefarmerstatus("Approved", farmer.farmerId);
              isLoading(false);
            },
            child: Text("Approved".tr),
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              foregroundColor: Colors.white,
              backgroundColor: Colors.redAccent,
            ),
            onPressed: () async {
              isLoading(true);
              await FPOServices().updatefarmerstatus("Reject", farmer.farmerId);
              isLoading(false);
            },
            child: Text("Reject".tr),
          ),
        ],
      );
    }
    //  else if (recType == "Approved" && isManagementUser == 1) {
    //   return Row(
    //     mainAxisAlignment: MainAxisAlignment.spaceAround,
    //     children: [
    //       OutlinedButton(
    //         style: OutlinedButton.styleFrom(
    //           shape: RoundedRectangleBorder(
    //             borderRadius: BorderRadius.circular(10),
    //           ),
    //           foregroundColor: Colors.white,
    //           backgroundColor: Colors.grey,
    //         ),
    //         onPressed: () {
    //           Get.back();
    //         },
    //         child: Text("Back".tr),
    //       ),
    //       OutlinedButton(
    //         style: OutlinedButton.styleFrom(
    //           shape: RoundedRectangleBorder(
    //             borderRadius: BorderRadius.circular(10),
    //           ),
    //           foregroundColor: Colors.white,
    //           backgroundColor: MLColors.newAppBarColor,
    //         ),
    //         onPressed: () async {
    //           isLoading(true);
    //           await FPOServices().assignManagementRole(
    //               Get.find<DashboardController>().companyId, farmer.farmerId,
    //               work: AssignRemove.remove);
    //           isLoading(false);
    //         },
    //         child: Text("Remove Management Role".tr),
    //       ),
    //     ],
    //   );
    // } else
    // if (recType == "Approved" && isManagementUser == 0) {
    //   return Row(
    //     mainAxisAlignment: MainAxisAlignment.spaceAround,
    //     children: [
    //       OutlinedButton(
    //         style: OutlinedButton.styleFrom(
    //           shape: RoundedRectangleBorder(
    //             borderRadius: BorderRadius.circular(10),
    //           ),
    //           foregroundColor: Colors.white,
    //           backgroundColor: Colors.grey,
    //         ),
    //         onPressed: () {
    //           Get.back();
    //         },
    //         child: Text("Back".tr),
    //       ),
    //       OutlinedButton(
    //         style: OutlinedButton.styleFrom(
    //           shape: RoundedRectangleBorder(
    //             borderRadius: BorderRadius.circular(10),
    //           ),
    //           foregroundColor: Colors.white,
    //           backgroundColor: MLColors.newAppBarColor,
    //         ),
    //         onPressed: () async {
    //           isLoading(true);
    //           await FPOServices().assignManagementRole(
    //               Get.find<DashboardController>().companyId, farmer.farmerId,
    //               work: AssignRemove.assign);
    //           isLoading(false);

    //           // Perform action for "Assign Management Role"
    //         },
    //         child: Text("Assign Management Role".tr),
    //       ),
    //     ],
    //   );
    // } else
    if (recType == "Pending for Admin Approval" || recType == "Rejected") {
      return Center(
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            foregroundColor: Colors.white,
            backgroundColor: Colors.grey,
          ),
          onPressed: () {
            // FPOServices().assignManagementRole(
            //     Get.find<DashboardController>().companyId, farmer.farmerId,
            //     work: AssignRemove.assign);
            Get.back();
          },
          child: Text("Back".tr),
        ),
      );
    } else if (recType == "Approval Request") {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              foregroundColor: Colors.white,
              backgroundColor: MLColors.newAppBarColor,
            ),
            onPressed: () async {
              isLoading(true);
              await FPOServices()
                  .approveOrReject(id, AcceptOrReject.Accepted)
                  .then((value) {
                Get.back();
              });
              isLoading(false);
            },
            child: Text("Accept".tr),
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              foregroundColor: Colors.white,
              backgroundColor: Colors.redAccent,
            ),
            onPressed: () async {
              isLoading(true);
              await FPOServices()
                  .approveOrReject(id, AcceptOrReject.Reject)
                  .then((value) {
                Get.back();
              });
              isLoading(false);
            },
            child: Text("Reject".tr),
          ),
        ],
      );
    } else {
      return const SizedBox.shrink(); // Returns an empty widget
    }
  }

  // String maskAllButLastFourDigits(var number) {
  //   String numberStr = number.toString();
  //   if (numberStr.length >= 4) {
  //     String lastFourDigits = numberStr.substring(numberStr.length - 4);
  //     String maskedDigits = '*' * (numberStr.length - 4) + lastFourDigits;
  //     return maskedDigits;
  //   } else {
  //     return numberStr;
  //   }
  // }
}
