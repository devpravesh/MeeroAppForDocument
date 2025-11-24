import 'package:meerolink/Dashboard/Models/contactusmodel.dart';
import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/Widget/appbarbottomtext.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';
//import 'package:meerolink/utils/Widget/cachednetworkimage.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:flutter/Material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/fullimageview.dart';

class ContactUS extends StatelessWidget {
  ContactUS({super.key});
  final DashboardController _controller = Get.find<DashboardController>();
  @override
  Widget build(BuildContext context) {
    if (_controller.contactusResp.isEmpty) {
      _controller.getContactUs();
    }
    return Scaffold(
        // backgroundColor: MLColors.contactUsBackgroundColor,
        appBar: customAppBar("Contact Us".tr),
        drawer: Drawer(
          child: MLDrawer(),
        ),
        body: Obx(
          () => _controller.iscontactUsLoading.value
              ? const LoadingBox()
              : _controller.contactusResp.isEmpty
                  ? NoDataFound(
                      errormsg: "Something Went Wrong!!!".tr,
                    )
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          Container(
                            color: MLColors.contactUsBackgroundColor,
                            padding: const EdgeInsets.all(20),
                            child: Image.asset(
                              MLconst.contactUsImage,
                              height: Get.height * 0.3,
                              width: Get.width,
                              filterQuality: FilterQuality.high,
                              fit: BoxFit.fill,
                            ),
                          ),
                          // const AppBarBottomText(
                          //   text: "Call or write to us",
                          //   height: 40,
                          // ),
                          const SizedBox(
                            height: 20,
                          ),
                          SizedBox(
                            // height: Get.height*0.2,
                            width: Get.width,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Padding(
                                    padding: EdgeInsets.all(10),
                                    child: Icon(
                                      Icons.location_pin,
                                      color: MLColors.blue,
                                    )),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Meero Digital Labs Private Limited'.tr,
                                        style: const TextStyle(
                                            fontSize: 16,
                                            color: MLColors.onBoardingTextColor,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        '1st Floor, CenterPoint, MVIRDC, World Trade Center, Center 1, Cuffe Parade, Mumbai, Maharashtra 400005'
                                            .tr,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: MLColors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          if (_controller
                                  .contactusResp[0].meeroContacts?.isNotEmpty ??
                              false)
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 16.0, vertical: 8.0),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: AppBarBottomText(
                                  text: "meeroContactPerson".tr,
                                  design:
                                      AppBarDesign.greenDesignWithRoundedBorder,
                                ),
                              ),
                            ),
                          ListView.builder(
                              padding: const EdgeInsets.all(0),
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _controller
                                      .contactusResp[0].meeroContacts?.length ??
                                  0,
                              itemBuilder: (BuildContext context, int index) {
                                var snap = _controller
                                    .contactusResp[0].meeroContacts![index];
                                return contactTile(snap);
                              }),
                          if (_controller
                                  .contactusResp[0].contacts?.isNotEmpty ??
                              false)
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 16.0, vertical: 8.0),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: AppBarBottomText(
                                  text: "fpoContactPerson".tr,
                                  design:
                                      AppBarDesign.greenDesignWithRoundedBorder,
                                ),
                              ),
                            ),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount:
                                _controller.contactusResp[0].contacts!.length,
                            itemBuilder: (BuildContext context, int index) {
                              var snap =
                                  _controller.contactusResp[0].contacts![index];
                              if (_controller.contactusResp[0].recType ==
                                  "FPO") {
                                return Container(
                                  margin: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                      borderRadius: const BorderRadius.all(
                                          Radius.circular(12)),
                                      color: Colors.grey.shade100),
                                  child: ListTile(
                                    trailing: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        IconButton(
                                          onPressed: () {
                                            launchUrl(Uri(
                                                scheme: "tel",
                                                path: "+91${snap.mobile}"));
                                          },
                                          icon: const Icon(
                                            Icons.call,
                                            color: Colors.green,
                                          ),
                                        ),
                                      ],
                                    ),
                                    title: Text(
                                      snap.fpoName ?? "",
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    subtitle: Column(
                                      children: [
                                        Row(children: [
                                          const Icon(
                                            Icons.person_2_outlined,
                                            color: Colors.green,
                                            size: 18,
                                          ),
                                          const SizedBox(
                                            width: 5,
                                          ),
                                          Flexible(
                                            child: Text(
                                                "${snap.salutation} ${snap.firstName} ${snap.lastName}"),
                                          ),
                                        ]),
                                        const SizedBox(
                                          width: 10,
                                        ),
                                        Row(children: [
                                          const Icon(
                                            Icons.call_outlined,
                                            color: Colors.green,
                                            size: 18,
                                          ),
                                          const SizedBox(
                                            width: 5,
                                          ),
                                          Text(snap.mobile ?? "NA"),
                                        ]),
                                        const SizedBox(
                                          width: 10,
                                        ),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.email_outlined,
                                              color: Colors.green,
                                              size: 18,
                                            ),
                                            const SizedBox(
                                              width: 5,
                                            ),
                                            Flexible(
                                              child: Text(
                                                  snap.emailId == null ||
                                                          snap.emailId!.isEmpty
                                                      ? "NA"
                                                      : snap.emailId!),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.location_on_outlined,
                                              color: Colors.green,
                                              size: 18,
                                            ),
                                            const SizedBox(
                                              width: 5,
                                            ),
                                            Flexible(
                                              child: Text(
                                                snap.address!,
                                                maxLines: 4,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              } else {
                                return contactTile(snap);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
        ));
  }

  // Unified contactTile to accept either Contact or MeeroContacts
  ListTile contactTile(dynamic snap) {
    // Both Contact and MeeroContacts have similar fields
    String? mobile = snap.mobile;
    String? emailId = snap.emailId;
    String salutation = snap.salutation ?? "";
    String firstName = snap.firstName ?? "";
    String lastName = snap.lastName ?? "";

    return ListTile(
      trailing: SizedBox(
        width: Get.width * 0.1,
        child: InkWell(
          onTap: () {
            launchUrl(Uri(scheme: "tel", path: "+91${mobile ?? ""}"));
          },
          child: const Icon(
            Icons.call,
            color: Colors.green,
          ),
        ),
      ),
      subtitle: Column(
        children: [
          Row(children: [
            const Icon(
              Icons.call,
              color: Colors.green,
              size: 18,
            ),
            const SizedBox(
              width: 5,
            ),
            Text(mobile ?? "NA"),
          ]),
          const SizedBox(
            width: 10,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.email_outlined,
                color: Colors.green,
                size: 18,
              ),
              const SizedBox(
                width: 5,
              ),
              Flexible(
                child:
                    Text(emailId == null || emailId.isEmpty ? "NA" : emailId),
              ),
            ],
          ),
          const Divider(
            thickness: 0.5,
          )
        ],
      ),
      title: Text("$salutation $firstName $lastName"),
    );
  }
}

class LocalCachedNetworkImage extends StatelessWidget {
  const LocalCachedNetworkImage({
    super.key,
    required this.filepath,
    this.scale = 20.0,
    this.height = 100,
    this.width = 100,
  });

  final filepath;
  final double scale;
  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Get.to(() => FullScreenImage(
              imageUrl: filepath ?? "",
            ));
      },
      child: Image.network(
        filepath ?? "",
        height: height,
        width: width,
        scale: scale,
        loadingBuilder: (context, widget, loadingProgress) {
          if (loadingProgress == null) {
            // Image is fully loaded
            return widget;
          } else {
            // Image is still loading
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
              ),
            );
          }
        },
        errorBuilder: (context, error, stackTrace) {
          // Error occurred while loading the image
          return const Icon(
            Icons.person,
            color: MLColors.newBlueColor,
            size: 30,
          );
        },
      ),
    );
  }
}
