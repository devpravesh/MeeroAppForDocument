import 'package:flutter/Material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../lib copy/Advisory/controller/advisory_controller.dart';
import '../../../lib copy/Advisory/view/Widgets/farmer_card_for_advisory.dart';
import '../../../lib/Farmer/Model/addressModels.dart' as ad;
import '../../../lib copy/Utils/Widget/appbarbottomtext.dart';
import '../../../lib copy/Utils/Widget/button.dart';
import '../../../lib/utils/Drawers/MLDrawer.dart';
import 'advisory_index_for_all.dart';

class AllAdvisory extends StatefulWidget {
  const AllAdvisory({super.key});

  @override
  State<AllAdvisory> createState() => _AllAdvisoryState();
}

class _AllAdvisoryState extends State<AllAdvisory> {
  // final AdvisoryController _controller = Get.find<AdvisoryController>();
  AllAdvisoryController? _controller;
  void controllerInit() {
    if (Get.isRegistered<AllAdvisoryController>()) {
      _controller = Get.find<AllAdvisoryController>();
    } else {
      _controller = Get.put(AllAdvisoryController());
    }
  }

  @override
  void initState() {
    super.initState();
    controllerInit();
    _controller!.getAllAdvisory();
    _controller!.getstate();
  }

  @override
  void dispose() {
    _controller!.allAdvisoryResponse.clear();
    super.dispose();
  }

