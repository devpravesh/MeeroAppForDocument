import 'dart:developer';

import 'package:meerolink/FPO/widgets/formtextfield.dart';
import 'package:meerolink/Farmer/Model/addressModels.dart' as CM;
import 'package:meerolink/FarmerSignUp/Model/education_level_model.dart';
import 'package:meerolink/FarmerSignUp/Services/services.dart';
import 'package:meerolink/FarmerSignUp/controller/controller.dart';
import 'package:meerolink/utils/Widget/appbarbottomtext.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../utils/Widget/loading.dart';

class RegistrationForm extends StatefulWidget {
  const RegistrationForm({super.key});

  @override
  State<RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<RegistrationForm> {
  final TextEditingController _fpoNameController = TextEditingController();
  final TextEditingController _salutationController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _middleNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _birthdate = TextEditingController();
  final TextEditingController _street1 = TextEditingController();
  final TextEditingController _street2 = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _alternateController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _totalacerageController = TextEditingController();
  final TextEditingController _mariagedate = TextEditingController();
  final TextEditingController _aadhaarNumberController =
      TextEditingController();

  String formatedDOB = "";
  String formatedDOM = "";
  String _selectedGender = '';
  void _pickImage() {
    // Code to pick an image from device
  }
  final RegisterController _controller = Get.find<RegisterController>();
  @override
  void initState() {
    super.initState();
    assignValue();
  }

  String assignSalutation(value) {
    var sal = [
      'Mr.'.tr,
      'Ms.'.tr,
      'Mrs.'.tr,
      'Miss.'.tr,
      'Dr.'.tr,
      'Prof.'.tr,
    ];
    if (sal.contains(value)) {
      return value;
    } else {
      return 'Mr.'.tr;
    }
  }

  void assignValue() async {
    _controller.getEducationlevelList();
    _salutationController.text = assignSalutation(
        _controller.detailsfromAadhar[0].data!.salutation ?? "");
    _firstNameController.text =
        _controller.detailsfromAadhar[0].data!.firstName ?? "";
    _middleNameController.text =
        _controller.detailsfromAadhar[0].data!.middleName ?? "";
    _lastNameController.text =
        _controller.detailsfromAadhar[0].data!.lastName ?? "";
    _mobileController.text =
        _controller.detailsfromAadhar[0].data!.mobile ?? "";
    _fpoNameController.text =
        _controller.detailsfromAadhar[0].data!.companyName ?? "";
    _selectedGender = _controller.detailsfromAadhar[0].data!.gender ?? "";
    _birthdate.text = DateFormat('dd-MMM-yyyy')
        .format(_controller.detailsfromAadhar[0].data!.birthDate);
    formatedDOB = DateFormat('yyyy-MM-dd')
        .format(_controller.detailsfromAadhar[0].data!.birthDate);
    _street1.text = _controller.detailsfromAadhar[0].data!.street1 ?? "";
    _street2.text = _controller.detailsfromAadhar[0].data!.street2 ?? "";

    if (_controller.stateResp.isEmpty) {
      await _controller.getstate();
    }
    await _controller
        .getCityAndPincode(_controller.detailsfromAadhar[0].data!.stateId!);
    _controller.selectedstate = CM.State(
        stateId: _controller.detailsfromAadhar[0].data!.stateId!,
        stateName: _controller.detailsfromAadhar[0].data!.stateName!);

    _controller.selectedCity = CM.City(
        cityId: _controller.detailsfromAadhar[0].data!.cityId!,
        cityName: _controller.detailsfromAadhar[0].data!.cityName!);
    _controller.selectedpincode = CM.Pincode(
        pincodeId: _controller.detailsfromAadhar[0].data!.pincodeId!,
        pincodeName: _controller.detailsfromAadhar[0].data!.pincodeName!);
    await _controller.getDistrict(
        pincode: _controller.detailsfromAadhar[0].data!.pincodeName ?? "");
    setState(() {});
  }

  final _formKey = GlobalKey<FormState>();
  RxBool isAPILoading = false.obs;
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

  void clearPanchayat() {
    _controller.selectedPanchayat = null;
    _controller.panchayatList.clear();
  }

  void clearVillage() {
    _controller.selectedVillage = null;
    _controller.villageList.clear();
  }

  void clearBlock() {
    // _controller.selectedDistrict = null;
    _controller.selectedBlock = null;
    _controller.selectedPanchayat = null;
    _controller.selectedVillage = null;
    // _controller.districtList.clear();
    _controller.blockList.clear();
    _controller.panchayatList.clear();
    _controller.villageList.clear();
  }

  String districtErrormsg = "Please Select District".tr;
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
                          CircleAvatar(
                              radius: 50.0,
                              backgroundImage: NetworkImage(_controller
                                  .detailsfromAadhar[0].data!.filePath!),
                              child: _controller.detailsfromAadhar[0].data!
                                      .filePath!.isEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.camera_alt),
                                      onPressed: _pickImage,
                                    )
                                  : const SizedBox()),
                          const SizedBox(height: 20.0),
                          _controller.detailsfromAadhar[0].data!.companyName!
                                  .isNotEmpty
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
                                  isRequired: true,
                                  specialCharacterNotAllow: true,
                                  showPlaceholder: true,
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
                                  isRequired: true,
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
                                        "Please Select Education Level".tr),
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
                                    validator: (value) {
                                      if (value == null) {
                                        return "Please Select Education Level"
                                            .tr;
                                      }
                                      return null;
                                    },
                                    value: _controller.selectedEducationLevel,
                                    items: _controller.educationLevelResponse
                                                .isNotEmpty &&
                                            _controller
                                                    .educationLevelResponse[0]
                                                    .data !=
                                                null
                                        ? _controller
                                            .educationLevelResponse[0].data!
                                            .map<DropdownMenuItem>(
                                                (value) => DropdownMenuItem(
                                                      value: value,
                                                      child: Text(
                                                        value.educationLevelName
                                                            .toString(),
                                                      ),
                                                    ))
                                            .toList()
                                        : [],
                                    onChanged: (value) {
                                      _controller.selectedEducationLevel =
                                          value! as Datum?;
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
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 15),
                            dateController: _mariagedate,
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
                                widthOfField: Get.width * .56,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 15),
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
                          const SizedBox(height: 20.0),
                          Formtextfield(
                            "Street 2".tr,
                            _street2,
                            isRequired: false,
                            labelBold: true,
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
                                        setState(() {
                                          _controller.selectedpincode = null;
                                          _controller.selectedCity = null;
                                          _controller.selectedstate = value;
                                        });
                                        _controller.getCityAndPincode(
                                            value!.stateId.toString());
                                      },
                                    ),
                                  )),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),

                          Row(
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
                          const SizedBox(height: 20.0),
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
                                  isMobileNumber: true,
                                  _alternateController,
                                  isRequired: false,
                                  inputType: InputType.number,
                                  labelBold: true,
                                  labelvisible: false,
                                  showPlaceholder: true,
                                  maxlength: 10,
                                  isNumberInput: true,
                                  specialCharacterNotAllow: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20.0),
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
                                  isRequired: false,
                                  labelBold: true,
                                  labelvisible: false,
                                  showPlaceholder: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20.0),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Total Acerage : ".tr,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              // redstar,
                              const Spacer(),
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
                                    if (_controller.districtList.isNotEmpty &&
                                        _controller.selectedDistrict == null) {
                                      DialogUtils.getwarningsnack(
                                          districtErrormsg);
                                      return;
                                    }
                                    if (_formKey.currentState!.validate()) {
                                      _formKey.currentState!.save();
                                      try {
                                        isAPILoading(true);
                                        await RegistrationServices()
                                            .submitregistrationDatawithAadharDetails(
                                          aadhaarNumber:
                                              _aadhaarNumberController.text,
                                          farmerId: _controller
                                              .detailsfromAadhar[0]
                                              .data!
                                              .farmerId!,
                                          alternate: _alternateController.text,
                                          birthdate: formatedDOB,
                                          cityId:
                                              _controller.selectedCity!.cityId,
                                          companyId: _controller
                                              .detailsfromAadhar[0]
                                              .data!
                                              .companyId!,
                                          email: _emailController.text,
                                          firstName: _firstNameController.text,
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
                                          addressId: _controller
                                              .detailsfromAadhar[0]
                                              .data!
                                              .addressId!,
                                          totalacerage:
                                              _totalacerageController.text,
                                          educationlevelId: _controller
                                              .selectedEducationLevel!
                                              .educationLevelId
                                              .toString(),
                                          marraigeDate: formatedDOM,
                                          blockId: _controller
                                                  .selectedBlock?['blockId'] ??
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
                                      } finally {
                                        isAPILoading(false);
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
