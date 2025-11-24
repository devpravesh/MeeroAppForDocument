import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NoInternet extends StatelessWidget {
  String? title;
  NoInternet({this.title, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            MLconst.noInternet,
            scale: 6,
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Text(
              //   "Ooops!!!".tr,
              //   style: const TextStyle(fontWeight: FontWeight.bold),
              // ),
              Text(title ?? "Check your internet connection...".tr),
            ],
          )
        ],
      ),
    ));
  }
}
