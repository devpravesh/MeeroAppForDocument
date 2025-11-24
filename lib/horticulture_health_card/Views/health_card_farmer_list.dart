import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meerolink/horticulture_health_card/Views/health_card_details.dart';
import 'package:meerolink/horticulture_health_card/controller.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';

class HealthCardFarmerList extends StatefulWidget {
  const HealthCardFarmerList({super.key});

  @override
  State<HealthCardFarmerList> createState() => _HealthCardFarmerListState();
}

class _HealthCardFarmerListState extends State<HealthCardFarmerList> {
  HealthCardController healthCardController = Get.put(HealthCardController());
  @override
  void initState() {
    healthCardController.getListToViewHorticultureHealthCard();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(
        'Horticulture Farmer List'.tr,
      ),
      drawer: Drawer(
        child: MLDrawer(),
      ),
      body: Obx(() {
        if (healthCardController.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        } else if (healthCardController.farmerList.isEmpty) {
          return const Center(
            child: Text('No farmers found.'),
          );
        } else {
          return ListView.builder(
              itemCount: healthCardController.farmerList.length,
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(8.0),
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ListTile(
                    tileColor: Colors.grey.shade100,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    onTap: () async {
                      // Navigate to the details page for the selected farmer
                      Get.to(
                        HealthCardDetails(),
                        arguments: {
                          'farmerId': healthCardController.farmerList[index]
                                  ["farmerId"]
                              .toString(),
                          'farmBlockId': healthCardController.farmerList[index]
                                  ["farmBlockId"]
                              .toString(),
                        },
                      );
                    },
                    title: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${healthCardController.farmerList[index]["farmerName"]}",
                        ),
                        Text(
                          "${healthCardController.farmerList[index]["farmBlockName"]}",
                          style: const TextStyle(
                              fontSize: 14, color: Colors.black87),
                        ),
                      ],
                    ),
                    subtitle: Row(
                      children: [
                        Icon(
                          Icons.call_outlined,
                          size: 20,
                          color: Colors.green.shade700,
                        ),
                        Text(
                            " ${healthCardController.farmerList[index]["mobile"]} "),
                        Icon(
                          Icons.location_on_outlined,
                          size: 20,
                          color: Colors.green.shade700,
                        ),
                        Expanded(
                            child: Text(
                                " ${healthCardController.farmerList[index]["cityName"]} ")),
                      ],
                    ),
                    trailing: CircleAvatar(
                      backgroundColor: Colors.green.shade50,
                      child: const Icon(
                        Icons.arrow_forward_ios_outlined,
                        size: 20,
                        color: kPrimaryColor,
                      ),
                    ),
                  ),
                );
              });
        }
      }),
    );
  }
}
