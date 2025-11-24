import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../Controller/payment_controller.dart';

class PaymentHistoryPage extends StatefulWidget {
  const PaymentHistoryPage({super.key});

  @override
  State<PaymentHistoryPage> createState() => _PaymentHistoryPageState();
}

class _PaymentHistoryPageState extends State<PaymentHistoryPage> {
  final PlanPaymentController _controller = Get.put(PlanPaymentController());
  bool showFloatingButton = false;

  @override
  void initState() {
    super.initState();
    _controller.getPaymentHistoryForFarmer();
  }

  @override
  Widget build(BuildContext context) {
    logger.d(_controller.paymentHistoryList);

    return Scaffold(
      appBar: customAppBar("PaymentHistory".tr),
      drawer: Drawer(
        child: MLDrawer(),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _controller.getPaymentHistoryForFarmer();
        },
        child: Obx(() {
          if (_controller.isPendingLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_controller.paymentHistoryList.isEmpty) {
            return Center(child: Text("NoPaymentHistoryAvail".tr));
          }

          return ListView.builder(
            itemCount: _controller.paymentHistoryList.length,
            itemBuilder: (context, index) {
              var payment = _controller.paymentHistoryList[index];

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
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${"FarmBlock".tr}: ${payment['farmBlockName'] ?? ""}",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              "Due On: ${payment['cycleDueDateLang'] ?? ""}",
                              style: const TextStyle(fontSize: 14),
                            ),
                            Text(
                              "UPI ID: ${(payment['paymentUPIVPA']) ?? ''}",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 14),
                            ),
                            Text(
                              "RRN: ${payment['paymentRRN'] == null || payment['paymentRRN'] == "" ? '' : payment['paymentRRN']}",
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            "${payment['paymentStatus'] ?? ""}",
                            style: TextStyle(
                                color: payment['paymentStatus'] == 'Success'
                                    ? Colors.green
                                    : Colors.red,
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "₹${payment['amountPayable'] ?? ""}",
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Text(
                            "${payment['paidOnLang'] ?? ""}",
                            style: const TextStyle(fontSize: 14),
                          )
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
    );
  }
}
