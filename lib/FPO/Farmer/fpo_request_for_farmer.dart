import 'package:meerolink/FPO/Farmer/widget/requested_fpo_card.dart';
import 'package:meerolink/FPO/Models/pendingfporequestforfarmer.dart';
import 'package:meerolink/FPO/Services/services.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/Widget/loading.dart';
import '../../utils/noDataFound.dart';

class FPORequest extends StatelessWidget {
  const FPORequest({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar("FPO Requests".tr),
      drawer: Drawer(
        child: MLDrawer(),
      ),
      body: FutureBuilder<PendindFpoRequestForFarmerModel>(
        future: FPOServices().getPendingFPORequestForFarmer(),
        builder:
            (context, AsyncSnapshot<PendindFpoRequestForFarmerModel> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingBox();
          } else if (snapshot.connectionState == ConnectionState.done) {
            if (snapshot.data == null) {
              return NoDataFound(
                errormsg: "No Records Found!!!".tr,
              );
            } else if (snapshot.hasError) {
              return NoDataFound(
                errormsg: snapshot.error.toString(),
              );
            } else if (snapshot.hasData) {
              var snaps = snapshot.data!.farmer!;
              return ListView.builder(
                itemCount: snaps.length,
                itemBuilder: (context, index) {
                  var snap = snaps[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 15),
                    child: RequestedFPOCard(snap: snap),
                  );
                },
              );
            } else {
              return Text("Something Went Wrong!!!".tr);
            }
          } else {
            return Text("Something Went Wrong!!!".tr);
          }
        },
      ),
    );
  }
}
