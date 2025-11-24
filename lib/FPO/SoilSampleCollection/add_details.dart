import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:meerolink/FPO/Controller/fpoSoilSampleController.dart';
import 'package:meerolink/FPO/Models/listoffarmer.dart';
import 'package:meerolink/FPO/Models/soilCropList.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/Farmer/Model/farmlistmodel.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';

class AddSoilSampleDetails extends StatefulWidget {
  const AddSoilSampleDetails({super.key});

  @override
  State<AddSoilSampleDetails> createState() => _AddSoilSampleDetailsState();
}

class _AddSoilSampleDetailsState extends State<AddSoilSampleDetails> {
  @override
  void initState() {
    // TODO: implement initState
    controller.getcurrentlatlong();
    controller.getCropList();
    controller.getFarmerList();
    super.initState();
  }

  @override
  void dispose() {
    controller.dateController.clear();
    controller.searchNameController.clear();
    super.dispose();
  }

  final formKey = GlobalKey<FormState>();

  final farmKey = GlobalKey<FormFieldState>();
  final cropKey = GlobalKey<FormFieldState>();

  var controller = Get.find<FpoSoilSampleController>();

  void _pickDate(bool isStartDate) {
    DateTime selectedDate = DateTime.now();
    showDatePicker(
        context: context,
        initialDate: selectedDate,
        firstDate: DateTime(2000),
        lastDate: selectedDate,
        //DateTime(2100),
        builder: (BuildContext context, child) {
          return Theme(
              data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.light(
                      primary: MLColors.newAppBarColor, surface: Colors.white)),
              child: child!);
        }).then((value) {
      if (value != null) {
        //var   selectedDate = value;
        var date = DateFormat("yyyy-MM-dd").format(value).toString();
        if (isStartDate) {
          setState(() {
            // startDate = date;
            controller.dateController.text = date;
          });
        } else {
          setState(() {
            // endDate = date;
            controller.dateController.text = date;
          });
        }
        print(date);
        // _SelectTime(context);
      } else {
        return;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: customAppBar('addsoildata'.tr),
        // AppBar(
        //   backgroundColor: MLColors.blue,
        // ),
        body: Obx(() {
          return controller.farmersLoading.value ||
                  controller.cropsLoading.value
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Container(
                      height: Get.height,
                      width: Get.width,
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        children: [
                          Column(
                            children: [
                              const SizedBox(
                                height: 20,
                              ),
                              TypeAheadFormField<Farmer>(
                                validator: (value) {
                                  if (value != null) {
                                    return null;
                                  } else {
                                    return 'PleaseSelectFarmer'.tr;
                                  }
                                },
                                textFieldConfiguration: TextFieldConfiguration(
                                  controller: controller
                                      .searchNameController, // Use a TextEditingController to manage text
                                  decoration: InputDecoration(
                                      focusedErrorBorder:
                                          blueOutlineinputborder(),
                                      errorBorder: blueOutlineinputborder(),
                                      enabledBorder: blueOutlineinputborder(),
                                      focusedBorder: blueOutlineinputborder(),
                                      label: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Label(label: 'Select Farmer'.tr),
                                          const SizedBox(width: 5),
                                          const Text('*',
                                              style: TextStyle(
                                                  color: Colors.red,
                                                  fontSize: 20))
                                        ],
                                      ),
                                      isDense: true,
                                      suffixIcon: controller
                                              .searchNameController
                                              .text
                                              .isNotEmpty
                                          ? IconButton(
                                              icon: const Icon(Icons.clear),
                                              onPressed: () {
                                                controller.searchNameController
                                                    .clear(); // Clear the text in the controller
                                                controller.farmerId =
                                                    0; // Optionally, reset the farmerId
                                                controller.farmerBlockList
                                                    .clear(); // Optionally, clear the farmer block list
                                                setState(
                                                    () {}); // Trigger UI update
                                              },
                                            )
                                          : null),
                                ),
                                suggestionsCallback: (pattern) async {
                                  controller.getFarmerList(
                                      searchName:
                                          controller.searchNameController.text);
                                  // You can handle searching and fetching results here if you prefer live search
                                  return controller.farmerList.where((item) {
                                    return '${item.salutation} ${item.firstName} ${item.lastName}'
                                        .toLowerCase()
                                        .contains(pattern.toLowerCase());
                                  }).cast<Farmer>();
                                },
                                itemBuilder: (context, Farmer suggestion) {
                                  return ListTile(
                                    title: Text(
                                      '${suggestion.salutation} ${suggestion.firstName} ${suggestion.lastName}',
                                      style: const TextStyle(
                                        color: MLColors.newAppBarColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  );
                                },
                                onSuggestionSelected: (Farmer selectedFarmer) {
                                  print(
                                      'farmer id is ${selectedFarmer.farmerId}');
                                  controller.farmerBlockList.clear();
                                  controller.farmerId =
                                      selectedFarmer.farmerId ?? 0;

                                  // Set the selected farmer's full name in the TextField
                                  controller.searchNameController.text =
                                      '${selectedFarmer.salutation} ${selectedFarmer.firstName} ${selectedFarmer.lastName}';

                                  setState(() {
                                    controller.getFarmBlockList(
                                        farmerId: selectedFarmer.farmerId ?? 0);
                                  });
                                },
                              )
                            ],
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          controller.farmerBlockList.isEmpty
                              ? emptyDropDown()
                              : Column(
                                  children: [
                                    DropdownButtonFormField2(
                                      isExpanded: true, isDense: true,
                                      validator: (value) {
                                        if (value != null) {
                                          return null;
                                        } else {
                                          return 'Please select Farmblock.'.tr;
                                        }
                                      },
                                      dropdownStyleData: DropdownStyleData(
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(15),
                                            color: MLColors.lightBlueColor),
                                      ),
                                      decoration: InputDecoration(
                                        focusedErrorBorder:
                                            blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        label: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Label(label: 'Select FarmBlock'.tr),
                                            const SizedBox(
                                              width: 5,
                                            ),
                                            const Text(
                                              '*',
                                              style: TextStyle(
                                                  color: Colors.red,
                                                  fontSize: 20),
                                            )
                                          ],
                                        ),
                                      ),
                                      // hint: Text('Select FarmBlock'.tr),
                                      items: controller.farmerBlockList
                                          .map((items) {
                                        var farmBlock = items as FarmBlock;
                                        return DropdownMenuItem(
                                          // alignment: Alignment.center,
                                          value: items,
                                          child: Text(
                                            '${farmBlock.farmBlockExtension} - ${farmBlock.acerage}',
                                            style: const TextStyle(
                                                color: MLColors.newAppBarColor,
                                                fontWeight: FontWeight.w500),
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (value) {
                                        FarmBlock farmBlock =
                                            value as FarmBlock;
                                        controller.farmBlockId =
                                            farmBlock.farmBlockId ?? 0;
                                      },
                                    ),
                                  ],
                                ),
                          const SizedBox(
                            height: 20,
                          ),
                          ////Working
                          Column(
                            children: [
                              DropdownButtonFormField2(
                                validator: (value) {
                                  if (value != null) {
                                    return null;
                                  } else {
                                    return 'Please Select Crop'.tr;
                                  }
                                },
                                dropdownStyleData: DropdownStyleData(
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(15),
                                      color: MLColors.lightBlueColor),
                                ),
                                isDense: true,
                                decoration: InputDecoration(
                                    label: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Label(label: 'Select Crop'.tr),
                                        const SizedBox(
                                          width: 5,
                                        ),
                                        const Text(
                                          '*',
                                          style: TextStyle(
                                              color: Colors.red, fontSize: 20),
                                        )
                                      ],
                                    ),
                                    focusedErrorBorder:
                                        blueOutlineinputborder(),
                                    errorBorder: blueOutlineinputborder(),
                                    enabledBorder: blueOutlineinputborder(),
                                    focusedBorder: blueOutlineinputborder()),
                                // hint: Text('Select Crop'.tr),
                                items: controller.cropList.map((items) {
                                  var crop = items as Crops;
                                  return DropdownMenuItem(
                                    // alignment: Alignment.center,
                                    value: items,
                                    child: Text(
                                      '${crop.cropName}',
                                      style: const TextStyle(
                                          color: MLColors.newAppBarColor,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  var crop = value as Crops;
                                  controller.cropId = crop.cropId ?? 0;
                                },
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Column(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  _pickDate(true);
                                },
                                child: TextFormField(
                                  style: const TextStyle(
                                      color: MLColors.newAppBarColor,
                                      fontWeight: FontWeight.w500),
                                  controller: controller.dateController,
                                  validator: ((value) {
                                    if (value!.isEmpty) {
                                      return 'Please select date'.tr;
                                    } else {
                                      return null;
                                    }
                                  }),
                                  enabled: false,
                                  decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.only(left: 28),
                                      label: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Label(label: 'Select Date'.tr),
                                          const SizedBox(
                                            width: 5,
                                          ),
                                          const Text(
                                            '*',
                                            style: TextStyle(
                                                color: Colors.red,
                                                fontSize: 20),
                                          )
                                        ],
                                      ),
                                      // label: Label(
                                      //   label: 'Select Date'.tr,
                                      //   fontSize: 16,
                                      //   color: controller
                                      //           .dateController.text.isEmpty
                                      //       ? Colors.grey.shade600
                                      //       : MLColors.newAppBarColor,
                                      // ),
                                      suffixIconColor: MLColors.blue,
                                      suffixIcon:
                                          const Icon(Icons.calendar_month),
                                      errorBorder: blueOutlineinputborder(),
                                      disabledBorder: blueOutlineinputborder(),
                                      enabledBorder: blueOutlineinputborder(),
                                      focusedBorder: blueOutlineinputborder()),
                                ),
                              ),
                            ],
                          ),

                          Expanded(
                              child: Align(
                            alignment: Alignment.center,
                            child: controller.isAddButtonLoading.value
                                ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : MLButton(onTap: () {
                                    if (formKey.currentState!.validate()) {
                                      controller.isAddButtonLoading.value =
                                          true;
                                      controller.addData();
                                    }
                                  }),
                          ))
                        ],
                      ),
                    ),
                  ),
                );
        }));
  }

  Widget emptyDropDown() {
    return Column(
      children: [
        DropdownButtonFormField2(
          isExpanded: true,
          validator: (value) {
            if (value != null) {
              return null;
            } else {
              return 'pleaseSelectFarmblock'.tr;
            }
          },
          isDense: true,
          dropdownStyleData: DropdownStyleData(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: MLColors.lightBlueColor),
          ),
          decoration: InputDecoration(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Label(
                    label: 'farmerdoesnothavefarmblock'.tr,
                  ),
                  const SizedBox(
                    width: 5,
                  ),
                  const Text(
                    '*',
                    style: TextStyle(color: Colors.red, fontSize: 20),
                  )
                ],
              ),
              focusedErrorBorder: blueOutlineinputborder(),
              errorBorder: blueOutlineinputborder(),
              enabledBorder: blueOutlineinputborder(),
              focusedBorder: blueOutlineinputborder()),
          // hint: Text(
          //   'farmerdoesnothavefarmblock'.tr,
          //   overflow: TextOverflow.ellipsis,
          // ),
          items: [].map((items) {
            // var farmBlock = items as FarmBlock ;
            return DropdownMenuItem(
              // alignment: Alignment.center,
              value: items,
              child: const Text(
                '',
                style: TextStyle(
                    color: MLColors.newAppBarColor,
                    fontWeight: FontWeight.w500),
              ),
            );
          }).toList(),
          onChanged: (value) {},
        ),
      ],
    );
  }
}
