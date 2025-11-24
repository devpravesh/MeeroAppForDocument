import 'package:meerolink/FPO/Services/services.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/Material.dart';
import 'package:get/get.dart';
import '../../utils/noDataFound.dart';
import 'widget/requested_fpo_details.dart';

class RequestedFPODetailPage extends StatelessWidget {
  const RequestedFPODetailPage(
      {super.key, required this.companyId, required this.id});
  final int companyId;
  final int id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar("FPO Details".tr),
      body: FutureBuilder(
        future: FPOServices().getFPODetails(companyId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingBox();
          } else if (snapshot.hasError) {
            return NoDataFound(
              errormsg: snapshot.error.toString(),
            );
          } else {
            final profile = snapshot.data!;
            return RequestedFPODetails(
              profile: profile,
              id: id,
            );
          }
        },
      ),
    );
  }
}
