import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

import '../../Dashboard/controller/dashboardcontroller.dart';
import '../../FPO/Services/services.dart';
import '../../FPO/widgets/label.dart';
import '../../Farmer/Controller/farmer_controller.dart';
import '../../Farmer/Model/farmer_model.dart';
import '../../FarmerSignUp/Model/fpo_model.dart';
import '../../utils/Drawers/MLDrawer.dart';
import '../../utils/Widget/button.dart';
import '../../utils/Widget/loading.dart';
import '../../utils/colors.dart';
import '../../utils/constants.dart';

class CompanySoilTestMapping extends StatefulWidget {
  const CompanySoilTestMapping({super.key});

  @override
  State<CompanySoilTestMapping> createState() => _CompanySoilTestMappingState();
}

class _CompanySoilTestMappingState extends State<CompanySoilTestMapping> {
  final TextEditingController fpoSearchController = TextEditingController();
  final TextEditingController farmerSearchController = TextEditingController();

  // final FarmerController _farmerController = Get.find<FarmerController>();
  final FarmerController farmerController = FarmerController();
  List<FpoModel> fpoList = [];
  var farmerList = [];
  var fpoId;
  var farmerId;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    fpoList = await FPOServices().getFPOListDropDown();
    farmerList = await FarmerController().getAllFarmerList();
    setState(() {}); // Trigger UI update after data is loaded
  }

  @override
  Widget build(BuildContext context) {
    // log('Farmer List ------${_farmerController.farmerlist}');
    log('Company Id----${Get.find<DashboardController>().companyId}');

    return Scaffold(
      appBar: customAppBar("Soil Test Mapping".tr),
      drawer: Drawer(
        child: MLDrawer(),
      ),
      body: fpoList.isEmpty
          ? const LoadingBox() // Show loading until data is fetched
          : Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        TypeAheadFormField(
                          keepSuggestionsOnLoading: true,
                          textFieldConfiguration: TextFieldConfiguration(
                            controller: fpoSearchController,
                            decoration: InputDecoration(
                              border: blueOutlineinputborder(),
                              focusedBorder: blueOutlineinputborder(),
                              enabledBorder: blueOutlineinputborder(),
                              suffixIcon: fpoSearchController.text.isNotEmpty
                                  ? InkWell(
                                      onTap: () {
                                        fpoSearchController.clear();
                                        fpoId = null;
                                      },
                                      child: const Icon(Icons.clear),
                                    )
                                  : const Icon(Icons.arrow_drop_down_sharp,
                                      size: 25),
                              isDense: true,
                              hintStyle: const TextStyle(color: Colors.black),
                              hintText: "Select FPO",
                            ),
                          ),
                          suggestionsCallback: (pattern) {
                            return fpoList.where((item) => item.title!
                                .toLowerCase()
                                .contains(pattern.toLowerCase()));
                          },
                          itemBuilder: (context, suggestion) {
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                suggestion.title!,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w500),
                              ),
                            );
                          },
                          onSuggestionSelected: (suggestion) {
                            fpoId = suggestion.companyId;
                            fpoSearchController.text = suggestion.title!;
                          },
                        ),
                        const SizedBox(height: 20),
                        // TypeAheadFormField(
                        //   keepSuggestionsOnLoading: true,
                        //   textFieldConfiguration: TextFieldConfiguration(
                        //     controller: farmerSearchController,
                        //     decoration: InputDecoration(
                        //       border: blueOutlineinputborder(),
                        //       focusedBorder: blueOutlineinputborder(),
                        //       enabledBorder: blueOutlineinputborder(),
                        //       suffixIcon: farmerSearchController.text.isNotEmpty
                        //           ? InkWell(
                        //               onTap: () {
                        //                 farmerSearchController.clear();
                        //                 farmerId = null;
                        //               },
                        //               child: const Icon(Icons.clear),
                        //             )
                        //           : const Icon(Icons.arrow_drop_down_sharp,
                        //               size: 25),
                        //       isDense: true,
                        //       hintStyle: const TextStyle(color: Colors.black),
                        //       hintText: "Select Farmer",
                        //     ),
                        //   ),
                        //   suggestionsCallback: (pattern) {
                        //     return farmerList.where((item) => item.firstName!
                        //         .toLowerCase()
                        //         .contains(pattern.toLowerCase()));
                        //   },
                        //   itemBuilder: (context, suggestion) {
                        //     return Padding(
                        //       padding: const EdgeInsets.all(8.0),
                        //       child: Text(
                        //         '${suggestion.firstName!} ${suggestion.lastName!}',
                        //         style: const TextStyle(
                        //             fontWeight: FontWeight.w500),
                        //       ),
                        //     );
                        //   },
                        //   onSuggestionSelected: (suggestion) {
                        //     farmerId = suggestion.farmerId;
                        //     farmerSearchController.text =
                        //         '${suggestion.firstName!} ${suggestion.lastName!}';
                        //   },
                        // ),

                        TypeAheadFormField<FarmerModel>(
                          validator: (value) {
                            if (value != null) {
                              return null;
                            } else {
                              return 'PleaseSelectFarmer'.tr;
                            }
                          },
                          textFieldConfiguration: TextFieldConfiguration(
                            controller: farmerController
                                .searchStringController, // Use a TextEditingController to manage text
                            decoration: InputDecoration(
                                focusedErrorBorder: blueOutlineinputborder(),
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
                                            color: Colors.red, fontSize: 20))
                                  ],
                                ),
                                isDense: true,
                                suffixIcon: farmerController
                                        .searchStringController.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          farmerController
                                              .searchStringController
                                              .clear(); // Clear the text in the controller
                                          // controller.
                                          farmerId =
                                              0; // Optionally, reset the farmerId
                                          // controller.farmerBlockList
                                          //     .clear(); // Optionally, clear the farmer block list
                                          // setState(
                                          //     () {}); // Trigger UI update
                                        },
                                      )
                                    : null),
                          ),
                          suggestionsCallback: (pattern) async {
                            farmerController.getAllFarmerList(
                                searchName: farmerController
                                    .searchStringController.text);
                            // You can handle searching and fetching results here if you prefer live search
                            return farmerList.where((item) {
                              return '${item.salutation} ${item.firstName} ${item.lastName}'
                                  .toLowerCase()
                                  .contains(pattern.toLowerCase());
                            }).cast<FarmerModel>();
                          },
                          itemBuilder: (context, FarmerModel suggestion) {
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
                          onSuggestionSelected: (FarmerModel selectedFarmer) {
                            print('farmer id is ${selectedFarmer.farmerId}');
                            // controller.farmerBlockList.clear();
                            farmerId = selectedFarmer.farmerId ?? 0;

                            // Set the selected farmer's full name in the TextField
                            farmerController.searchStringController.text =
                                '${selectedFarmer.salutation} ${selectedFarmer.firstName} ${selectedFarmer.lastName}';

                            // setState(() {
                            //   _controller.getFarmBlockList(
                            //       farmerId: selectedFarmer.farmerId ?? 0);
                            // });
                          },
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),

                  MLButton(
                    onTap: () async {
                      if (_formKey.currentState!.validate()) {
                        if (fpoId == null && farmerId == null) {
                          Fluttertoast.showToast(
                              msg: "Please select both FPO and Farmer");
                        } else if (fpoId == null) {
                          Fluttertoast.showToast(msg: "Please select FPO");
                        } else if (farmerId == null) {
                          Fluttertoast.showToast(msg: "Please select Farmer");
                        } else {
                          // Call fpoFarmerMapping and get response
                          await FPOServices().fpoFarmerMapping(
                            farmerId: farmerId.toString(),
                            fpoId: fpoId.toString(),
                          );

                          // Show the message from the API response
                          // Fluttertoast.showToast(
                          //   msg: response,
                          //   toastLength: Toast.LENGTH_SHORT,
                          //   gravity: ToastGravity.BOTTOM,
                          // );

                          // Clear selections after submission and update UI
                          setState(() {
                            fpoId = null;
                            farmerId = null;
                            fpoSearchController.clear();
                            farmerSearchController.clear();
                          });
                        }
                      }
                    },
                    text: "Submit",
                  )

                  // MLButton(
                  //   onTap: () async {
                  //     if (_formKey.currentState!.validate()) {
                  //       if (fpoId == null && farmerId == null) {
                  //         Fluttertoast.showToast(
                  //             msg: "Please select both FPO and Farmer");
                  //       } else if (fpoId == null) {
                  //         Fluttertoast.showToast(msg: "Please select FPO");
                  //       } else if (farmerId == null) {
                  //         Fluttertoast.showToast(msg: "Please select Farmer");
                  //       } else {
                  //         // Call fpoFarmerMapping and get response
                  //         var response = await FPOServices().fpoFarmerMapping(
                  //           farmerId: farmerId.toString(),
                  //           fpoId: fpoId.toString(),
                  //         );

                  //         // Show the message from the API response
                  //         Fluttertoast.showToast(
                  //           msg: response.data['msg'],
                  //           toastLength: Toast.LENGTH_SHORT,
                  //           gravity: ToastGravity.BOTTOM,
                  //         );

                  //         // Clear selections after submission
                  //         fpoId = null;
                  //         farmerId = null;
                  //         fpoSearchController.clear();
                  //         farmerSearchController.clear();
                  //       }
                  //     }
                  //   },
                  //   text: "Submit",
                  // ),
                ],
              ),
            ),
    );
  }
}
