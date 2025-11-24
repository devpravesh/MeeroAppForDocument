import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:meerolink/utils/colors.dart';

import '../../Dashboard/controller/dashboardcontroller.dart';
import '../../FPO/Services/services.dart';
import '../../FarmerSignUp/Model/fpo_model.dart';
import '../../FarmerSignUp/Model/maapped_fpo_faarmer_list.dart';
import '../../utils/Drawers/MLDrawer.dart';
import '../../utils/Widget/button.dart';
import '../../utils/Widget/loading.dart';
import '../../utils/constants.dart';
import '../../utils/noDataFound.dart';

class FPOSoilFarmerMapping extends StatefulWidget {
  const FPOSoilFarmerMapping({super.key});

  @override
  State<FPOSoilFarmerMapping> createState() => _FPOSoilFarmerMappingState();
}

class _FPOSoilFarmerMappingState extends State<FPOSoilFarmerMapping> {
  final TextEditingController fpoSearchController = TextEditingController();
  final TextEditingController farmerSearchController = TextEditingController();

  // final FarmerController _farmerController = Get.find<FarmerController>();
  // final FarmerController _farmerController = FarmerController();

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
    // farmerList = await FarmerController().getAllFarmerList();
    setState(() {}); // Trigger UI update after data is loaded
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar("soilTestMapping".tr),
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
                  Container(
                    color: MLColors.whiteColor,
                    child: Column(children: [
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
                                  suffixIcon: fpoSearchController
                                          .text.isNotEmpty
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
                                  hintStyle:
                                      const TextStyle(color: Colors.black),
                                  hintText: "Select FPO".tr,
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
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                      MLButton(
                        onTap: () async {
                          if (_formKey.currentState!.validate()) {
                            if (fpoId == null) {
                              Fluttertoast.showToast(
                                  msg: "Please select FPO".tr);
                            } else {
                              // Call fpoFarmerMapping and get response
                              await FPOServices().fpoFarmerMapping(
                                farmerId: Get.find<DashboardController>()
                                    .farmerId
                                    .toString(), //farmerId.toString(),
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
                                // farmerSearchController.clear();
                              });
                            }
                          }
                        },
                        text: "Submit".tr,
                      ),
                      const SizedBox(
                        height: 30,
                      ),
                    ]),
                  ),
                  Expanded(
                    child: FutureBuilder<List<MappedFPOFarmerModel>>(
                      future: FPOServices().getCompanyFarmerSoilTestMapping(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const LoadingBox();
                        } else if (snapshot.hasError) {
                          return NoDataFound(
                            errormsg: snapshot.error.toString(),
                          );
                        } else if (snapshot.hasData) {
                          var fpoList = snapshot.data!;

                          if (fpoList.isEmpty) {
                            return NoDataFound(
                              errormsg: "No data available.".tr,
                            );
                          } else {
                            return ListView.builder(
                              shrinkWrap: true,
                              itemCount: fpoList.length,
                              itemBuilder: (context, index) {
                                var fpoItem = fpoList[index];

                                return fpoItem.title == null
                                    ? const SizedBox()
                                    : Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: ListTile(
                                          tileColor: Colors.grey.shade100,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          leading: CircleAvatar(
                                            backgroundImage: NetworkImage(
                                                '${fpoItem.avatar}'),
                                          ),
                                          title: Text(
                                            fpoItem.title!,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                          subtitle: Text(
                                            fpoItem.location!,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      );
                              },
                            );
                          }
                        } else {
                          return Text("Something went wrong!".tr);
                        }
                      },
                    ),
                  )
                ],
              ),
            ),
    );
  }
}
