// ignore_for_file: prefer_typing_uninitialized_variables

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:meerolink/Irrigation/Controller/Irrigation_Controller.dart';
import 'package:meerolink/Irrigation/irrigation_services.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/widgets/custom_widgets.dart';

import '../Dashboard/controller/dashboardcontroller.dart';

class AddIrrigation extends StatefulWidget {
  const AddIrrigation({super.key});

  @override
  State<AddIrrigation> createState() => _AddIrrigationState();
}

class _AddIrrigationState extends State<AddIrrigation> {
  final DashboardController _controller = Get.find<DashboardController>();
  final IrrigationController _irrigationController =
      Get.find<IrrigationController>();
  // List<String> irrigationType = ['Drip'.tr, 'Flood'.tr, 'Rain'.tr];
  var selectedIrrigationType;
  var farmvalue;
  // final _currencies = [];
  var selectedfarm;
  TextEditingController selecteddate = TextEditingController();
  TextEditingController selectedfromtime = TextEditingController();
  TextEditingController selectedtotime = TextEditingController();
  final TextEditingController _qtyinltr = TextEditingController();
  @override
  void initState() {
    _irrigationController.getIrrigationaDropDownValues();
    super.initState();
  }

  final _submitting = false.obs;
  void _submit() async {
    if (formGlobalKey.currentState!.validate()) {
      formGlobalKey.currentState!.save();
      _submitting(true);
      await IrrigationServices.addIrrigation(
          selectedfarm['farmBlockId'],
          _controller.userId,
          _qtyinltr.text,
          selecteddate.text,
          selectedfromtime.text,
          selectedtotime.text,
          selectedIrrigationType);
      _submitting(false);
    }
  }