  final Map<String, String> statusLabels = {
    "All": "All".tr,
    "All Open": "All Open".tr,
    "Registered": "Registered".tr,
    "Viewed by Agronomist": "Viewed by Agronomist".tr,
    "Replied by Agronomist": "Replied by Agronomist".tr,
    "Sent Back to Agronomist": "Sent Back to Agronomist".tr,
    "Closed": "Closed".tr,
    "Archived": "Archived".tr,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("advisories".tr),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (BuildContext context) {
                  return Obx(() => SafeArea(
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: 16,
                            right: 16,
                            top: 16,
                            bottom:
                                MediaQuery.of(context).viewInsets.bottom + 16,
                            // 👆 shifts content above the keyboard
                          ),
                          child: ListView(
                            shrinkWrap: true,
                            // mainAxisSize: MainAxisSize.min,
                            children: [
                              DropdownButtonFormField<String>(
                                value: _controller?.selectedStatus.value,
                                items: statusLabels.keys
                                    .map<DropdownMenuItem<String>>(
                                        (String value) {
                                  return DropdownMenuItem<String>(
                                    value: value, // ✅ Store original value
                                    child: Text(statusLabels[value] ??
                                        value), // ✅ Show translated text
                                  );
                                }).toList(),
                                onChanged: (String? newValue) {
                                  if (newValue != null) {
                                    _controller?.selectedStatus.value =
                                        newValue; // ✅ Store original value
                                  }
                                },
                                decoration: InputDecoration(
                                  labelText: "Status".tr,
                                  focusedBorder: const UnderlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                  child: DropdownButtonFormField(
                                validator: (value) {
                                  if (value == null) {
                                    return "Please select state".tr;
                                  }
                                  return null;
                                },
                                value: _controller!.selectedstate.value,
                                decoration: InputDecoration(
                                  focusedBorder: const UnderlineInputBorder(),
                                  labelText: "selectState".tr,
                                ),
                                items: _controller!.stateResp.isNotEmpty
                                    ? _controller!.stateResp[0].state!
                                        .map<DropdownMenuItem>((value) {
                                        return DropdownMenuItem(
                                          value: value,
                                          child: Text(
                                            value.stateName.toString(),
                                          ),
                                        );
                                      }).toList()
                                    : _controller!.stateResp
                                        .map<DropdownMenuItem>((value) {
                                        return DropdownMenuItem(
                                          value: value.state![0],
                                          child: Text(
                                            value.toString(),
                                          ),
                                        );
                                      }).toList(),
                                onChanged: (value) async {
                                  _controller!.selectedstate.value = value;
                                  await _controller!.getCityAndPincode(
                                      value.stateId.toString());
                                },
                              )),
                              const SizedBox(
                                height: 10,
                              ),
                              SizedBox(
                                child: DropdownButtonFormField(
                                  decoration: InputDecoration(
                                    labelText: "selectCity".tr,
                                    focusedBorder: const UnderlineInputBorder(),
                                  ),
                                  value: _controller!.selectedcity.value,
                                  onChanged: (newValue) {
                                    _controller!.selectedcity.value =
                                        newValue as ad.City;
                                  },
                                  items: _controller!
                                          .cityAndPincodeResp.isNotEmpty
                                      ? _controller!.cityAndPincodeResp[0].city
                                          .map((entry) {
                                          return DropdownMenuItem(
                                            value: entry,
                                            child: Text(entry.cityName),
                                          );
                                        }).toList()
                                      : [],
                                ),
                              ),
                              const SizedBox(
                                height: 10,
                              ),
                              TextFormField(
                                controller: _controller!.searchController,
                                decoration: InputDecoration(
                                  labelText: "Search".tr,
                                  focusedBorder: const UnderlineInputBorder(),
                                  suffixIcon: const Icon(Icons.search),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () =>
                                          _controller!.selectFromDate(context),
                                      child: Container(
                                        padding: const EdgeInsets.all(8.0),
                                        decoration: BoxDecoration(
                                          border:
                                              Border.all(color: Colors.grey),
                                          borderRadius:
                                              BorderRadius.circular(8.0),
                                        ),
                                        child: Text(
                                          _controller!.fromDate.value == null
                                              ? "From Date".tr
                                              : DateFormat('yyyy-MM-dd').format(
                                                  _controller!.fromDate.value!),
                                          style: const TextStyle(
                                              color: Colors.black54),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () =>
                                          _controller!.selectToDate(context),
                                      child: Container(
                                        padding: const EdgeInsets.all(8.0),
                                        decoration: BoxDecoration(
                                          border:
                                              Border.all(color: Colors.grey),
                                          borderRadius:
                                              BorderRadius.circular(8.0),
                                        ),
                                        child: Text(
                                          _controller!.toDate.value == null
                                              ? "To Date".tr
                                              : DateFormat('yyyy-MM-dd').format(
                                                  _controller!.toDate.value!),
                                          style: const TextStyle(
                                              color: Colors.black54),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  FilterButton(
                                    onPressed: () {
                                      _controller!.clearSearch();
                                    },
                                    text: "Clear filter".tr,
                                  ),
                                  FilterButton(
                                    onPressed: () {
                                      _controller!.applyFilter();
                                    },
                                    text: "Filter".tr,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ));
                },
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: MLDrawer(),
      ),
      body: Obx(() {
        if (_controller!.allAdvisoryResponse.isEmpty &&
            !_controller!.allAdvisoryLoading.value) {
          return Center(
            child: Text(
              'noAdvisory'.tr,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          );
        }
        if (_controller!.allAdvisoryLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return Column(
          children: [
            AppBarBottomText(
              text1: "Total Ticket @count".trParams({
                "count": "(${_controller!.totalTicketCount.value})"
              }), //(${_controller!.totalTicketCount.value})"
              text: "Total Farmers @count".trParams(
                  {"count": "(${_controller!.totalFarmerCount.value})"}),
              // .trParams({"qty": "${snap['quantity']}"})
              design: AppBarDesign.greenDesignwithTextRow,
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _controller!.allAdvisoryResponse.length,
                itemBuilder: (context, index) {
                  var data = _controller!.allAdvisoryResponse[index];
                  return FarmerCard(
                    salutation: data['salutation'] ?? "",
                    firstName: data['firstName'] ?? "",
                    lastName: data['lastName'] ?? "",
                    mobile: data['mobile'] ?? "",
                    city: data['cityName'] ?? "",
                    imgURL: data['filePath'] ?? "",
                    tktCount: data['ticketCount'] ?? "",
                    onTap: () async {
                      Get.to(() => AdvisoryIndexForAll(
                              farmerId: data['farmerId'],
                              status: _controller!.selectedStatus.value,
                              searchText: _controller!.searchController.text))!
                          .then((value) {
                        // _controller.getPendingAdvisory();
                      });
                    },
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}
