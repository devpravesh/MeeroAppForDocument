import 'dart:developer';

import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/Farmer/packaging/controller.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';

import '../../../utils/Widget/dialog_utils.dart';

class BigStickerMapping extends StatefulWidget {
  final pkgId;
  const BigStickerMapping({required this.pkgId, super.key});

  @override
  State<BigStickerMapping> createState() => _BigStickerMappingState();
}

class _BigStickerMappingState extends State<BigStickerMapping> {
  ScrollController? hideButtonController;
  final RxBool _isVisible = true.obs;
  final _controller = Get.find<FarmerPackagingController>();
  var pkgId;
  @override
  void initState() {
    pkgId = widget.pkgId;
    _controller.getBigStickerList(widget.pkgId);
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
  Widget build(BuildContext context) {
    // print();
    return Scaffold(
        appBar: customAppBar('BigSticker'.tr),
        floatingActionButton: Obx(
          () => Visibility(
            visible: _isVisible.value,
            child: FloatingActionButton(
              onPressed: () {
                showCustomDialogue().then((value) {
                  _controller.getBigStickerList(pkgId);
                });
              },
              backgroundColor: MLColors.newAppBarColor,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            ),
          ),
        ),
        body: Obx(
          () => _controller.ispkgdetailLoading.value
              ? const LoadingBox()
              : _controller.bigStickerList['stickerings'].isEmpty
                  ? Center(
                      child: Text("BigStickerNotFound".tr),
                    )
                  : Container(
                      padding: const EdgeInsets.all(10),
                      height: Get.height,
                      width: Get.width,
                      child: Column(
                        children: [
                          Container(
                            color: Colors.green,
                            child: Row(
                              children: [
                                Expanded(
                                    flex: 1,
                                    child: Label(
                                      textAlign: TextAlign.center,
                                      label: 'No.'.tr,
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    )),
                                Expanded(
                                    flex: 2,
                                    child: Label(
                                      textAlign: TextAlign.center,
                                      label: 'From SR No.'.tr,
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    )),
                                Expanded(
                                    flex: 2,
                                    child: Label(
                                      textAlign: TextAlign.center,
                                      label: 'To SR No.'.tr,
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    )),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                border: Border(
                                  left: BorderSide(color: Colors.grey),
                                  right: BorderSide(color: Colors.grey),
                                  bottom: BorderSide(color: Colors.grey),
                                ),
                              ),
                              child: ListView.separated(
                                  shrinkWrap: true,
                                  itemBuilder: (context, index) {
                                    return Row(
                                      children: [
                                        Expanded(
                                            flex: 1,
                                            child: Label(
                                              label: (index + 1).toString(),
                                              fontSize: 14,
                                              textAlign: TextAlign.center,
                                            )),
                                        Expanded(
                                            flex: 2,
                                            child: Label(
                                              label: _controller
                                                  .strTobase64fordetail(
                                                      _controller.bigStickerList[
                                                                  'stickerings']
                                                              [index]
                                                          ['encFromSrNo'])
                                                  .toString(),
                                              fontSize: 14,
                                              textAlign: TextAlign.center,
                                            )),
                                        Expanded(
                                            flex: 2,
                                            child: Label(
                                              label: _controller
                                                  .strTobase64fordetail(
                                                      _controller.bigStickerList[
                                                              'stickerings']
                                                          [index]['encToSrNo'])
                                                  .toString(),
                                              fontSize: 14,
                                              textAlign: TextAlign.center,
                                            )),
                                      ],
                                    );
                                  },
                                  separatorBuilder: ((context, index) =>
                                      const Divider()),
                                  itemCount: _controller
                                      .bigStickerList['stickerings'].length),
                            ),
                          )
                        ],
                      ),
                    ),
        ));
  }

//Add Packaging Dialogue
  Future showCustomDialogue() {
    _controller.fromscansrnoencodedvalue.clear();
    _controller.toscansrnoencodedvalue.clear();
    var key = GlobalKey<FormState>();
    return showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
              child: Form(
            key: key,
            child: Container(
                height: Get.height * 0.4,
                decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(15))),
                padding: const EdgeInsets.all(10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Label(
                      label: Get.locale?.languageCode == "en"
                          ? "${"Add".tr} ${'BigSticker'.tr}"
                          : "${'BigSticker'.tr} ${"Add".tr}",
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: MLColors.blue,
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    SingleChildScrollView(
                      child: SizedBox(
                        height: Get.height * 0.2,
                        width: Get.width,
                        child: Column(
                          children: [
                            Expanded(
                              child: TextFormField(
                                readOnly: true,
                                validator: (value) {
                                  if (value == null ||
                                      _controller.fromscansrnoencodedvalue.text
                                          .isEmpty) {
                                    return "${"Please".tr} ${"Scan QR".tr}";
                                  } else {
                                    return null;
                                  }
                                },
                                controller:
                                    _controller.fromscansrnoencodedvalue,
                                // :
                                // initialValue:
                                //     _controller.fromscansrnoencodedvalue.text,
                                // initialValue: "start",
                                onTap: () {
                                  _controller.openmodal(context, false);
                                },
                                decoration: InputDecoration(

                                    // enabled: false,
                                    prefixIcon:
                                        const Icon(Icons.qr_code_2_outlined),
                                    labelText: "From SR No.".tr,
                                    hintText: "Scan QR".tr,
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                    border: blueOutlineinputborder(),
                                    focusedErrorBorder:
                                        blueOutlineinputborder(),
                                    errorBorder: blueOutlineinputborder(),
                                    enabledBorder: blueOutlineinputborder(),
                                    focusedBorder: blueOutlineinputborder(),
                                    alignLabelWithHint: true),
                              ),
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            Expanded(
                              child: TextFormField(
                                readOnly: true,
                                validator: (value) {
                                  if (value == null ||
                                      _controller.toscansrnoencodedvalue.text
                                          .isEmpty) {
                                    return "${"Please".tr} ${"Scan QR".tr}";
                                  } else {
                                    return null;
                                  }
                                },
                                controller: _controller.toscansrnoencodedvalue,
                                onTap: () {
                                  _controller.openmodal(context, true);
                                },
                                decoration: InputDecoration(
                                    // enabled: false,
                                    prefixIcon:
                                        const Icon(Icons.qr_code_2_outlined),
                                    labelText: "To SR No.".tr,
                                    hintText: "Scan QR".tr,
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                    border: blueOutlineinputborder(),
                                    disabledBorder: blueOutlineinputborder(),
                                    focusedErrorBorder:
                                        blueOutlineinputborder(),
                                    errorBorder: blueOutlineinputborder(),
                                    enabledBorder: blueOutlineinputborder(),
                                    focusedBorder: blueOutlineinputborder(),
                                    alignLabelWithHint: true),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    MLButton(
                      onTap: () async {
                        if (key.currentState!.validate()) {
                          await _controller
                              .addBigSticker(
                                  id: widget.pkgId,
                                  decodedTosrNo: _controller
                                      .toscansrnodecodedvalue
                                      .toString(),
                                  decodedfromSrNo: _controller
                                      .fromscansrnodecodedvalue
                                      .toString())
                              .then((value) {
                            Get.back();
                            if (value['status'] == "success") {
                              DialogUtils.getsuccesssnack(
                                  value['msg'].toString());
                            } else if (value['status'] == "error") {
                              DialogUtils.getwarningsnack(
                                  value['msg'].toString());
                            } else {
                              DialogUtils.getwarningsnack(value);
                            }
                          });
                          // Get.back();
                        }
                      },
                      text: 'Continue'.tr,
                    )
                  ],
                )),
          ));
        });
  }
}
