import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/Widget/loading.dart';
import '../../../utils/noDataFound.dart';
import '../../Services/services.dart';
import 'farmerdetails.dart';

class RequestedFarmerDetailPage extends StatelessWidget {
  const RequestedFarmerDetailPage({super.key, required this.farmerId, this.id});

  final int farmerId;
  final int? id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar("Farmer Details".tr),
      body: FutureBuilder(
        future: FPOServices().getFarmerDetail(
            farmerId, "Approved", Get.find<DashboardController>().companyId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingBox();
          } else if (snapshot.hasError) {
            return NoDataFound(
              errormsg: snapshot.error.toString(),
            );
          } else {
            final farmer = snapshot.data!.farmer;
            final fpo = snapshot.data!.fpo;
            return FarmerDetailPageWidget(
              farmer: farmer!,
              fpo: fpo,
              recType: "Approval Request",
              isRequestedFarmer: true,
              id: id,
            );
          }
        },
      ),
    );
  }
}
