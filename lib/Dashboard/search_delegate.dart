import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Utils/colors.dart';
import '../utils/Widget/button.dart';
import 'controller/dashboardcontroller.dart';

class CustomSearchDelegate extends SearchDelegate<String> {
  final DashboardController _controller = Get.find<DashboardController>();
  Timer? _debounce; // Timer for debouncing
  Future<List>? _debouncedFuture;
  CustomSearchDelegate();

  @override
  String get searchFieldLabel => "SearchPlaceHolder".tr;

  @override
  TextStyle? get searchFieldStyle => const TextStyle(
        color: Colors.grey,
        fontSize: 16,
      );

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
          _debouncedFuture = null; // Reset the cached future
          showSuggestions(context);
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => Navigator.of(context).pop(),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    _debouncedFuture =
        _controller.getMoistureSensorSearchResult(search: query.trim());

    return FutureBuilder(
      future: _debouncedFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: const TextStyle(fontSize: 16, color: Colors.red),
            ),
          );
        } else if (!snapshot.hasData || (snapshot.data as List).isEmpty) {
          return Center(
            child: Text(
              'No Records Found!!!'.tr,
              style: const TextStyle(fontSize: 18, color: Colors.grey),
            ),
          );
        } else {
          final List searchResults = snapshot.data as List;
          return ListView.builder(
            itemCount: searchResults.length,
            itemBuilder: (context, index) {
              final item = searchResults[index];
              return ListTile(
                title: Text(
                  "${item['salutation'] ?? ""} ${item['firstName'] ?? ""} ${item['lastName'] ?? ""} - ${item['location'] ?? ""}",
                  style: const TextStyle(color: Colors.black),
                ),
                subtitle: Row(
                  children: [
                    const Icon(Icons.location_on_outlined, color: Colors.blue),
                    Text(
                      "${item['farmBlockNameView'] ?? ""} - ${item['nodeName'] ?? ""}",
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                onTap: () {
                  _controller.selectedFarmer = item;
                  _controller.callMoistureSensorData(
                      _controller.selectedFarmer!['gatewayId']);
                  close(context,
                      "${item['firstName'] ?? ""} ${item['lastName'] ?? ""} - ${item['location'] ?? ""}");
                },
              );
            },
          );
        }
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return StatefulBuilder(builder: (context, setState) {
      return Scaffold(
        body: FutureBuilder(
            future: query.isEmpty
                ? _controller
                    .getMoistureSensorSearchResult() // Initial data fetch
                : _controller.getMoistureSensorSearchResult(
                    search: query.trim()), // Search API call
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Error: ${snapshot.error}',
                    style: const TextStyle(fontSize: 16, color: Colors.red),
                  ),
                );
              } else if (!snapshot.hasData || (snapshot.data as List).isEmpty) {
                return Center(
                  child: Text(
                    'No Records Found!!!'.tr,
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                );
              } else {
                final List suggestionList = snapshot.data as List;
                return ListView.builder(
                  itemCount: suggestionList.length,
                  itemBuilder: (context, index) {
                    final item = suggestionList[index];
                    return ListTile(
                      title: Text(
                        "${item['salutation'] ?? ""} ${item['firstName'] ?? ""} ${item['lastName'] ?? ""} - ${item['location'] ?? ""}",
                        style: const TextStyle(color: Colors.black),
                      ),
                      subtitle: Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              color: Colors.blue),
                          Text(
                            "${item['farmBlockNameView'] ?? ""} - ${item['nodeName'] ?? ""}",
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                      onTap: () {
                        _controller.selectedFarmer = item;
                        _controller.callMoistureSensorData(
                            _controller.selectedFarmer!['gatewayId']);
                        close(context,
                            "${item['firstName'] ?? ""} ${item['lastName'] ?? ""} - ${item['location'] ?? ""}");
                      },
                    );
                  },
                );
              }
            }),
        bottomNavigationBar: SizedBox(
          height: 80,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            mainAxisSize: MainAxisSize.max,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (context) {
                        return _buildDistrictFilterSheet();
                      },
                    ).then((value) {
                      setState(
                        () {},
                      );
                    });
                  },
                  child: Stack(
                    children: [
                      Container(
                        height: double.infinity,
                        color: kPrimaryColor,
                        child: Center(
                          child: Text(
                            "district".tr,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      if (_controller.selectedDistrict.value != 0)
                        Positioned(
                          top: 5, // Adjust the position as needed
                          right: 5,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.red, // Badge background color
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 20,
                              minHeight: 20,
                            ),
                            child: const Center(
                              child: Text(
                                '1',
                                style: TextStyle(
                                  color: Colors.white, // Badge text color
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (context) {
                        return _buildCropFilterSheet();
                      },
                    ).then((value) {
                      setState(() {});
                    });
                  },
                  child: Stack(
                    children: [
                      Container(
                        height: double.infinity,
                        color: kSecondaryColor,
                        child: Center(
                          child: Text(
                            "Crop".tr,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      // Conditionally show the badge if _controller.selectedCrop.value != 0
                      if (_controller.selectedCrop.value != 0)
                        Positioned(
                          top: 5, // Adjust the position as needed
                          right: 5,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.red, // Badge background color
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 20,
                              minHeight: 20,
                            ),
                            child: const Center(
                              child: Text(
                                '1',
                                style: TextStyle(
                                  color: Colors.white, // Badge text color
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildDistrictFilterSheet() {
    return StatefulBuilder(builder: (context, setState) {
      return Container(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              Get.locale?.languageCode == "en"
                  ? "${"Select".tr} ${"district".tr}"
                  : "${"district".tr} ${"Select".tr}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // State List
                  if (_controller.stateDistrict?.isEmpty ?? true)
                    Expanded(
                      child: Center(
                        child: Text(
                          'NoStateAvailable'.tr,
                          style:
                              const TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    Expanded(
                        child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _controller.stateDistrict?.length,
                      itemBuilder: (context, stateIndex) {
                        final state = _controller.stateDistrict?[stateIndex];
                        return ListTile(
                          title: Text(state['stateName']),
                          // selectedTileColor: knewBackgroundColor,
                          tileColor:
                              _controller.selectedStateIndex.value == stateIndex
                                  ? knewBackgroundColor
                                  : null,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          // selected:
                          //     _controller.selectedStateIndex.value == stateIndex,
                          onTap: () {
                            setState(() {
                              _controller.selectedDistrict.value = 0;
                              _controller.selectedStateIndex.value = stateIndex;
                            });
                          },
                        );
                      },
                    )),
                  const VerticalDivider(),
                  // District List
                  Expanded(
                    child: Obx(() {
                      log(_controller.selectedStateIndex.value.toString());
                      // Retrieve the selected state using the observable
                      final selectedState = _controller
                          .stateDistrict?[_controller.selectedStateIndex.value];

                      // Ensure the selected state is not null
                      if (selectedState == null ||
                          selectedState['district'] == null) {
                        return Center(
                            child: Text(
                          'NoDistrictAvailable'.tr,
                          style:
                              const TextStyle(fontSize: 16, color: Colors.grey),
                        ));
                      }

                      return ListView.builder(
                        shrinkWrap: true,
                        itemCount: selectedState['district']?.length ?? 0,
                        itemBuilder: (context, districtIndex) {
                          final district =
                              selectedState['district'][districtIndex];

                          return ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            tileColor: _controller.selectedDistrict.value ==
                                    district['districtId']
                                ? kPrimaryAccent // Highlight selected district
                                : null,
                            title: Text(district['districtName']),
                            onTap: () {
                              setState(
                                () {
                                  _controller
                                      .setDistrict(district['districtId']);
                                },
                              );
                            },
                          );
                        },
                      );
                    }),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(
                    width: 100,
                    child: FilterButton(
                      text: "Clear".tr,
                      borderColor: kSecondaryColor,
                      textColor: kSecondaryColor,
                      isFilled: false,
                      onPressed: () {
                        setState(
                          () {
                            _controller.selectedDistrict.value = 0;
                          },
                        );
                        Get.back();
                      },
                    )),
                SizedBox(
                  width: 100,
                  child: MLButton(
                    onTap: () {
                      Get.back();
                    },
                    text: "apply".tr,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  /// Bottom Sheet for Crop Filter
  Widget _buildCropFilterSheet() {
    return StatefulBuilder(builder: (context, setState) {
      return Container(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "Select Crop".tr,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            if (_controller.crops?.isEmpty ?? true)
              Expanded(
                child: Center(
                    child: Text(
                  'NoCropsAvailable'.tr,
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                )),
              )
            else
              Expanded(
                  child: ListView.builder(
                itemCount: _controller.crops?.length ?? 0,
                itemBuilder: (context, index) => ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  tileColor: _controller.selectedCrop.value ==
                          _controller.crops?[index]["cropId"]
                      ? kPrimaryAccent
                      : null,
                  title: Text(_controller.crops?[index]["cropName"]),
                  onTap: () {
                    setState(() {
                      _controller.selectedCrop.value =
                          _controller.crops?[index]["cropId"];
                    });
                  },
                ),
                shrinkWrap: true,
              )),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(
                    width: 100,
                    child: FilterButton(
                      text: "Clear".tr,
                      borderColor: kSecondaryColor,
                      textColor: kSecondaryColor,
                      isFilled: false,
                      onPressed: () {
                        setState(
                          () {
                            _controller.selectedCrop.value = 0;
                          },
                        );
                        Get.back();
                      },
                    )),
                SizedBox(
                    width: 100,
                    child: FilterButton(
                      text: "apply".tr,
                      backgroundColor: kSecondaryColor,
                      onPressed: () {
                        Get.back();
                        // print("Filled button pressed");
                      },
                    )),
              ],
            )
          ],
        ),
      );
    });
  }
}
