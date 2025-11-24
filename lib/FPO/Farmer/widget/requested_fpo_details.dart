import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../Views/profileModel.dart';
import '../../../utils/Widget/cachednetworkimage.dart';
import '../../../utils/Widget/custom_row.dart';
import '../../../utils/Widget/loading.dart';
import '../../../utils/colors.dart';
import '../../Services/services.dart';

class RequestedFPODetails extends StatelessWidget {
  RequestedFPODetails({
    super.key,
    required this.profile,
    required this.id,
  });

  final Profile profile;
  final int id;
  final RxBool isLoading = false.obs;
  @override
  Widget build(BuildContext context) {
    return Obx(() => Stack(children: [
          SingleChildScrollView(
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
                        Align(
                          alignment: Alignment.center,
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: SizedBox(
                              height: 100,
                              child: ClipOval(
                                  child: CachedNetworkImage(
                                filepath: profile.avatar,
                                scale: 1,
                                height: 100.0,
                                width: 100.0,
                              )),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(12))),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  "${profile.title ?? ""}(${profile.shortName ?? ""})",
                                  style: const TextStyle(
                                      color: kSecondaryColor,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(CupertinoIcons.person),
                                    const Spacer(),
                                    Text(
                                        "${profile.salutation ?? ""} ${profile.firstName ?? ""} ${profile.middleName ?? ""} ${profile.lastName ?? ""}"),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(CupertinoIcons.mail),
                                    const Spacer(),
                                    Expanded(
                                        child: Text(
                                      profile.emailId ?? "",
                                      textAlign: TextAlign.end,
                                    )),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                InkWell(
                                  onTap: () {
                                    launchUrl(Uri(
                                        scheme: "tel",
                                        path: "+91${profile.mobile}"));
                                  },
                                  child: Row(
                                    children: [
                                      const Icon(CupertinoIcons.phone),
                                      const Spacer(),
                                      Text(profile.mobile ?? ""),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        customeTextRow(
                            title: "Address:".tr,
                            text: "${profile.address ?? ""} "),
                        const SizedBox(height: 16),
                        customeTextRow(
                            title: "GST:".tr, text: profile.gstin ?? ""),
                        const SizedBox(height: 16),
                        customeTextRow(
                            title: "PAN:".tr, text: profile.pan ?? ""),
                        const SizedBox(height: 16),
                        if (profile.cinNo != null)
                          customeTextRow(
                              title: "CIN:".tr, text: profile.cinNo ?? ""),
                        if (profile.cinNo != null) const SizedBox(height: 16),
                        if (profile.establishmentDate != null)
                          customeTextRow(
                              title: "Est. Date:".tr,
                              text: DateFormat('dd-MMM-yyyy')
                                  .format(profile.establishmentDate!)),
                        const SizedBox(height: 16),
                        if (profile.bankName != null)
                          customeTextRow(
                              title: "Bank Name:".tr,
                              text: profile.bankName ?? ""),
                        const SizedBox(height: 16),
                        if (profile.accountHolderName != null)
                          customeTextRow(
                              title: "Account Holder's Name :".tr,
                              text: profile.accountHolderName ?? ""),
                        const SizedBox(height: 16),
                        if (profile.accountNo != null)
                          customeTextRow(
                              title: "Account Number:".tr,
                              text: profile.accountNo ?? ""),
                        const SizedBox(height: 16),
                        if (profile.ifscCode != null)
                          customeTextRow(
                              title: "IFSC Code:".tr,
                              text: profile.ifscCode ?? ""),
                        const SizedBox(height: 16),
                        if (profile.branchName != null)
                          customeTextRow(
                              title: "Branch Name:".tr,
                              text: profile.branchName ?? ""),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                CachedNetworkImage(
                                    filepath: profile.rcFilePath),
                                Text("Registration Certificate".tr)
                              ],
                            ),
                            Column(
                              children: [
                                CachedNetworkImage(
                                    filepath: profile.idProofFilePath),
                                Text("ID Proof".tr)
                              ],
                            )
                          ],
                        ),

                        const SizedBox(height: 16),

                        /// for FPO
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                foregroundColor: Colors.white,
                                backgroundColor: Colors.green,
                              ),
                              onPressed: () async {
                                isLoading(true);
                                await FPOServices()
                                    .approveOrReject(
                                        id, AcceptOrReject.Accepted)
                                    .whenComplete(() {
                                  isLoading(false);
                                });
                              },
                              child: Text("Approved".tr),
                            ),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                foregroundColor: Colors.white,
                                backgroundColor: Colors.redAccent,
                              ),
                              onPressed: () async {
                                isLoading(true);
                                await FPOServices()
                                    .approveOrReject(id, AcceptOrReject.Reject);
                                isLoading(false);
                              },
                              child: Text("Reject".tr),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isLoading.value) const LoadingBackgroungBox()
        ]));
  }

  // Widget customeTextRow(title, text) {
  //   return Row(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       SizedBox(
  //         width: Get.width * .45,
  //         child: Text(
  //           title,
  //           style:
  //               TextStyle(color: Colors.blue[800], fontWeight: FontWeight.w600),
  //         ),
  //       ),
  //       const Spacer(),
  //       SizedBox(
  //         width: Get.width * .45,
  //         child: Align(
  //           alignment: Alignment.centerRight,
  //           child: Tooltip(
  //             message: text,
  //             child: Text(
  //               text,
  //               maxLines: 5,
  //               textAlign: TextAlign.right,
  //               overflow: TextOverflow.ellipsis,
  //               style: TextStyle(
  //                 color: Colors.blue[800],
  //               ),
  //             ),
  //           ),
  //         ),
  //       )
  //     ],
  //   );
  // }
}
