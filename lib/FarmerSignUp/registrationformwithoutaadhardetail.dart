import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meerolink/FPO/widgets/formtextfield.dart';
import 'package:meerolink/Farmer/Model/addressModels.dart' as CM;
import 'package:meerolink/FarmerSignUp/Services/services.dart';
import 'package:meerolink/FarmerSignUp/controller/controller.dart';
import 'package:meerolink/utils/Widget/appbarbottomtext.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:path/path.dart' show extension;

import '../utils/Widget/loading.dart';

class RegistrationFormWithoutAadharDetails extends StatefulWidget {
  final aadhaarisRequired;
  const RegistrationFormWithoutAadharDetails(
      {this.aadhaarisRequired = true, super.key});

  @override
  State<RegistrationFormWithoutAadharDetails> createState() =>
      _RegistrationFormWithoutAadharDetailsState();
}

class _RegistrationFormWithoutAadharDetailsState
    extends State<RegistrationFormWithoutAadharDetails> {
  File? _selectedImage;
  final TextEditingController _fpoNameController = TextEditingController();
  final TextEditingController _salutationController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _middleNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _birthdate = TextEditingController();
  final TextEditingController _mariagedate = TextEditingController();
  final TextEditingController _street1 = TextEditingController();
  final TextEditingController _street2 = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _alternateController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _totalacerageController = TextEditingController();
  final TextEditingController _aadhaarNumberController =
      TextEditingController();

  late final String profilepicbase64;
  late final String fileext;
  String _selectedGender = '';
  _pickImage(ImageSource imgsrc) async {
    final pickedImage = await ImagePicker().pickImage(source: imgsrc);
    setState(() {
      if (pickedImage != null) {
        _selectedImage = File(pickedImage.path);
      }
    });
    profilepicbase64 = await _controller.imageToBase64(pickedImage!.path);
    fileext = extension(pickedImage.path);
  }

  final RegisterController _controller = Get.find<RegisterController>();
  @override
  void initState() {
    super.initState();
    assignValue();
  }

  String formatedDOB = "";
  String formatedDOM = "";
  void assignValue() {
    _controller.getEducationlevelList();
    _salutationController.text = "Mr.".tr;
    _selectedGender = "Male".tr;
    _mobileController.text = _controller.mobileno.value;
    if (_controller.stateResp.isEmpty) {
      _controller.getstate();
    }
  }

  String formatAadhaarNumber(String numberString) {
    // Convert the number to a string
    // Calculate the number of spaces needed

    int spaceCount = (numberString.length / 4).floor();

    // Insert spaces every 4 digits
    for (int i = 1; i <= spaceCount; i++) {
      int index = i * 4 + i - 1;
      numberString =
          '${numberString.substring(0, index)} ${numberString.substring(index)}';
    }

    return numberString;
  }

  @override
  void dispose() {
    _controller.selectedstate = null;
    _controller.cityAndPincodeResp.clear();
    super.dispose();
  }

  RxBool isAPILoading = false.obs;
  showAlertDialog(BuildContext context) {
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

  final _formKey = GlobalKey<FormState>();
  clearPanchayat() {
    _controller.selectedPanchayat = null;
    _controller.panchayatList.clear();
  }

  clearVillage() {
    _controller.selectedVillage = null;
    _controller.villageList.clear();
  }

  clearBlock() {
    // _controller.selectedDistrict = null;
    _controller.selectedBlock = null;
    _controller.selectedPanchayat = null;
    _controller.selectedVillage = null;
    // _controller.districtList.clear();
    _controller.blockList.clear();
    _controller.panchayatList.clear();
    _controller.villageList.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: customAppBar("Register".tr, isNote: true),
        body: Obx(
          () => Stack(children: [
            _controller.iseducationlevelLoading.value
                ? const LoadingBackgroungBox()
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Text(
                          //   "FormNote".tr,
                          //   style: const TextStyle(color: Colors.red),
                          // ),
                          // const SizedBox(
                          //   height: 10,
                          // ),
                          CircleAvatar(
                              radius: 50.0,
                              backgroundImage: _selectedImage != null
                                  ? FileImage(_selectedImage!)
                                  : const AssetImage('assets/images/myfarm.png')
                                      as ImageProvider<Object>,
                              child: IconButton(
                                  icon: const Icon(Icons.camera_alt),
                                  onPressed: () {
                                    showAlertDialog(context);
                                  })),
                          const SizedBox(height: 20.0),
                          _controller.companyName.value.isNotEmpty
                              ? Formtextfield(
                                  "FPO Name".tr,
                                  _fpoNameController,
                                  isRequired: false,
                                  labelBold: true,
                                  isReadOnly: true,
                                )
                              : const SizedBox(),
                          const SizedBox(height: 10.0),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Row(
                                    //   children: [
                                    //     Text(
                                    //       "Salutation : ".tr,
                                    //       style: const TextStyle(
                                    //           fontWeight: FontWeight.bold),
                                    //     ),
                                    //     const SizedBox(
                                    //       width: 5,
                                    //     ),
                                    //     redstar
                                    //   ],
                                    // ),
                                    // const SizedBox(
                                    //   height: 10,
                                    // ),
                                    DropdownButtonHideUnderline(
                                      child: DropdownButtonFormField(
                                        validator: (value) {
                                          if (value!.isEmpty) {
                                            return "Please select salutation"
                                                .tr;
                                          } else {
                                            return null;
                                          }
                                        },
                                        decoration: InputDecoration(
                                            label: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text("Salutation : ".tr),
                                                redstar
                                              ],
                                            ),
                                            isDense: true,
                                            hintStyle: const TextStyle(
                                              color: Colors.black,
                                            ),
                                            border: blueOutlineinputborder(),
                                            focusedBorder:
                                                blueOutlineinputborder(),
                                            enabledBorder:
                                                blueOutlineinputborder()),
                                        iconEnabledColor: Colors.black,
                                        style: const TextStyle(
                                          color: Colors.black,
                                        ),
                                        value: _salutationController.text,
                                        items: [
                                          'Mr.'.tr,
                                          'Ms.'.tr,
                                          'Mrs.'.tr,
                                          'Miss.'.tr,
                                          'Dr.'.tr,
                                          'Prof.'.tr,
                                        ]
                                            .map((String value) =>
                                                DropdownMenuItem(
                                                  value: value,
                                                  child: Row(
                                                    children: <Widget>[
                                                      Text(
                                                        value,
                                                      ),
                                                    ],
                                                  ),
                                                ))
                                            .toList(),
                                        onChanged: (value) {
                                          _salutationController.text = value!;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10.0),
                              Flexible(
                                flex: 2,
                                child: Formtextfield(
                                  "First Name".tr,
                                  _firstNameController,
                                  showPlaceholder: true,
                                  specialCharacterNotAllow: true,
                                  labelBold: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20.0),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Flexible(
                                flex: 2,
                                child: Formtextfield(
                                  "Middle Name".tr,
                                  _middleNameController,
                                  specialCharacterNotAllow: true,
                                  showPlaceholder: true,
                                  isRequired: false,
                                  labelBold: true,
                                ),
                              ),
                              const SizedBox(width: 10.0),
                              Flexible(
                                flex: 2,
                                child: Formtextfield(
                                  "Last Name".tr,
                                  _lastNameController,
                                  specialCharacterNotAllow: true,
                                  showPlaceholder: true,
                                  labelBold: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 15.0),
                          Row(
                            children: [
                              Text("Aadhaar No. ".tr,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              SizedBox(
                                width: Get.width * 0.1,
                              ),
                              Expanded(
                                child: Formtextfield(
                                  "Aadhaar No. ".tr,
                                  isMobileNumber: false,
                                  _aadhaarNumberController,
                                  isRequired: false,
                                  inputType: InputType.number,
                                  labelBold: true,
                                  labelvisible: false,
                                  showPlaceholder: true,
                                  minlength: 12,
                                  maxlength: 12,
                                  isNumberInput: true,
                                  specialCharacterNotAllow: true,
                                ),
                              ),

                              // Text(formatAadhaarNumber(
                              //     _controller.aadharno.value))
                            ],
                          ),
                          // if (widget.aadhaarisRequired)
                          //   Row(
                          //     children: [
                          //       Text("Aadhaar No. ".tr,
                          //           style: const TextStyle(
                          //               fontWeight: FontWeight.bold)),
                          //       redstar,
                          //       SizedBox(
                          //         width: Get.width * 0.2,
                          //       ),
                          //       Text(formatAadhaarNumber(
                          //           _controller.aadharno.value))
                          //     ],
                          //   ),
                          const SizedBox(height: 10.0),
                          Row(
                            children: [
                              Text(
                                'Gender '.tr,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              redstar,
                              SizedBox(
                                width: Get.width * 0.2,
                              ),
                              Row(
                                children: [
                                  Radio(
                                    value: 'Male'.tr,
                                    groupValue: _selectedGender,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedGender = value.toString();
                                      });
                                    },
                                  ),
                                  Text('Male'.tr),
                                  Radio(
                                    value: 'Female'.tr,
                                    groupValue: _selectedGender,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedGender = value.toString();
                                      });
                                    },
                                  ),
                                  Text('Female'.tr),
                                ],
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Text("Education Level : ".tr,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              redstar,
                              const Spacer(),
                              SizedBox(
                                width: Get.width * .56,
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButtonFormField(
                                    isExpanded: true,
                                    hint: Text(
                                      "Please Select Education Level".tr,
                                      style: const TextStyle(
                                          overflow: TextOverflow.ellipsis),
                                    ),
                                    decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 15),
                                        border: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder()
                                        // hintText: "Please Select Education Level".tr,
                                        ),
                                    iconEnabledColor: Colors.black,
                                    style: const TextStyle(
                                      color: Colors.black,
                                    ),
                                    // value: _controller.selectedEducationLevel,
                                    items: _controller
                                        .educationLevelResponse[0].data!
                                        .map<DropdownMenuItem>(
                                            (value) => DropdownMenuItem(
                                                  value: value,
                                                  child: Text(
                                                    value.educationLevelName
                                                        .toString(),
                                                    style: const TextStyle(
                                                        overflow: TextOverflow
                                                            .ellipsis),
                                                  ),
                                                ))
                                        .toList(),
                                    onChanged: (value) {
                                      _controller.selectedEducationLevel =
                                          value!;
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                          // const Spacer(),
                          const SizedBox(
                            height: 10,
                          ),

                          const SizedBox(
                            height: 10,
                          ),
                          FormDateField(
                            widthOfField: Get.width * .56,
                            dateController: _mariagedate,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 15),
                            label: "Marriage Date".tr,
                            labelBold: true,
                            isRequired: false,
                            formatedDate: (formatedDate) {
                              log(formatedDate, name: "Selected Date For API");
                              formatedDOM = formatedDate;
                            },
                          ),
                          const SizedBox(height: 10.0),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // const Spacer(),
                              const SizedBox(
                                height: 10,
                              ),
                              FormDateField(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 15),
                                widthOfField: Get.width * .56,
                                dateController: _birthdate,
                                label: "Date of Birth".tr,
                                labelBold: true,
                                formatedDate: (formatedDate) {
                                  log(formatedDate,
                                      name: "Selected Date For API");
                                  formatedDOB = formatedDate;
                                },
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          AppBarBottomText(
                            text: "Address".tr,
                            design: AppBarDesign.greenDesignWithRoundedBorder,
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Formtextfield(
                            "Street 1".tr,
                            _street1,
                            isRequired: true,
                            labelBold: true,
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Formtextfield(
                            "Street 2".tr,
                            _street2,
                            isRequired: false,
                            labelBold: true,
                          ),
                          const SizedBox(
                            height: 20,
                          ),

                          Row(
                            // crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "State : ".tr,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  redstar
                                ],
                              ),
                              const Spacer(),
                              SizedBox(
                                  width: Get.width * 0.6,
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButtonFormField<CM.State>(
                                      validator: (value) {
                                        if (value == null) {
                                          return "Please select state".tr;
                                        }
                                        return null;
                                      },
                                      value: _controller.selectedstate,
                                      decoration: InputDecoration(
                                          isDense: true,
                                          hintStyle: const TextStyle(
                                            color: Colors.black,
                                          ),
                                          border: blueOutlineinputborder(),
                                          focusedBorder:
                                              blueOutlineinputborder(),
                                          enabledBorder:
                                              blueOutlineinputborder()),
                                      iconEnabledColor: Colors.black,
                                      style: const TextStyle(
                                        color: Colors.black,
                                      ),
                                      items: _controller.stateResp.isNotEmpty
                                          ? _controller.stateResp[0].state!
                                              .map<DropdownMenuItem<CM.State>>(
                                                  (value) {
                                              return DropdownMenuItem(
                                                value: value,
                                                child: Text(
                                                  value.stateName.toString(),
                                                ),
                                              );
                                            }).toList()
                                          : _controller.stateResp
                                              .map<DropdownMenuItem<CM.State>>(
                                                  (value) {
                                              return DropdownMenuItem(
                                                value: value.state![0],
                                                child: Text(
                                                  value.toString(),
                                                ),
                                              );
                                            }).toList(),
                                      onChanged: (CM.State? value) {
                                        _controller.selectedpincode = null;
                                        _controller.selectedCity = null;
                                        _controller.selectedstate = value;
                                        _controller
                                            .getCityAndPincode(
                                                value!.stateId.toString())
                                            .then((value) {
                                          setState(() {});
                                        });
                                      },
                                    ),
                                  )),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            // crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "City : ".tr,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  redstar
                                ],
                              ),
                              const Spacer(),
                              SizedBox(
                                width: Get.width * 0.6,
                                child: InputDecorator(
                                  decoration: InputDecoration(
                                      contentPadding: const EdgeInsets.all(5),
                                      isDense: true,
                                      hintStyle: const TextStyle(
                                        color: Colors.black,
                                      ),
                                      border: blueOutlineinputborder(),
                                      focusedBorder: blueOutlineinputborder(),
                                      enabledBorder: blueOutlineinputborder()),
                                  child: SizedBox(
                                    height: 48,
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton(
                                        iconEnabledColor: Colors.black,
                                        style: const TextStyle(
                                          color: Colors.black,
                                        ),
                                        value: _controller.selectedCity,
                                        items: _controller
                                                .cityAndPincodeResp.isNotEmpty
                                            ? _controller
                                                .cityAndPincodeResp[0].city
                                                .map((value) {
                                                return DropdownMenuItem(
                                                  value: value,
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            left: 8.0),
                                                    child: Text(
                                                      value.cityName.toString(),
                                                    ),
                                                  ),
                                                );
                                              }).toList()
                                            : [],
                                        onChanged: (value) {
                                          setState(() {
                                            _controller.selectedCity =
                                                value as CM.City?;
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            // crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "Pincode : ".tr,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  redstar
                                ],
                              ),
                              const Spacer(),
                              SizedBox(
                                width: Get.width * 0.6,
                                child: InputDecorator(
                                  decoration: InputDecoration(
                                      contentPadding: const EdgeInsets.all(5),
                                      isDense: true,
                                      hintStyle: const TextStyle(
                                        color: Colors.black,
                                      ),
                                      border: blueOutlineinputborder(),
                                      focusedBorder: blueOutlineinputborder(),
                                      enabledBorder: blueOutlineinputborder()),
                                  child: SizedBox(
                                    height: 48,
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton(
                                        iconEnabledColor: Colors.black,
                                        style: const TextStyle(
                                            color: Colors.black),
                                        value: _controller.selectedpincode,
                                        items: _controller
                                                .cityAndPincodeResp.isNotEmpty
                                            ? _controller
                                                .cityAndPincodeResp[0].pincode
                                                .map<DropdownMenuItem>((value) {
                                                return DropdownMenuItem(
                                                  value: value,
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            left: 5),
                                                    child: Text(
                                                      value.pincodeName
                                                          .toString(),
                                                    ),
                                                  ),
                                                );
                                              }).toList()
                                            : _controller.cityAndPincodeResp
                                                .map<DropdownMenuItem>((value) {
                                                return DropdownMenuItem(
                                                  value: value,
                                                  child: Text(
                                                    value.toString(),
                                                  ),
                                                );
                                              }).toList(),
                                        onChanged: (value) async {
                                          setState(() {
                                            _controller.selectedpincode = value;
                                          });

                                          await _controller.getDistrict(
                                              pincode: _controller
                                                      .selectedpincode
                                                      ?.pincodeName ??
                                                  "");
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          if (_controller.districtList.isNotEmpty)
                            Column(
                              children: [
                                if (_controller.districtList.isNotEmpty)
                                  Row(
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "District : ".tr,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                          redstar
                                        ],
                                      ),
                                      const Spacer(),
                                      SizedBox(
                                        width: Get.width * 0.6,
                                        child: InputDecorator(
                                          decoration: InputDecoration(
                                            contentPadding:
                                                const EdgeInsets.all(5),
                                            isDense: true,
                                            hintStyle: const TextStyle(
                                                color: Colors.black),
                                            border: blueOutlineinputborder(),
                                            focusedBorder:
                                                blueOutlineinputborder(),
                                            enabledBorder:
                                                blueOutlineinputborder(),
                                          ),
                                          child: SizedBox(
                                              height: 48,
                                              child:
                                                  DropdownButtonHideUnderline(
                                                child: DropdownButton(
                                                  iconEnabledColor:
                                                      Colors.black,
                                                  style: const TextStyle(
                                                      color: Colors.black),
                                                  value: _controller
                                                      .selectedDistrict,
                                                  items: _controller
                                                      .districtList
                                                      .map<DropdownMenuItem>(
                                                          (value) {
                                                        return DropdownMenuItem(
                                                          value: value,
                                                          child: Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .only(
                                                                    left: 5),
                                                            child: Text(value[
                                                                    "districtName"]
                                                                .toString()),
                                                          ),
                                                        );
                                                      })
                                                      .toSet()
                                                      .toList(),
                                                  onChanged: (value) {
                                                    clearBlock();
                                                    _controller
                                                            .selectedDistrict =
                                                        value;
                                                    _controller.getBlock(
                                                        districtId: value[
                                                            "districtId"]);
                                                  },
                                                ),
                                              )),
                                        ),
                                      ),
                                    ],
                                  ),
                                const SizedBox(height: 10),
                                // Block Dropdown
                                if (_controller.blockList.isNotEmpty)
                                  Row(
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "Block : ".tr,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                      const Spacer(),
                                      SizedBox(
                                        width: Get.width * 0.6,
                                        child: InputDecorator(
                                          decoration: InputDecoration(
                                            contentPadding:
                                                const EdgeInsets.all(5),
                                            isDense: true,
                                            hintStyle: const TextStyle(
                                                color: Colors.black),
                                            border: blueOutlineinputborder(),
                                            focusedBorder:
                                                blueOutlineinputborder(),
                                            enabledBorder:
                                                blueOutlineinputborder(),
                                          ),
                                          child: SizedBox(
                                            height: 48,
                                            child: DropdownButtonHideUnderline(
                                              child: DropdownButton(
                                                iconEnabledColor: Colors.black,
                                                style: const TextStyle(
                                                    color: Colors.black),
                                                value:
                                                    _controller.selectedBlock,
                                                items: _controller.blockList
                                                    .map<DropdownMenuItem>(
                                                        (value) {
                                                  return DropdownMenuItem(
                                                    value: value,
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 5),
                                                      child: Text(
                                                          value["blockName"]
                                                              .toString()),
                                                    ),
                                                  );
                                                }).toList(),
                                                onChanged: (value) {
                                                  clearPanchayat();
                                                  setState(() {
                                                    _controller.selectedBlock =
                                                        value;
                                                    _controller.getPanchayat(
                                                        blockId:
                                                            value["blockId"]);
                                                  });
                                                },
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                const SizedBox(height: 10),
                                // Panchayat Dropdown
                                if (_controller.panchayatList.isNotEmpty)
                                  Row(
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "Panchayat : ".tr,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                      const Spacer(),
                                      SizedBox(
                                        width: Get.width * 0.6,
                                        child: InputDecorator(
                                          decoration: InputDecoration(
                                            contentPadding:
                                                const EdgeInsets.all(5),
                                            isDense: true,
                                            hintStyle: const TextStyle(
                                                color: Colors.black),
                                            border: blueOutlineinputborder(),
                                            focusedBorder:
                                                blueOutlineinputborder(),
                                            enabledBorder:
                                                blueOutlineinputborder(),
                                          ),
                                          child: SizedBox(
                                            height: 48,
                                            child: DropdownButtonHideUnderline(
                                              child: DropdownButton(
                                                iconEnabledColor: Colors.black,
                                                style: const TextStyle(
                                                    color: Colors.black),
                                                value: _controller
                                                    .selectedPanchayat,
                                                items: _controller.panchayatList
                                                    .map<DropdownMenuItem>(
                                                        (value) {
                                                  return DropdownMenuItem(
                                                    value: value,
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 5),
                                                      child: Text(
                                                          value["panchayatName"]
                                                              .toString()),
                                                    ),
                                                  );
                                                }).toList(),
                                                onChanged: (value) {
                                                  clearVillage();
                                                  setState(() {
                                                    _controller
                                                            .selectedPanchayat =
                                                        value;
                                                    _controller.getVillage(
                                                        panchayatId: value[
                                                            "panchayatId"]);
                                                  });
                                                },
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                const SizedBox(
                                    height: 10), // Spacing between dropdowns

                                // Village Dropdown
                                if (_controller.villageList.isNotEmpty)
                                  Row(
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "Village : ".tr,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                      const Spacer(),
                                      SizedBox(
                                        width: Get.width * 0.6,
                                        child: InputDecorator(
                                          decoration: InputDecoration(
                                            contentPadding:
                                                const EdgeInsets.all(5),
                                            isDense: true,
                                            hintStyle: const TextStyle(
                                                color: Colors.black),
                                            border: blueOutlineinputborder(),
                                            focusedBorder:
                                                blueOutlineinputborder(),
                                            enabledBorder:
                                                blueOutlineinputborder(),
                                          ),
                                          child: SizedBox(
                                            height: 48,
                                            child: DropdownButtonHideUnderline(
                                              child: DropdownButton(
                                                iconEnabledColor: Colors.black,
                                                style: const TextStyle(
                                                    color: Colors.black),
                                                value:
                                                    _controller.selectedVillage,
                                                items: _controller.villageList
                                                    .map<DropdownMenuItem>(
                                                        (value) {
                                                  return DropdownMenuItem(
                                                    value: value,
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 5),
                                                      child: Text(
                                                          value["villageName"]
                                                              .toString()),
                                                    ),
                                                  );
                                                }).toList(),
                                                onChanged: (value) {
                                                  setState(() {
                                                    _controller
                                                            .selectedVillage =
                                                        value;
                                                  });
                                                },
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),

                          const SizedBox(
                            height: 20,
                          ),
                          AppBarBottomText(
                            text: "Contact Details".tr,
                            design: AppBarDesign.greenDesignWithRoundedBorder,
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Row(
                            children: [
                              Text("Mobile : ".tr,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              redstar,
                              SizedBox(
                                width: Get.width * 0.2,
                              ),
                              Text("+91-${_mobileController.text}")
                            ],
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Row(
                            children: [
                              Text(
                                "Alternate : ".tr,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              const Spacer(),
                              SizedBox(
                                width: Get.width * 0.6,
                                child: Formtextfield(
                                  "Alternate mobile no.".tr,
                                  _alternateController,
                                  isMobileNumber: true,
                                  isRequired: false,
                                  labelBold: true,
                                  inputType: InputType.number,
                                  labelvisible: false,
                                  showPlaceholder: true,
                                  maxlength: 10,
                                  isNumberInput: true,
                                  specialCharacterNotAllow: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Row(
                            children: [
                              Text(
                                "Email Id : ".tr,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              const Spacer(),
                              SizedBox(
                                width: Get.width * 0.6,
                                child: Formtextfield(
                                  "Email Id".tr,
                                  _emailController,
                                  inputType: InputType.email,
                                  isRequired: false,
                                  labelBold: true,
                                  labelvisible: false,
                                  showPlaceholder: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  "Total Acerage : ".tr,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              SizedBox(
                                width: Get.width * 0.6,
                                child: Formtextfield(
                                  "Total Acerage".tr,
                                  labelvisible: false,
                                  _totalacerageController,
                                  inputType: InputType.number,
                                  maxlength: 6,
                                  labelBold: true,
                                  showPlaceholder: true,
                                  allowDecimal: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          MLButton(
                            onTap: isAPILoading.value
                                ? null
                                : () async {
                                    if (_formKey.currentState!.validate()) {
                                      if (formatedDOM.isNotEmpty &&
                                          formatedDOB.isNotEmpty) {
                                        var date = DateTime.parse(formatedDOM);
                                        if (date.isBefore(
                                            DateTime.parse(formatedDOB))) {
                                          DialogUtils.getwarningsnack(
                                              "MarriageDateShouldBeAfterDateOfBirth"
                                                  .tr);
                                          return;
                                        }
                                      }
                                      if (_controller.districtList.isNotEmpty &&
                                          _controller.selectedDistrict ==
                                              null) {
                                        DialogUtils.getwarningsnack(
                                            "Please Select District".tr);
                                        return;
                                      }
                                      if (_controller.selectedCity == null ||
                                          _controller.selectedCity.isBlank!) {
                                        DialogUtils.getwarningsnack(
                                            "Please Select City".tr);
                                        return;
                                      }
                                      if (_controller.selectedpincode == null ||
                                          _controller
                                              .selectedpincode.isBlank!) {
                                        DialogUtils.getwarningsnack(
                                            "Please Select Pincode".tr);
                                        return;
                                      }
// if(formatedDOM)
                                      if (_selectedImage != null) {
                                        try {
                                          isAPILoading(true);
                                          await RegistrationServices()
                                              .submitregistrationData(
                                            farmerId: 0,
                                            aadhaarNo:
                                                _aadhaarNumberController.text,
                                            alternate:
                                                _alternateController.text,
                                            birthdate: formatedDOB,
                                            cityId: _controller
                                                .selectedCity!.cityId,
                                            companyId: _controller
                                                    .refid.value.isNotEmpty
                                                ? _controller.refid.value
                                                : 0,
                                            email: _emailController.text,
                                            firstName:
                                                _firstNameController.text,
                                            gender: _selectedGender,
                                            lastname: _lastNameController.text,
                                            middleName:
                                                _middleNameController.text,
                                            mobile: _mobileController.text,
                                            pincodeId: _controller
                                                .selectedpincode!.pincodeId,
                                            salutation:
                                                _salutationController.text,
                                            stateId: _controller
                                                .selectedstate!.stateId,
                                            street1: _street1.text,
                                            street2: _street2.text,
                                            totalacerage:
                                                _totalacerageController.text,
                                            aadharno:
                                                _controller.aadharno.value,
                                            file: profilepicbase64.toString(),
                                            fileExt: fileext,
                                            educationlevelId: _controller
                                                .selectedEducationLevel!
                                                .educationLevelId
                                                .toString(),
                                            marriagedate: formatedDOM,
                                            blockId: _controller.selectedBlock?[
                                                    'blockId'] ??
                                                "",
                                            districtId:
                                                _controller.selectedDistrict?[
                                                        'districtId'] ??
                                                    "",
                                            panchayatId:
                                                _controller.selectedPanchayat?[
                                                        'panchayatId'] ??
                                                    "",
                                            villageId:
                                                _controller.selectedVillage?[
                                                        'villageId'] ??
                                                    "",
                                          );
                                        } catch (e) {
                                          logger.d(e);
                                        } finally {
                                          isAPILoading(false);
                                        }
                                      } else {
                                        DialogUtils.getwarningsnack(
                                            "Please select profile picture".tr);
                                      }
                                    }
                                  },
                            text: "Submit".tr,
                          ),
                          const SizedBox(
                            height: 20,
                          )
                        ],
                      ),
                    ),
                  ),
            if (isAPILoading.value) const LoadingBackgroungBox()
          ]),
        ));
  }
}
