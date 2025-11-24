import 'dart:developer';

import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../utils/constants.dart';

class HeatMap extends StatefulWidget {
  const HeatMap({super.key});

  @override
  State<HeatMap> createState() => _HeatMapState();
}

class _HeatMapState extends State<HeatMap> {
  //To check use dev before url
  late final WebViewController _controller;
  @override
  void initState() {
    _controller = WebViewController()
      ..loadRequest(
        Uri.parse(
            '${MLconst.apiUrl}/heatmap/${Get.find<DashboardController>().userId}/${Get.locale?.languageCode ?? "en"}'),
      );
    _controller.setJavaScriptMode(JavaScriptMode.unrestricted);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    log('${MLconst.apiUrl}/heatmap/${Get.find<DashboardController>().userId}/${Get.locale?.languageCode ?? "en"}');
    return Scaffold(
        appBar: AppBar(
          title:
              Text("HeatMap".tr, style: const TextStyle(color: Colors.white)),
          backgroundColor: MLColors.newAppBarColor,
          iconTheme: const IconThemeData(color: Colors.white),
          centerTitle: true,
        ),
        // drawer: Drawer(
        //   child: MLDrawer(),
        // ),
        body: SafeArea(
            child: WebViewWidget(
          controller: _controller,
        )));
  }
}
