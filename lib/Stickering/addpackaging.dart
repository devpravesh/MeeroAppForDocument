import 'package:meerolink/Stickering/controller/controller.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../utils/colors.dart';
import 'Widgets/scan_qr_based_on_count.dart';

class AddPackaging extends StatefulWidget {
  const AddPackaging({super.key});

  @override
  State<AddPackaging> createState() => _AddPackagingState();
}

class _AddPackagingState extends State<AddPackaging> {
  var dropDownButtonStyle = const InputDecoration(
      fillColor: Colors.white,
      filled: true,
      suffixIconConstraints: BoxConstraints(),
      contentPadding: EdgeInsets.only(left: 5, top: 15, bottom: 15, right: 5),
      focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: MLColors.newAppBarColor)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: MLColors.newAppBarColor)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: MLColors.newAppBarColor)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: MLColors.newAppBarColor)));
  TextEditingController packagingdate = TextEditingController();
  TextEditingController expirydate = TextEditingController();
  TextEditingController batchOrSlotNoController = TextEditingController();

  var selectedFarmerIndex = [].obs;
  var selectedcrops = [].obs;
  final StickeringController _controller = Get.find<StickeringController>();
  var cropId;
  var selectedcropvariery;
  var selectedcropvarieryid;
  var selectedpackhouseid;
  var formatedpackagingdateforapi;
  var formatedExpirydateforapi;
  var selectedfieldindex = 0.obs;

  final formGlobalKey = GlobalKey<FormState>();

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.mainQRCodeController.clear();
      // _controller.stopScan();
      _controller.totalsubmeeTags.clear();
      _controller.subQRCountController.clear();
      _controller.fromscansrnoencodedvalue.clear();
      _controller.toscansrnoencodedvalue.clear();
    });
    super.dispose();
  }

  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  String qrData = "";
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
            centerTitle: true,
            backgroundColor: MSColors.msg,
            iconTheme: const IconThemeData(color: Colors.white),
            elevation: 0,
            title: Text("Add Stickering".tr,
                style: const TextStyle(color: Colors.white))),
        body: Obx(
          () => _controller.farmerCropAndPackhouseResponse[0].farmers.isEmpty
              ? Center(
                  child: Text(
                      "Basic Data Not Available So You cannot Add Stickering"
                          .tr),
                )
              : Form(
                  key: formGlobalKey,
                  child: SingleChildScrollView(
                      child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 15, vertical: 15),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          DropdownButtonHideUnderline(
                            child: DropdownButtonFormField(
                              validator: (value) {
                                if (value == null) {
                                  return "Select Crop".tr;
                                } else {
                                  return null;
                                }
                              },
                              decoration: InputDecoration(
                                  label: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [Text("Crop".tr), redstar],
                                  ),
                                  hintText: "Select Crop".tr,
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                  prefixIcon: const Icon(Icons.grass_sharp),
                                  border: blueOutlineinputborder(),
                                  focusedErrorBorder: blueOutlineinputborder(),
                                  errorBorder: blueOutlineinputborder(),
                                  enabledBorder: blueOutlineinputborder(),
                                  focusedBorder: blueOutlineinputborder(),
                                  alignLabelWithHint: true),
                              // value: selectedcrop,
                              items: _controller
                                  .farmerCropAndPackhouseResponse[0].crops
                                  .map((map) {
                                return DropdownMenuItem(
                                  value: map,
                                  child: Text(map.cropName.toString()),
                                );
                              }).toList(),
                              onChanged: (newValue) {
                                selectedcropvariery = null;
                                cropId = newValue!.cropId;
                                selectedcrops.value = newValue.cropvariety;
                              },
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          SizedBox(
                            // height: 60,
                            child: DropdownButtonHideUnderline(
                              child: DropdownButtonFormField(
                                validator: (value) {
                                  if (value == null) {
                                    return "Select Crop Variety".tr;
                                  } else {
                                    return null;
                                  }
                                },
                                decoration: InputDecoration(
                                    hintText: "Select Crop Variety".tr,
                                    prefixIcon: const Icon(Icons.spa_outlined),
                                    label: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text("Crop Variety".tr),
                                        redstar
                                      ],
                                    ),
                                    border: blueOutlineinputborder(),
                                    focusedErrorBorder:
                                        blueOutlineinputborder(),
                                    errorBorder: blueOutlineinputborder(),
                                    enabledBorder: blueOutlineinputborder(),
                                    focusedBorder: blueOutlineinputborder(),
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                    alignLabelWithHint: true),
                                value: selectedcropvariery,
                                items: selectedcrops
                                    .map<DropdownMenuItem>((items) {
                                  return DropdownMenuItem(
                                    value: items.cropVarietyId,
                                    child:
                                        Text(items.cropVarietyName.toString()),
                                  );
                                }).toList(),
                                onChanged: (newValue) {
                                  setState(() {
                                    selectedcropvarieryid = newValue;
                                    selectedcropvariery = newValue;
                                  });
                                },
                                style: const TextStyle(color: Colors.black),
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          DropdownButtonHideUnderline(
                            child: DropdownButtonFormField(
                              validator: (value) {
                                if (value == null) {
                                  return "Select Packhouse".tr;
                                } else {
                                  return null;
                                }
                              },
                              decoration: InputDecoration(
                                  // contentPadding: EdgeInsets.all(0),
                                  prefixIcon:
                                      const Icon(Icons.warehouse_outlined),
                                  label: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          "Packhouse".tr,
                                        ),
                                        redstar
                                      ]),
                                  border: blueOutlineinputborder(),
                                  focusedErrorBorder: blueOutlineinputborder(),
                                  errorBorder: blueOutlineinputborder(),
                                  enabledBorder: blueOutlineinputborder(),
                                  focusedBorder: blueOutlineinputborder(),
                                  hintText: "Select Packhouse".tr,
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                  alignLabelWithHint: true),
                              value: selectedpackhouseid,
                              items: _controller
                                  .farmerCropAndPackhouseResponse[0].packhouses
                                  .map((map) {
                                return DropdownMenuItem(
                                  value: map.packhouseId,
                                  child: SizedBox(
                                    width: Get.width * 0.6,
                                    child: Text(
                                      map.packhouseName.toString(),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (newValue) {
                                selectedpackhouseid = newValue;
                              },
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            controller: packagingdate,
                            validator: (value) {
                              if (packagingdate.text == '') {
                                return "Select Date".tr;
                              } else {
                                return null;
                              }
                            },
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(2023),
                                lastDate: DateTime(2100),
                              );

                              if (pickedDate != null) {
                                print(
                                    pickedDate); //pickedDate output format => 2021-03-10 00:00:00.000
                                String formattedDate = DateFormat('dd-MMM-yyyy')
                                    .format(pickedDate);
                                String formattedDateforapi =
                                    DateFormat('yyyy-MM-dd').format(pickedDate);
                                print(formattedDateforapi);
                                formatedpackagingdateforapi =
                                    formattedDateforapi;
                                //formatted date output using intl package =>  2021-03-16
                                packagingdate.text = formattedDate;
                              }
                            },
                            readOnly: true,
                            decoration: InputDecoration(
                                // enabled: false,
                                prefixIcon:
                                    const Icon(Icons.date_range_outlined),
                                label: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        "Package Date".tr,
                                      ),
                                      redstar
                                    ]),
                                hintText: "Select Date".tr,
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                                border: blueOutlineinputborder(),
                                focusedErrorBorder: blueOutlineinputborder(),
                                errorBorder: blueOutlineinputborder(),
                                enabledBorder: blueOutlineinputborder(),
                                focusedBorder: blueOutlineinputborder(),
                                alignLabelWithHint: true),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            controller: batchOrSlotNoController,
                            maxLength: 15,
                            decoration: InputDecoration(
                                counterText: "",
                                hoverColor: Colors.red,
                                prefixIcon:
                                    const Icon(Icons.confirmation_num_outlined),
                                labelText: "Batch/Slot No.".tr,
                                border: blueOutlineinputborder(),
                                focusedErrorBorder: blueOutlineinputborder(),
                                errorBorder: blueOutlineinputborder(),
                                enabledBorder: blueOutlineinputborder(),
                                focusedBorder: blueOutlineinputborder(),
                                hintText:
                                    "${"Enter".tr} ${"Batch/Slot No.".tr}",
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                                alignLabelWithHint: true),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            controller: expirydate,
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now()
                                      .add(const Duration(days: 1)),
                                  firstDate: DateTime.now()
                                      .add(const Duration(days: 1)),
                                  //DateTime.now() - not to allow to choose before today.
                                  lastDate: DateTime(2040));

                              if (pickedDate != null) {
                                //pickedDate output format => 2021-03-10 00:00:00.000
                                String formattedDate = DateFormat('dd-MMM-yyyy')
                                    .format(pickedDate);
                                String formattedDateforapi =
                                    DateFormat('yyyy-MM-dd').format(pickedDate);
                                // print(formattedDateforapi);
                                formatedExpirydateforapi = formattedDateforapi;
                                //formatted date output using intl package =>  2021-03-16
                                expirydate.text = formattedDate;
                              }
                            },
                            readOnly: true,
                            decoration: InputDecoration(
                                // enabled: false,
                                prefixIcon:
                                    const Icon(Icons.date_range_outlined),
                                labelText: "ExpiryDate".tr,
                                hintText: "Select Date".tr,
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                                border: blueOutlineinputborder(),
                                focusedErrorBorder: blueOutlineinputborder(),
                                errorBorder: blueOutlineinputborder(),
                                enabledBorder: blueOutlineinputborder(),
                                focusedBorder: blueOutlineinputborder(),
                                alignLabelWithHint: true),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            readOnly: true,
                            validator: (value) {
                              if (value == null ||
                                  _controller
                                      .mainQRCodeController.text.isEmpty) {
                                return "Scan Qr".tr;
                              } else {
                                return null;
                              }
                            },
                            controller: _controller.mainQRCodeController,
                            onTap: () async {
                              _controller.scanMainQRcode(context).then((value) {
                                setState(() {});
                              });
                            },
                            decoration: InputDecoration(

                                // enabled: false,
                                prefixIcon:
                                    const Icon(Icons.qr_code_2_outlined),
                                label: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        "BoxmeeTAG".tr,
                                      ),
                                      redstar
                                    ]),
                                hintText: "Scan Qr".tr,
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                                border: blueOutlineinputborder(),
                                focusedErrorBorder: blueOutlineinputborder(),
                                errorBorder: blueOutlineinputborder(),
                                enabledBorder: blueOutlineinputborder(),
                                focusedBorder: blueOutlineinputborder(),
                                alignLabelWithHint: true),
                          ),
                          if (_controller.mainQRCodeController.text.isNotEmpty)
                            const SizedBox(
                              height: 20,
                            ),
                          if (_controller.mainQRCodeController.text.isNotEmpty)
                            TextFormField(
                              onChanged: (value) {
                                setState(() {});
                              },
                              keyboardType: TextInputType.number,
                              maxLength: 10,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9]')),
                              ],
                              controller: _controller.subQRCountController,
                              validator: (value) {
                                if (value == null ||
                                    _controller
                                        .subQRCountController.text.isEmpty) {
                                  return "PleaseAddmeeTAGcounts".tr;
                                } else {
                                  return null;
                                }
                              },
                              decoration: InputDecoration(

                                  // enabled: false,
                                  counterText: "",
                                  prefixIcon:
                                      const Icon(Icons.qr_code_2_outlined),
                                  label: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          "SubmeeTAGcount".tr,
                                        ),
                                        redstar
                                      ]),
                                  hintText:
                                      "${"Enter".tr} ${"SubmeeTAGcount".tr}",
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                  border: blueOutlineinputborder(),
                                  focusedErrorBorder: blueOutlineinputborder(),
                                  errorBorder: blueOutlineinputborder(),
                                  enabledBorder: blueOutlineinputborder(),
                                  focusedBorder: blueOutlineinputborder(),
                                  alignLabelWithHint: true),
                            ),
                          if (_controller.mainQRCodeController.text.isNotEmpty)
                            radioOfsequenceAndRandom(),
                          const SizedBox(
                            height: 20,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: FilledButton.tonal(
                                    style: FilledButton.styleFrom(
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(15)),
                                        backgroundColor: MSColors.msg),
                                    onPressed: () {
                                      // print("submit pressed");
                                      if (formGlobalKey.currentState!
                                          .validate()) {
                                        formGlobalKey.currentState!.save();
                                        // print("validate");

                                        // _controller.addstickering(
                                        //     cropid: cropId,
                                        //     packhouseid: selectedpackhouseid,
                                        //     cropvarietyid:
                                        //         selectedcropvarieryid,
                                        //     decfromsrno: _controller
                                        //         .fromscansrnodecodedvalue,
                                        //     dectosrno: _controller
                                        //         .toscansrnodecodedvalue,
                                        //     packagingdate: formateddateforapi,
                                        //     batchOrSlotNo:
                                        //         batchOrSlotNoController.text,
                                        //     expiryDate: expirydate.text);
                                        if (selectedOption == 'Sequence') {
                                          if (_controller.toscansrnoencodedvalue
                                                  .text.isEmpty &&
                                              _controller
                                                  .fromscansrnoencodedvalue
                                                  .text
                                                  .isEmpty) {
                                            Fluttertoast.showToast(
                                                gravity: ToastGravity.SNACKBAR,
                                                msg:
                                                    "Please Scan Both Sr. No. QR"
                                                        .tr);
                                          } else if (_controller
                                              .fromscansrnoencodedvalue
                                              .text
                                              .isEmpty) {
                                            Fluttertoast.showToast(
                                                gravity: ToastGravity.SNACKBAR,
                                                msg:
                                                    "Please Scan From Sr. No. QR"
                                                        .tr);
                                          } else if (_controller
                                              .toscansrnoencodedvalue
                                              .text
                                              .isEmpty) {
                                            Fluttertoast.showToast(
                                                gravity: ToastGravity.SNACKBAR,
                                                msg: "Please Scan To Sr. No. QR"
                                                    .tr);
                                          } else {
                                            _controller.addPackagingOfcategory(
                                                decodedFromSrNo: _controller
                                                    .strTobase64fordetail(_controller
                                                        .mainQRCodeController
                                                        .text),
                                                decodedToSrNo: _controller
                                                    .mainQRCodeController.text,
                                                cropId: cropId.toString(),
                                                cropVarietyId: selectedcropvarieryid
                                                    .toString(),
                                                packagingDate:
                                                    formatedpackagingdateforapi,
                                                packhouseId: selectedpackhouseid
                                                    .toString(),
                                                batchLotNo: batchOrSlotNoController
                                                    .text,
                                                expiryDate:
                                                    formatedExpirydateforapi,
                                                subQRCount: _controller
                                                    .subQRCountController.text,
                                                subOption:
                                                    selectedOption == 'Sequence'
                                                        ? SubOption.Sequence
                                                        : SubOption.Random,
                                                decodedFromSrNoSub: _controller
                                                    .fromscansrnodecodedvalue
                                                    .toString(),
                                                decodedToSrNoSub:
                                                    _controller.toscansrnodecodedvalue.toString(),
                                                decodedSubStr: _controller.getAlldecodedvalueInString());
                                          }
                                        } else if (_controller
                                                .totalsubmeeTags.length !=
                                            int.tryParse(_controller
                                                .subQRCountController.text)) {
                                          Fluttertoast.showToast(
                                              gravity: ToastGravity.SNACKBAR,
                                              msg:
                                                  "PleaseScanAllsubmeeTAGs".tr);
                                        } else {
                                          _controller.addPackagingOfcategory(
                                              decodedFromSrNo: _controller
                                                  .strTobase64fordetail(_controller
                                                      .mainQRCodeController
                                                      .text),
                                              decodedToSrNo: _controller
                                                  .mainQRCodeController.text,
                                              cropId: cropId.toString(),
                                              cropVarietyId: selectedcropvarieryid
                                                  .toString(),
                                              packagingDate:
                                                  formatedpackagingdateforapi,
                                              packhouseId: selectedpackhouseid
                                                  .toString(),
                                              batchLotNo:
                                                  batchOrSlotNoController.text,
                                              expiryDate:
                                                  formatedExpirydateforapi,
                                              subQRCount: _controller
                                                  .subQRCountController.text,
                                              subOption: selectedOption == 'Sequence'
                                                  ? SubOption.Sequence
                                                  : SubOption.Random,
                                              decodedFromSrNoSub: _controller
                                                  .fromscansrnodecodedvalue
                                                  .toString(),
                                              decodedToSrNoSub: _controller
                                                  .toscansrnodecodedvalue
                                                  .toString(),
                                              decodedSubStr: _controller.getAlldecodedvalueInString());
                                        }
                                      }
                                    },
                                    child: SizedBox(
                                      width: 200,
                                      height: 50,
                                      child: Center(
                                        child: Text(
                                          "Submit".tr.toUpperCase(),
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 15.0),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        ]),
                  )),
                ),
        ));
  }

  String selectedOption = 'Sequence';
  Widget radioOfsequenceAndRandom() {
    return Column(
      children: [
        const SizedBox(
          height: 20,
        ),
        Row(
          children: [
            Flexible(
              child: RadioListTile<String>(
                contentPadding: const EdgeInsets.all(0),
                activeColor: knewTextColor,
                title: Text('Sequence'.tr),
                value: 'Sequence',
                groupValue: selectedOption,
                onChanged: (value) {
                  setState(() {
                    selectedOption = value!;
                  });
                  _controller.totalsubmeeTags.clear();
                },
              ),
            ),
            Flexible(
              child: RadioListTile<String>(
                contentPadding: const EdgeInsets.all(0),
                activeColor: knewTextColor,
                title: Text('Random'.tr),
                value: 'Random',
                groupValue: selectedOption,
                onChanged: (value) {
                  setState(() {
                    selectedOption = value!;
                    _controller.fromscansrnoencodedvalue.clear();
                    _controller.toscansrnoencodedvalue.clear();
                  });
                },
              ),
            ),
          ],
        ),
        const SizedBox(
          height: 20,
        ),
        selectedOption == 'Sequence'
            ? sequenceselected()
            : Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_controller.totalsubmeeTags.length ==
                          int.tryParse(_controller.subQRCountController.text))
                        const Icon(
                          Icons.check,
                          color: Colors.green,
                        ),
                      Text(
                          "${"meeTAGScannedCount".tr}: ${_controller.totalsubmeeTags.length} / ${_controller.subQRCountController.text.isNotEmpty ? _controller.subQRCountController.text : "0"}"),
                      const SizedBox(
                        width: 10,
                      ),
                      if (_controller.totalsubmeeTags.isNotEmpty)
                        OutlinedButton(
                            onPressed: () {
                              _controller.totalsubmeeTags.clear();
                            },
                            child: Text("Clear".tr))
                    ],
                  ),
                  if (_controller.totalsubmeeTags.length !=
                      int.tryParse(_controller.subQRCountController.text))
                    TextButton.icon(
                        style: TextButton.styleFrom(
                            foregroundColor: knewTextColor),
                        icon: const Icon(Icons.qr_code),
                        label: Text("Scan Qr".tr),
                        onPressed:
                            _controller.subQRCountController.text.isNotEmpty
                                ? () {
                                    Get.to(() => ScanQRBasedOnCount(
                                          scanCount: int.tryParse(_controller
                                              .subQRCountController.text)!,
                                        ));
                                  }
                                : null),
                ],
              )
      ],
    );
  }

  Widget sequenceselected() {
    return Column(
      children: [
        TextFormField(
          readOnly: true,
          validator: (value) {
            if (value == null ||
                _controller.fromscansrnoencodedvalue.text.isEmpty) {
              return "Scan Qr".tr;
            } else {
              return null;
            }
          },
          controller: _controller.fromscansrnoencodedvalue,
          // :
          // initialValue: _controller.fromscansrnoencodedvalue.text,
          // initialValue: "start",
          onTap: () {
            _controller.openmodal(context, false);
          },
          decoration: InputDecoration(

              // enabled: false,
              prefixIcon: const Icon(Icons.qr_code_2_outlined),
              labelText: "StartSubmeeTag".tr,
              hintText: "Scan Qr".tr,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              border: blueOutlineinputborder(),
              focusedErrorBorder: blueOutlineinputborder(),
              errorBorder: blueOutlineinputborder(),
              enabledBorder: blueOutlineinputborder(),
              focusedBorder: blueOutlineinputborder(),
              alignLabelWithHint: true),
        ),
        const SizedBox(
          height: 20,
        ),
        TextFormField(
          readOnly: true,
          validator: (value) {
            if (value == null ||
                _controller.toscansrnoencodedvalue.text.isEmpty) {
              return "Scan Qr".tr;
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
              prefixIcon: const Icon(Icons.qr_code_2_outlined),
              labelText: "EndSubmeeTAG".tr,
              hintText: "Scan Qr".tr,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              border: blueOutlineinputborder(),
              disabledBorder: blueOutlineinputborder(),
              focusedErrorBorder: blueOutlineinputborder(),
              errorBorder: blueOutlineinputborder(),
              enabledBorder: blueOutlineinputborder(),
              focusedBorder: blueOutlineinputborder(),
              alignLabelWithHint: true),
        ),
      ],
    );
  }
}
