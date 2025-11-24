import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class AdminDashboard extends StatelessWidget {
  AdminDashboard({
    super.key,
  });
  final _controller = Get.find<DashboardController>();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Center(
            child: Text(
                "${'Welcome'.tr} ${_controller.salutaion + " " + _controller.firstname + " " + _controller.lastname}")),
        Lottie.asset("assets/images/welcome.json"),
      ],
    );
  }
}
