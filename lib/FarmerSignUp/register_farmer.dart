import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:meerolink/Farmer/Model/addressModels.dart' as CM;
import 'package:meerolink/FarmerSignUp/Model/fpolist.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:path/path.dart' show extension;

import '../FPO/widgets/formtextfield.dart';
import '../../lib copy/Utils/Widget/appbarbottomtext.dart';
import '../../lib copy/Utils/Widget/button.dart';
import '../../lib copy/Utils/Widget/dialog_utils.dart';
import '../utils/Widget/loading.dart';
import '../utils/constants.dart';
import 'Model/aadhardetailsModel.dart';
import 'Model/education_level_model.dart';
import 'controller/controller.dart';

// ignore: must_be_immutable
class FarmerRegistration extends StatefulWidget {
  FarmerRegistration(
      {required this.aadhaarisRequired, this.aadharDetailsModel, super.key});

  final aadhaarisRequired;
  AadharDetailsModel? aadharDetailsModel;

  @override
  State<FarmerRegistration> createState() => _FarmerRegistrationState();
}

class _FarmerRegistrationState extends State<FarmerRegistration> {
  List<Fpo> fpoList = [];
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
  final TextEditingController fpoSearchController = TextEditingController();
  final TextEditingController _aadhaarNumberController =
      TextEditingController();

  var fpoId;
  late final String profilepicbase64;
  late final String fileext;
  String _selectedGender = '';
  Future<void> _pickImage(ImageSource imgsrc) async {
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
    fetchData();
    assignValue();
    if (widget.aadhaarisRequired == true) {
      assignAadharValue();
    }
  }

