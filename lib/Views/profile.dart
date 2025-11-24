import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meerolink/Bindings/farmerBinding.dart';
import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/Dashboard/services.dart';
import 'package:meerolink/Farmer/services/farmer_services.dart';
import 'package:meerolink/Views/profileModel.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/cachednetworkimage.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/fullimageview.dart';
import 'package:path/path.dart' as ext;
import 'package:path/path.dart' show extension;

import '../Farmer/Farm/Additional Info/additional_info_index_page.dart';
import '../Farmer/Farm/Farm Assets/farmassets_index_page.dart';
import '../Farmer/Reports/view_reports.dart';
import '../utils/Widget/imagepicker.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  File? _selectedImage;
  bool isButtonLoading = false;
  final DashboardController _controller = Get.find<DashboardController>();
  final TextEditingController _editingController = TextEditingController();

  String profilepicbase64 = '';
  late String fileext;

  Future<String> imageToBase64(var imagepath) async {
    File imagefile = File(imagepath); //convert Path to File
    Uint8List imagebytes = await imagefile.readAsBytes(); //convert to bytes
    String base64string = base64.encode(imagebytes);
    return base64string;
  }

  Future<void> _pickImage(ImageSource imgsrc) async {
    final pickedImage = await ImagePicker().pickImage(source: imgsrc);
    if (pickedImage != null) {
      _selectedImage = File(pickedImage.path);
      _cropImage();
    }
    setState(() {});
  }

  void showAlertDialog(BuildContext context) {
    // Create button

    // Create AlertDialog
    AlertDialog alert = AlertDialog(
      title: Text("Select Source".tr),
      content: SizedBox(
        height: 120,
        child: Column(
          children: [
            ListTile(
              onTap: () async {
                Get.back();
                await _pickImage(ImageSource.camera);
              },
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  const Icon(
                    Icons.camera_alt_outlined,
                    color: Color.fromARGB(255, 134, 51, 150),
                  ),
                  Text("Camera".tr),
                ],
              ),
            ),
            ListTile(
              onTap: () async {
                Get.back();
                await _pickImage(ImageSource.gallery);
              },
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  const Icon(
                    Icons.photo_camera_back_outlined,
                    color: Color.fromARGB(255, 134, 51, 150),
                  ),
                  Text("Gallery".tr),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    // show the dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

  Future _cropImage() async {
    if (_selectedImage != null) {
      CroppedFile? cropped = await ImageCropper().cropImage(
        sourcePath: _selectedImage!.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        //     [
        //   CropAspectRatioPreset.square,
        //   CropAspectRatioPreset.ratio3x2,
        //   CropAspectRatioPreset.original,
        //   CropAspectRatioPreset.ratio4x3,
        //   CropAspectRatioPreset.ratio16x9
        // ],
        //  uiSettings: [
        uiSettings: [
          AndroidUiSettings(
              toolbarTitle: 'crop'.tr,
              cropGridColor: Colors.black,
              initAspectRatio: CropAspectRatioPreset.original,
              lockAspectRatio: false),
          IOSUiSettings(title: 'crop'.trParams())
        ],
      );

      if (cropped != null) {
        _selectedImage = File(cropped.path);
        profilepicbase64 = await imageToBase64(cropped.path);
        fileext = extension(cropped.path);
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(
        "Profile".tr,
      ),
      bottomNavigationBar: profilepicbase64.isNotEmpty
          ? isButtonLoading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: MLButton(
                    onTap: () async {
                      setState(() {
                        isButtonLoading = true;
                      });
                      await _controller
                          .updatePhoto(
                              fileExtension: fileext,
                              fileName: profilepicbase64)
                          .then((value) {
                        isButtonLoading = false;
                        if (value == true) {
                          setState(() {
                            profilepicbase64 = '';
                          });
                        }
                      });
                    },
                    text: 'uploadPhoto'.tr,
                  ),
                )
          : const SizedBox(),
      drawer: Drawer(
        child: MLDrawer(),
      ),
      body: Obx(() => _controller.isprofileLoading.value ||
              _controller.profileresp.isEmpty
          ? _controller.profileresp.isEmpty
              ? Center(child: Text("Something Went Wrong!!!".tr))
              : const LoadingBox()
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _controller.role != "7"
                        ? Stack(
                            children: [
                              Column(
                                children: [
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  InkWell(
                                    // onTap: () {
                                    //   Get.to(() => FullScreenImage(
                                    //         imageUrl: _controller.profileresp[0]
                                    //                     .profile !=
                                    //                 null
                                    //             ? _controller.profileresp[0]
                                    //                 .profile!.bannerFilePath!
                                    //             : '',
                                    //       ));
                                    // },
                                    child: _controller.profileresp[0].profile!
                                                    .bannerFilePath ==
                                                null ||
                                            _controller.profileresp[0].profile!
                                                .bannerFilePath!.isEmpty
                                        ? Image.network(
                                            "https://www.meerolabs.com/img/home-slide1.jpg",
                                            height: 150,
                                            width: Get.width,
                                            fit: BoxFit.cover,
                                          )
                                        : InkWell(
                                            onTap: () {
                                              Get.to(() => FullScreenImage(
                                                  imageUrl: _controller
                                                      .profileresp[0]
                                                      .profile!
                                                      .bannerFilePath!));
                                            },
                                            child: SafeNetworkImage(
                                              imageUrl: _controller
                                                  .profileresp[0]
                                                  .profile!
                                                  .bannerFilePath!,
                                              height: 150,
                                              width: Get.width,
                                              fit: BoxFit.cover,
                                            )
                                            // Image.network(
                                            // _controller.profileresp[0]
                                            //     .profile!.bannerFilePath!,
                                            //   height: 150,
                                            //   width: Get.width,
                                            //   fit: BoxFit.cover,
                                            //   errorBuilder:
                                            //       (BuildContext context,
                                            //           Object error,
                                            //           StackTrace? stackTrace) {
                                            //     return const Center(
                                            //       child: Icon(
                                            //         Icons.error,
                                            //         color: Colors.red,
                                            //       ),
                                            //     );
                                            //   },
                                            // ),
                                            ),
                                  ),
                                  const SizedBox(
                                    height: 35,
                                  )
                                ],
                              ),
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: CircleAvatar(
                                  radius: 35,
                                  backgroundColor: Colors.white,
                                  // backgroundImage:
                                  child: InkWell(
                                    onTap: () {
                                      Get.to(() => FullScreenImage(
                                            imageUrl: _controller.profileresp[0]
                                                        .profile !=
                                                    null
                                                ? _controller.profileresp[0]
                                                    .profile!.avatar!
                                                : '',
                                          ));
                                    },
                                    child: CircleAvatar(
                                      radius: 25,
                                      backgroundColor: Colors.white,
                                      backgroundImage: NetworkImage(_controller
                                              .profileresp[0].profile!.avatar ??
                                          "") as ImageProvider,
                                      // Image.network(
                                      //   _controller
                                      //       .profileresp[0].profile!.avatar!,
                                      //   fit: BoxFit.fitHeight,
                                      // ),
                                      // backgroundImage: NetworkImage(
                                      //   _controller.profileresp[0].profile!
                                      //           .avatar ??
                                      //       "",
                                      //   // scale: 0
                                      //   // scale: 1,
                                      // ),
                                    ),
                                  ),
                                ),
                              )
                            ],
                          )
                        : Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: InkWell(
                              onTap: () {
                                Get.to(() => FullScreenImage(
                                      imageUrl:
                                          _controller.profileresp[0].profile !=
                                                  null
                                              ? _controller.profileresp[0]
                                                  .profile!.avatar!
                                              : '',
                                    ));
                              },
                              child: Center(
                                child: Stack(
                                  children: [
                                    Align(
                                      alignment: Alignment.center,
                                      child: CircleAvatar(
                                        radius: 35,
                                        backgroundColor: Colors.white,
                                        child: ClipOval(
                                          child: _selectedImage != null
                                              ? Image.file(
                                                  _selectedImage!,
                                                  width: 70,
                                                  height: 70,
                                                  fit: BoxFit.cover,
                                                )
                                              : SafeNetworkImage(
                                                  imageUrl: _controller
                                                          .profileresp[0]
                                                          .profile!
                                                          .avatar ??
                                                      "",
                                                  width: 70,
                                                  height: 70,
                                                  fit: BoxFit.cover,
                                                ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      left: Get.width * 0.1,
                                      right: 0,
                                      bottom: 0,
                                      child: GestureDetector(
                                          onTap: () {
                                            showAlertDialog(context);
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(2),
                                            decoration: BoxDecoration(
                                                color: Colors.white,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                    color: MLColors.blue)),
                                            child: const Icon(
                                              Icons.edit,
                                              color: Colors.black,
                                              size: 20,
                                            ),
                                          )),
                                    )
                                  ],
                                ),
                              ),
                            ),
                          ),

                    rcontainer(
                        "${_controller.profileresp[0].profile!.salutation ?? ""} ${(_controller.profileresp[0].profile!.firstName ?? "")} ${(_controller.profileresp[0].profile!.middleName ?? "").toString()} ${(_controller.profileresp[0].profile!.lastName ?? "")}",
                        fw: FontWeight.bold,
                        bordercolor: Colors.transparent),
                    const SizedBox(
                      height: 10,
                    ),

                    headerCard(),
                    if (_controller.role == "7")
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Flexible(
                                  flex: 2,
                                  fit: FlexFit.tight,
                                  child: SizedBox(
                                    height: 40,
                                    child: TextFormField(
                                        controller: _editingController,
                                        decoration: InputDecoration(
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    vertical: 5,
                                                    horizontal: 10),
                                            hintText: "FPO Code".tr,
                                            enabledBorder:
                                                blueOutlineinputborder(),
                                            focusedBorder:
                                                blueOutlineinputborder(),
                                            border: blueOutlineinputborder())),
                                  )),
                              const SizedBox(
                                width: 10,
                              ),
                              Flexible(
                                  flex: 1,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8.0),
                                    child: MLButton(
                                      onTap: () {
                                        if (_editingController.text
                                            .trim()
                                            .isNotEmpty) {
                                          DashboardServices()
                                              .sendRequestToFPO(
                                                  _editingController.text)
                                              .then((value) {
                                            if (value == "success") {
                                              _editingController.clear();
                                            }
                                          });
                                        } else {
                                          DialogUtils.getwarningsnack(
                                              "Enter FPO Code".tr);
                                        }
                                      },
                                      text: "Send".tr,
                                    ),
                                  ))
                            ]),
                      ),

                    if (_controller
                        .profileresp[0].profile!.mappedFpo!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(0),
                          itemCount: _controller
                              .profileresp[0].profile!.mappedFpo!.length,
                          itemBuilder: (context, i) {
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_controller.profileresp[0].profile!
                                    .mappedFpo![i].companyName!.isNotEmpty)
                                  textandcontainerinrow(
                                      'FPO'.tr,
                                      _controller.profileresp[0].profile!
                                              .mappedFpo![i].companyName ??
                                          ""),
                                if (_controller.profileresp[0].profile!
                                    .mappedFpo![i].companyName!.isNotEmpty)
                                  const Divider()
                              ],
                            );
                          },
                        ),
                      ),

                    /// This is for Farmer Profile
                    Container(
                        margin: const EdgeInsets.only(top: 0, bottom: 10),
                        padding: const EdgeInsets.all(10),
                        child: ListView(
                          padding: const EdgeInsets.all(0),
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children:
                              ListTile.divideTiles(context: context, tiles: [
                            textandcontainerinrow("Aadhaar No. : ".tr,
                                _controller.profileresp[0].profile!.aadharNo),
                            textandcontainerinrow(
                                "DOB : ".tr,
                                _controller
                                    .profileresp[0].profile!.birthDateLang),
                            textandcontainerinrow("Gender : ".tr,
                                _controller.profileresp[0].profile!.gender),
                            textandcontainerinrow(
                                "Total Acerage".tr,
                                _controller
                                    .profileresp[0].profile!.totalAcreage),

                            /// This is for FPO Profile
                            textandcontainerinrow("CIN No. : ".tr,
                                _controller.profileresp[0].profile!.cinNo),
                            textandcontainerinrow(
                                "Est. Date : ".tr,
                                _controller.profileresp[0].profile!
                                    .establishmentDateLang),
                            textandcontainerinrow("GST No : ".tr,
                                _controller.profileresp[0].profile!.gstin),
                            textandcontainerinrow("PAN No : ".tr,
                                _controller.profileresp[0].profile!.pan),
                            textandcontainerinrow("Bank Account : ".tr,
                                _controller.profileresp[0].profile!.bankName),
                            textandcontainerinrow(
                                "Account Holder's Name : ".tr,
                                _controller
                                    .profileresp[0].profile!.accountHolderName),
                            textandcontainerinrow("Account No : ".tr,
                                _controller.profileresp[0].profile!.accountNo),
                            textandcontainerinrow("IFSC Code : ".tr,
                                _controller.profileresp[0].profile!.ifscCode),
                            textandcontainerinrow("Branch Name : ".tr,
                                _controller.profileresp[0].profile!.branchName),
                          ]).toList(),
                        )),
                    const SizedBox(
                      height: 20,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        if (_controller
                                .profileresp[0].profile!.idProofFilePath !=
                            null)
                          Column(
                            children: [
                              CachedNetworkImage(
                                  filepath: _controller
                                      .profileresp[0].profile!.idProofFilePath),
                              Text("ID Proof".tr)
                            ],
                          ),
                        if (_controller.profileresp[0].profile!.rcFilePath !=
                            null)
                          Column(
                            children: [
                              CachedNetworkImage(
                                  filepath: _controller
                                      .profileresp[0].profile!.rcFilePath),
                              Text("Registration Certificate".tr)
                            ],
                          ),
                      ],
                    ),
                    if (_controller.role == "7")
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                  shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.all(
                                          Radius.circular(10))),
                                  side: const BorderSide(color: knewTextColor),
                                  foregroundColor: knewTextColor),
                              onPressed: () async {
                                openBottomSheet(_controller
                                    .profileresp[0].profile!.brandingFilePath);
                              },
                              icon: const Icon(
                                CupertinoIcons.photo,
                              ),
                              label: Text(
                                "branding".tr,
                              )),
                          // OutlinedButton.icon(
                          //     style: OutlinedButton.styleFrom(
                          //         side: const BorderSide(color: knewTextColor),
                          //         foregroundColor: knewTextColor),
                          //     onPressed: () async {
                          //       Get.to(() => const ViewReports(),
                          //           binding: FarmerBinding());
                          //     },
                          //     icon: const Icon(
                          //       CupertinoIcons.doc_chart,
                          //     ),
                          //     label: Text(
                          //       "report".tr,
                          //     )),
                        ],
                      ),
                    const SizedBox(
                      height: 20,
                    ),
                    if (_controller.role == "7")
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          ListTileButtonWidget(
                            title: "report".tr,
                            subtitle: "reportsubtitle".tr,
                            ontap: () {
                              Get.to(() => const ViewReports(),
                                  binding: FarmerBinding());
                            },
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          ListTileButtonWidget(
                            title: "farmassets".tr,
                            subtitle: "farmassetssubtitle".tr,
                            ontap: () {
                              Get.to(() => const FarmAssetsIndexPage());
                            },
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          ListTileButtonWidget(
                            title: "additionalinfo".tr,
                            subtitle: "additionalinfosubtitile".tr,
                            ontap: () {
                              Get.to(() => const AdditionalInfoIndexPage());
                            },
                          ),
                        ],
                      ),
                    const SizedBox(
                      height: 40,
                    ),
                  ],
                ),
              ),
            )),
    );
  }

  Widget textandcontainerinrow(text, text2) {
    if (text2 != null && text2.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '$text ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                    flex: 3,
                    child: text != null && text2 == ''
                        ? const Text(': ')
                        : Text(': ${text2 ?? ''}'))
              ],
            ),
          ],
        ),
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  Container headerCard() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: const BorderRadius.all(Radius.circular(12))),
      child: Column(
        children: [
          Text(
            "${_controller.profileresp[0].profile!.title ?? ""} ${_controller.profileresp[0].profile!.shortName != null ? "(${_controller.profileresp[0].profile!.shortName})" : ""}",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          hcontainer("${_controller.profileresp[0].profile!.mobile ?? ''} ",
              bordercolor: Colors.transparent, icon: Icons.call, height: 40),
          const SizedBox(
            height: 10,
          ),
          hcontainer(
              "${_controller.profileresp[0].profile!.emailId == null || _controller.profileresp[0].profile!.emailId!.isEmpty ? '' : _controller.profileresp[0].profile!.emailId} ",
              bordercolor: Colors.transparent,
              icon: Icons.email_outlined,
              height: 40),
          const SizedBox(
            height: 10,
          ),
          hcontainer(
              _controller.profileresp[0].profile!.address!
                  .replaceAll(r'\n', ' '),
              // height: 70,
              // width: 200,
              icon: Icons.location_on_outlined,
              bordercolor: Colors.transparent),
        ],
      ),
    );
  }

  ListView farmBlock() {
    return ListView.builder(
      // physics: const NeverScrollableScrollPhysics(),
      itemCount: _controller.profileresp[0].profile!.farmblocks!.length,
      itemBuilder: (context, index) {
        var snap = _controller.profileresp[0].profile!.farmblocks![index];
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              const SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Farm Block Extension : ".tr,
                  ),
                  Flexible(
                      child: rcontainer(snap.farmBlockExtension!,
                          width: Get.width * 0.5))
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Farm Block SoilType :".tr),
                  Flexible(
                      child: rcontainer(snap.farmBlockSoilType!,
                          width: Get.width * 0.5))
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Acreage :".tr),
                  Flexible(
                      child: rcontainer(snap.acreage!, width: Get.width * 0.5))
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Dripper Spacing :".tr),
                  Flexible(
                      child: rcontainer(snap.dripperSpacing!,
                          width: Get.width * 0.5))
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Address :".tr),
                  rcontainer(snap.address!.replaceAll(r'\n', '\n'),
                      height: 100, width: Get.width * 0.5
                      // maxLines: 4,
                      ),
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              croppingPattern(snap)
            ],
          ),
        );
      },
    );
  }

  ListView croppingPattern(Farmblock snap) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: snap.croppingPattern!.length,
      itemBuilder: (context, i) {
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Crop Name :".tr),
                Flexible(
                  child: rcontainer(snap.croppingPattern![i].cropName!,
                      width: Get.width * 0.5),
                ),
              ],
            ),
            const SizedBox(
              height: 10,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Crop Variety :".tr),
                Flexible(
                  child: rcontainer(snap.croppingPattern![i].cropVarietyName!,
                      width: Get.width * 0.5),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget rcontainer(
    String text, {
    double height = 50,
    var width,
    var fw = FontWeight.bold,
    var bordercolor = Colors.blue,
    var icon,
  }) {
    return SizedBox(
        height: height,
        width: width ?? Get.width * 0.9,
        child: Center(
            child: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: Text(
            text,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontWeight: fw),
          ),
        )));
  }

  Widget hcontainer(
    String text, {
    double? height,
    var width,
    var fw = FontWeight.bold,
    var bordercolor = Colors.blue,
    var icon,
  }) {
    return Container(
        height: height,
        width: width ?? Get.width * 0.9,
        decoration: BoxDecoration(
            // color: Colors.green[50],

            border: Border.all(
              color: bordercolor,
            ),
            borderRadius: const BorderRadius.all(Radius.circular(10))),
        child: Center(
            child: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Icon(icon),
              const SizedBox(
                width: 10,
              ),
              Expanded(
                child: Text(
                  text,
                  // overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: fw),
                ),
              ),
            ],
          ),
        )));
  }

  File? imageFile;
  void openBottomSheet(url) {
    var isUploading = false.obs;
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  const SizedBox(
                    height: 10,
                  ),
                  ImagePickerWidget(
                    title: "brandingImage".tr,
                    isNetworkImage: true,
                    networkImgUrl: url,
                    image: imageFile,
                    onImagePicked: (File? img) async {
                      isUploading(true);
                      imageFile = img;
                      await FarmerServices().uploadFarmerBranding(
                          await imageToBase64(imageFile!.path),
                          ext.extension(imageFile!.path));
                      isUploading(false);
                    },
                  ),
                  const SizedBox(height: 16),
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.center,
                  //   children: <Widget>[
                  //     ElevatedButton(
                  //       style: ElevatedButton.styleFrom(
                  //           backgroundColor: MLColors.blue,
                  //           shape: const RoundedRectangleBorder(
                  //               borderRadius:
                  //                   BorderRadius.all(Radius.circular(10)))),
                  //       onPressed: () {
                  //         Get.back();
                  //       },
                  //       child: Text(
                  //         'Back'.tr,
                  //         style: const TextStyle(color: Colors.white),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            Obx(() => Visibility(
                visible: isUploading.value,
                child:
                    const SizedBox(height: 200, child: LoadingBackgroungBox())))
          ],
        );
      },
    );
  }
}
