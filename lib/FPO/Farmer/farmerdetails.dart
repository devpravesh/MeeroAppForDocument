import 'dart:convert';

import 'package:meerolink/FPO/Farmer/widget/farmerdetails.dart';
import 'package:meerolink/FPO/Services/services.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/Material.dart';
import 'package:get/get.dart';

import '../../utils/noDataFound.dart';

class FarmerDetailPageForFPO extends StatelessWidget {
  FarmerDetailPageForFPO({super.key});
  final data = Get.arguments;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar("Farmer Details".tr),
      body: FutureBuilder(
        future: FPOServices().getFarmerDetail(data[0], data[1], data[2]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingBox();
          } else if (snapshot.hasError) {
            return NoDataFound(
              errormsg: snapshot.error.toString(),
            );
          } else {
            final farmer = snapshot.data!.farmer;
            final farmerProductiondata = snapshot.data!.farmerProductionData;
            final farmassets = snapshot.data!.farmassets;
            final farmblock = snapshot.data!.farmBlock;
            final fpo = snapshot.data!.fpo;
            debugPrint(jsonEncode(farmer).toString());
            return FarmerDetailPageWidget(
              farmblock: farmblock ?? [],
              farmassets: farmassets ?? [],
              farmerProductiondata: farmerProductiondata ?? [],
              farmer: farmer!,
              fpo: fpo,
              recType: data[1],
            );
          }
        },
      ),
    );
  }
}