  final formGlobalKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    // log(_controller.moisturesensors!.toString());
    return GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
            backgroundColor: Colors.white,
            appBar: customAppBar("addIrrigation".tr, isNote: true),
            bottomNavigationBar: Padding(
              padding: const EdgeInsets.all(20),
              child: SafeArea(
                child: Obx(() => SizedBox(
                    height: 45,
                    child: _submitting.value
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : MLButton(
                            onTap: _submit,
                            text: "Submit".tr,
                          ))),
              ),
            ),
            body: Obx(
              () => _irrigationController.dropdownLoding.value
                  ? const Center(
                      child: LoadingBox(),
                    )
                  : Form(
                      key: formGlobalKey,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 8),
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              const SizedBox(
                                height: 10,
                              ),
                              DropdownButtonFormField2(
                                // value: "Please Select",
                                decoration: InputDecoration(
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                  label: requiredField('Select Your Farm'),

                                  isDense: true,
                                  //  contentPadding: EdgeInsets.only(left: 10),
                                  border: blueOutlineinputborder(),
                                  enabledBorder: blueOutlineinputborder(),
                                  focusedBorder: blueOutlineinputborder(),
                                  errorBorder: blueOutlineinputborder(),
                                  disabledBorder: blueOutlineinputborder(),
                                ),
                                isExpanded: true,
                                // hint: Text(
                                //   'Select Your Farm'.tr,
                                //   style: TextStyle(fontSize: 14),
                                // ),
                                items: _controller.moisturesensors!
                                    .map((item) => DropdownMenuItem(
                                          value: item,
                                          child: Text(
                                            item['farmBlockName'].toString(),
                                            style: const TextStyle(
                                                //   fontSize: 14,
                                                ),
                                          ),
                                        ))
                                    .toList(),
                                validator: (value) {
                                  if (value == null) {
                                    return 'Please select Farm.'.tr;
                                  }
                                  return null;
                                },
                                onChanged: (value) {
                                  selectedfarm = value;
                                },

                                iconStyleData: const IconStyleData(
                                  icon: Icon(
                                    Icons.arrow_drop_down,
                                    color: Colors.black,
                                  ),
                                  //  iconSize: 30,
                                ),
                                dropdownStyleData: DropdownStyleData(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                              ),
                              const SizedBox(
                                height: 20,
                              ),
                              DropdownButtonFormField2<String>(
                                // value: selectedIrrigationType,
                                decoration: InputDecoration(
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                  label: requiredField(
                                    'selectIrrigationType'.tr,
                                  ),

                                  isDense: true,
                                  // contentPadding: EdgeInsets.all(left: 10),
                                  border: blueOutlineinputborder(),
                                  enabledBorder: blueOutlineinputborder(),
                                  focusedBorder: blueOutlineinputborder(),
                                  errorBorder: blueOutlineinputborder(),
                                  disabledBorder: blueOutlineinputborder(),
                                ),
                                isExpanded: true,
                                items: _irrigationController
                                    .irrigationaDropdownValues
                                    .map<DropdownMenuItem<String>>((item) {
                                  return DropdownMenuItem<String>(
                                    value: item["irrigationId"].toString(),
                                    child: Text(
                                      item['irrigationSystemName'].toString(),
                                      // style: const TextStyle(
                                      //   fontSize: 14,
                                      // ),
                                    ),
                                  );
                                }).toList(),
                                validator: (value) {
                                  if (value == null) {
                                    return "${"Please".tr} ${'selectIrrigationType'.tr}";
                                  }
                                  return null;
                                },
                                onChanged: (value) {
                                  selectedIrrigationType = value ?? '';
                                  if (value == '13') {
                                    setState(() {
                                      _qtyinltr.text = '0';
                                    });
                                  } else {
                                    setState(() {
                                      _qtyinltr.clear();
                                    });
                                  }
                                },
                                iconStyleData: const IconStyleData(
                                  icon: Icon(
                                    Icons.arrow_drop_down,
                                    color: Colors.black,
                                  ),
                                ),

                                dropdownStyleData: DropdownStyleData(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                              const SizedBox(
                                height: 20,
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  requiredField("Date", fontSize: 14),
                                  SizedBox(
                                    width: 200,
                                    child: TextFormField(
                                      validator: (value) {
                                        if (value!.isEmpty) {
                                          return "Date is not be blank".tr;
                                        } else {
                                          return null;
                                        }
                                      },
                                      onTap: () async {
                                        DateTime? pickedDate = await showDatePicker(
                                            context: context,
                                            initialDate: DateTime.now(),
                                            firstDate: DateTime(2023),
                                            //DateTime.now() - not to allow to choose before today.
                                            lastDate: DateTime.now());

                                        if (pickedDate != null) {
                                          //pickedDate output format => 2021-03-10 00:00:00.000
                                          String formattedDate =
                                              DateFormat('dd-MMM-yyyy')
                                                  .format(pickedDate);
                                          String selectedformattedDate =
                                              DateFormat('yyyy-MM-dd')
                                                  .format(pickedDate);
                                          selecteddate.text =
                                              selectedformattedDate;

                                          //formatted date output using intl package =>  2021-03-16
                                          // fromdate.text = formattedDate;
                                        }
                                        setState(() {});
                                      },
                                      readOnly: true,
                                      controller: selecteddate,
                                      decoration: InputDecoration(
                                        // prefix: Text("  "),
                                        // hintText: selecteddate,
                                        hintStyle: const TextStyle(
                                          color: Colors.black,
                                        ),
                                        suffixIcon: const Icon(
                                            Icons.calendar_month_outlined),
                                        isDense: true,
                                        // contentPadding: EdgeInsets.zero,
                                        border: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                              const SizedBox(
                                height: 20,
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  requiredField("From Time", fontSize: 14),
                                  SizedBox(
                                    width: 200,
                                    child: TextFormField(
                                      validator: (value) {
                                        if (value!.isEmpty) {
                                          return "From Time is required".tr;
                                        } else {
                                          return null;
                                        }
                                      },
                                      controller: selectedfromtime,
                                      onTap: () async {
                                        var pickedTime = await showTimePicker(
                                          initialTime: TimeOfDay.now(),
                                          context:
                                              context, //context of current state
                                        );

                                        if (pickedTime != null) {
                                          selectedfromtime.text =
                                              // ignore: use_build_context_synchronously
                                              pickedTime.format(
                                                  context); //output 10:51 PM
                                          setState(() {});
                                        }
                                      },
                                      readOnly: true,
                                      decoration: InputDecoration(
                                        // hintText: selectedfromtime,
                                        suffixIcon: const Icon(
                                            Icons.watch_later_outlined),
                                        isDense: true,
                                        hintStyle: const TextStyle(
                                          color: Colors.black,
                                        ),
                                        //contentPadding: EdgeInsets.zero,
                                        border: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                              const SizedBox(
                                height: 20,
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  requiredField("To Time", fontSize: 14),
                                  SizedBox(
                                    width: 200,
                                    child: TextFormField(
                                      validator: (value) {
                                        if (value!.isEmpty) {
                                          return "To Time is required".tr;
                                        } else {
                                          return null;
                                        }
                                      },
                                      onTap: () async {
                                        var pickedTime = await showTimePicker(
                                          initialTime: TimeOfDay.now(),
                                          context:
                                              context, //context of current state
                                        );

                                        if (pickedTime != null) {
                                          selectedtotime.text =
                                              // ignore: use_build_context_synchronously
                                              pickedTime.format(
                                                  context); //output 10:51 PM
                                          setState(() {});
                                        }
                                      },
                                      controller: selectedtotime,
                                      readOnly: true,
                                      decoration: InputDecoration(
                                        // hintText: selectedtotime,
                                        hintStyle: const TextStyle(
                                          color: Colors.black,
                                        ),
                                        suffixIcon: const Icon(
                                            Icons.watch_later_outlined),
                                        isDense: true,
                                        //contentPadding: EdgeInsets.zero,
                                        border: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                              const SizedBox(
                                height: 20,
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  requiredField("Quantity (In LTR)",
                                      fontSize: 14),
                                  SizedBox(
                                    width: 200,
                                    child: TextFormField(
                                      enabled: selectedIrrigationType == 'Rain'
                                          ? false
                                          : true,
                                      validator: (value) {
                                        if (value!.isEmpty) {
                                          return "Please add quantity".tr;
                                        }
                                        return null;
                                      },
                                      maxLength: 8,
                                      maxLengthEnforcement: MaxLengthEnforcement
                                          .truncateAfterCompositionEnds,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r"^[0-9]+$")),
                                      ],
                                      keyboardType: TextInputType.number,
                                      // readOnly: true,
                                      controller: _qtyinltr,
                                      decoration: InputDecoration(
                                        counterText: "",
                                        suffixIcon: const Icon(Icons.water),
                                        isDense: true,
                                        //contentPadding: EdgeInsets.zero,
                                        border: blueOutlineinputborder(),
                                        enabledBorder: blueOutlineinputborder(),
                                        focusedBorder: blueOutlineinputborder(),
                                        errorBorder: blueOutlineinputborder(),
                                        disabledBorder:
                                            blueOutlineinputborder(),
                                      ),
                                    ),
                                  )
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
            )));
  }
}