  void assignAadharValue() async {
    _salutationController.text = assignSalutation(
        _controller.detailsfromAadhar[0].data!.salutation ?? "");
    _firstNameController.text =
        _controller.detailsfromAadhar[0].data!.firstName ?? "";
    _middleNameController.text =
        _controller.detailsfromAadhar[0].data!.middleName ?? "";
    _lastNameController.text =
        _controller.detailsfromAadhar[0].data!.lastName ?? "";
    _mobileController.text = _controller.mobileno.value;
    _fpoNameController.text =
        _controller.detailsfromAadhar[0].data!.companyName ?? "";
    _selectedGender = _controller.detailsfromAadhar[0].data!.gender ?? "";
    _birthdate.text = DateFormat('dd-MMM-yyyy')
        .format(_controller.detailsfromAadhar[0].data!.birthDate);
    formatedDOB = DateFormat('yyyy-MM-dd')
        .format(_controller.detailsfromAadhar[0].data!.birthDate);
    _street1.text = _controller.detailsfromAadhar[0].data!.street1 ?? "";
    _street2.text = _controller.detailsfromAadhar[0].data!.street2 ?? "";
    profilepicbase64 = _controller.detailsfromAadhar[0].data!.filePath!;
    fileext = extension(_controller.detailsfromAadhar[0].data!.filePath!);
    _mobileController.text = _controller.mobileno.value;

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

  final _formKey = GlobalKey<FormState>();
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

  Future<void> fetchData() async {
    fpoList = await _controller.getFPOListDropDown();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: customAppBar(
          "Register".tr,
          // isNote: true
        ),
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
                          Stack(
                            alignment: Alignment
                                .center, // Centers the avatar within the stack
                            children: [
                              CircleAvatar(
                                radius: 50.0,
                                backgroundImage:
                                    widget.aadhaarisRequired == true
                                        ? NetworkImage(profilepicbase64)
                                        : _selectedImage != null
                                            ? FileImage(_selectedImage!)
                                            : const AssetImage(
                                                    'assets/images/farmer.png')
                                                as ImageProvider<Object>,
                              ),
                              Positioned(
                                right: 0,
                                bottom:
                                    0, // Position the button at the bottom of the CircleAvatar
                                child: CircleAvatar(
                                  radius: 20.0, // Size of the camera button
                                  backgroundColor: Colors
                                      .white, // Background color for the button
                                  child: IconButton(
                                    icon: const Icon(Icons.camera_alt,
                                        color: Colors.black),
                                    onPressed: () {
                                      showAlertDialog(context);
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 30.0),
                          DropdownButtonFormField(
                            isExpanded: true,
                            // validator: (value) {
                            //   if (value!.isEmpty) {
                            //     return "Please select salutation".tr;
                            //   } else {
                            //     return null;
                            //   }
                            // },
                            decoration: InputDecoration(
                                label: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text("FPO".tr),
                                  ],
                                ),
                                isDense: true,
                                hintStyle: const TextStyle(
                                  color: Colors.black,
                                ),
                                border: blueOutlineinputborder(),
                                focusedBorder: blueOutlineinputborder(),
                                enabledBorder: blueOutlineinputborder()),
                            iconEnabledColor: Colors.black,
                            style: const TextStyle(
                              color: Colors.black,
                            ),
                            value: fpoId,
                            items: fpoList
                                .map((value) => DropdownMenuItem<Fpo>(
                                      value: value,
                                      child: Text(
                                        value.title ?? "",
                                      ),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              fpoId = value;
                            },
                          ),
                          const SizedBox(height: 20.0),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: Alignment.center,
                                  child: DropdownButtonFormField(
                                    validator: (value) {
                                      if (value!.isEmpty) {
                                        return "Please select salutation".tr;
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
                                        focusedBorder: blueOutlineinputborder(),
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
                                        .map((String value) => DropdownMenuItem(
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
                              ),
                              const SizedBox(width: 10.0),
                              Flexible(
                                child: Formtextfield(
                                  "First Name".tr,
                                  _firstNameController,
                                  showPlaceholder: true,
                                  textOnly: true,
                                  isSpecialCharAllow: true,
                                  specialCharacterNotAllow: true,
                                  labelBold: true,
                                  onChanged: (value) {
                                    if (value.trim() != value) {
                                      _firstNameController.text = value.trim();
                                      _firstNameController.selection =
                                          TextSelection.fromPosition(
                                        TextPosition(
                                            offset: _firstNameController
                                                .text.length),
                                      );
                                    }
                                  },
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
                                  textOnly: true,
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
                                  textOnly: true,
                                  showPlaceholder: true,
                                  labelBold: true,
                                  onChanged: (value) {
                                    if (value.trim() != value) {
                                      _lastNameController.text = value.trim();
                                      _lastNameController.selection =
                                          TextSelection.fromPosition(
                                        TextPosition(
                                            offset: _lastNameController
                                                .text.length),
                                      );
                                    }
                                  },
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
                          //       Expanded(
                          //         child: Container(
                          //           height: 50,
                          //           // width: double.infinity,
                          //           decoration: BoxDecoration(
                          //               border:
                          //                   Border.all(color: MLColors.blue),
                          //               borderRadius:
                          //                   BorderRadius.circular(10)),
                          //           child: Center(
                          //             child: Text(
                          //                 formatAadhaarNumber(
                          //                     _controller.aadharno.value),
                          //                 style: const TextStyle(
                          //                     fontWeight: FontWeight.w600)),
                          //           ),
                          //         ),
                          //       )
                          //     ],
                          //   ),
                          // const SizedBox(height: 10.0),

                          const SizedBox(
                            height: 10,
                          ),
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
                                  child: Obx(() {
                                    if (_controller
                                        .iseducationlevelLoading.value) {
                                      return const CircularProgressIndicator();
                                    }

                                    return DropdownButtonFormField<Datum>(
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
                                        focusedBorder: blueOutlineinputborder(),
                                      ),
                                      iconEnabledColor: Colors.black,
                                      style:
                                          const TextStyle(color: Colors.black),
                                      value: _controller.selectedEducationLevel,
                                      items: _controller
                                          .educationLevelResponse[0].data!
                                          .map<DropdownMenuItem<Datum>>(
                                        (Datum value) {
                                          return DropdownMenuItem<Datum>(
                                            value: value,
                                            child: Text(
                                              value.educationLevelName ?? "",
                                              style: const TextStyle(
                                                  overflow:
                                                      TextOverflow.ellipsis),
                                            ),
                                          );
                                        },
                                      ).toList(),
                                      onChanged: (Datum? value) {
                                        _controller.selectedEducationLevel =
                                            value;
                                      },
                                      validator: (value) {
                                        if (value == null) {
                                          return "Please Select Education Level"
                                              .tr;
                                        }
                                        return null;
                                      },
                                    );
                                  }),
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
                            // birthdate: TextEditingController(),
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
                                // birthdate: TextEditingController(),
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
                              Text("Mobile Number : ".tr,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              redstar,
                              // SizedBox(
                              //   width: Get.width * 0.2,
                              // ),
                              const Spacer(),
                              SizedBox(
                                width: Get.width * 0.6,
                                child: Formtextfield(
                                  "Mobile Number : ".tr,
                                  //? aadhar is required only variable name we are getting mobile number on previous page before that we are getting aadhar no that's why we are just showing aadhar on previous but after digilocker we not able to get aadhar so we are using mobile number
                                  isReadOnly: widget.aadhaarisRequired == true
                                      ? true
                                      : false,
                                  _mobileController,
                                  isMobileNumber: true,
                                  isRequired: true,
                                  labelBold: true,
                                  inputType: InputType.number,
                                  labelvisible: false,
                                  showPlaceholder: true,
                                  maxlength: 10,
                                  isNumberInput: true,
                                  specialCharacterNotAllow: true,
                                ),
                              ),
                              // Text("+91-${_mobileController.text}")
                            ],
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Row(
                            children: [
                              Text(
                                "Alternate mobile no.".tr,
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
                              Text(
                                "Total Acerage : ".tr,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              redstar,
                              const SizedBox(
                                width: 10,
                              ),
                              const Spacer(),
                              SizedBox(
                                width: Get.width * 0.6,
                                child: Formtextfield(
                                  "Total Acerage".tr,
                                  labelvisible: false,
                                  _totalacerageController,
                                  inputType: InputType.number,
                                  maxlength: 6,
                                  allowDecimal: true,
                                  // isRequired: true,
                                  labelBold: true,
                                  showPlaceholder: true,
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
                                      if (_selectedImage != null ||
                                          widget.aadhaarisRequired == true) {
                                        try {
                                          isAPILoading(true);
                                          await _controller
                                              .createFarmerByCompanyAgronomist(
                                            farmerId: 0,
                                            alternate:
                                                _alternateController.text,
                                            birthdate: formatedDOB,
                                            cityId: _controller
                                                .selectedCity!.cityId,
                                            companyId: fpoId?.id ?? 0,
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
                                            aadharno: _aadhaarNumberController,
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
