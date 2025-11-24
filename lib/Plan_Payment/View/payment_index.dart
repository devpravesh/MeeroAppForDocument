import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/routes.dart';

import '../../utils/colors.dart';
import '../Controller/payment_controller.dart';

class ListOfPaymentDues extends StatefulWidget {
  const ListOfPaymentDues({super.key});

  @override
  State<ListOfPaymentDues> createState() => _ListOfPaymentDuesState();
}

class _ListOfPaymentDuesState extends State<ListOfPaymentDues> {
  final PlanPaymentController _controller = Get.put(PlanPaymentController());
  // bool showFloatingButton = false;

  @override
  void initState() {
    super.initState();
    _controller.getPendingPaymentListForFarmer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: customAppBar("PaymentDues".tr, action: [
          IconButton(
              onPressed: () async {
                await _controller.getPendingPaymentListForFarmer();
              },
              icon: const Icon(Icons.refresh))
        ]),
        body: RefreshIndicator(
          onRefresh: () async {
            await _controller.getPendingPaymentListForFarmer();
          },
          child: Obx(() {
            if (_controller.isPendingLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            if (_controller.pendingPaymentList.isEmpty) {
              return const Center(child: Text("No pending payments"));
            }

            return ListView.builder(
              itemCount: _controller.pendingPaymentList.length,
              itemBuilder: (context, index) {
                var payment = _controller.pendingPaymentList[index];
                var dayDifference = payment['dayDifference'];
                var buttonColor = (dayDifference != null &&
                        dayDifference >= -1 &&
                        dayDifference <= 7)
                    ? Colors.green
                    : MLColors.newAppBarColor;
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  color: Colors.white,
                  elevation: 10,
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: Colors.black.withOpacity(.1)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Farm Block: ${payment['farmBlockName']}",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "Due Date: ${DateFormat('dd MMM yyyy').format(DateTime.parse(payment['cycleDueDate']))}",
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "Amount Payable: ₹${payment['amountPayable']}",
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: index == 0
                                      ? buttonColor
                                      : Colors.grey.shade400,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: index == 0
                                    ? () {
                                        _controller.openCheckout(
                                            mapDetailID:
                                                payment['mappingDetailId']
                                                    .toString());
                                      }
                                    : null, // Disable button for other indexes
                                child: Text(
                                  "PayNow".tr,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: Obx(
          () => _controller.isPendingLoading.value
              ? const Center(child: SizedBox())
              : (!_controller.hasOverduePayments ||
                      _controller.pendingPaymentList.isEmpty)
                  ? InkWell(
                      onTap: () async {
                        Get.find<DashboardController>().payLaterValue(true);
                        Get.offAllNamed(Routes.dashboard);
                        await Get.find<DashboardController>().getRefreshData();
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 15),
                        width: double.infinity,
                        alignment: Alignment.center,
                        height: 50,
                        decoration: BoxDecoration(
                            color: MLColors.newAppBarColor,
                            borderRadius: BorderRadius.circular(12)),
                        child: Text(
                          _controller.pendingPaymentList.isEmpty
                              ? "GoToHome".tr
                              : 'PayLater'.tr,
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ),
                    )
                  : const SizedBox(),
        ));
  }
}
