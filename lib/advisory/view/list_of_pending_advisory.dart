import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../lib copy/Advisory/view/Widgets/advisory_card.dart';
import '../../../lib copy/Advisory/view/index.dart';
import '../../../lib/utils/Drawers/MLDrawer.dart';
import '../../../lib/utils/constants.dart';
import '../controller/advisory_controller.dart';

class PendingAdvisoryList extends StatefulWidget {
  const PendingAdvisoryList({super.key});

  @override
  State<PendingAdvisoryList> createState() => _PendingAdvisoryListState();
}

class _PendingAdvisoryListState extends State<PendingAdvisoryList> {
  final _controller = Get.put(AllAdvisoryController());

  @override
  void initState() {
    _controller.getPendingAdvisory();
    super.initState();
  }

  @override
  void dispose() {
    _controller.pendingAdvisoryResponse.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar("pendingAdvisory".tr),
      drawer: Drawer(
        child: MLDrawer(),
      ),
      body: Obx(() {
        if (_controller.pendingAdvisoryResponse.isEmpty &&
            !_controller.pendingAdvisoryLoading.value) {
          return Center(
            child: Text(
              'noPendingAdvisory'.tr,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          );
        }
        if (_controller.pendingAdvisoryLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView.builder(
            itemCount: _controller.pendingAdvisoryResponse.length,
            itemBuilder: (context, index) {
              // if (index == _controller.pendingAdvisoryResponse.length) {
              //   return const LoadingBox();
              // }
              var data = _controller.pendingAdvisoryResponse[index];
              return AdvisoryCard(
                salutation: data['salutation'] ?? "",
                firstName: data['firstName'] ?? "",
                lastName: data['lastName'] ?? "",
                farmBlockName: data['farmBlockName'] ?? "",
                location: data['location'] ?? "",
                advisoryCount: data['advisoryCount'] ?? "", 
                
                onTap: () {
                  _controller.farmBlockId = data['farmBlockId'];
                  Get.to(() => const AdvisoryIndex())!.then((value) {
                    _controller.getPendingAdvisory();
                  });
                },
              );
            });
      }),
    );
  }
}
