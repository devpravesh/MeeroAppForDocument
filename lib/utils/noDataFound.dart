import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

class NoDataFound extends StatelessWidget {
  const NoDataFound({super.key, this.errormsg});
  final String? errormsg;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            'assets/icons/Empty-pana.svg',
            height: Get.height * 0.35,
          ),
          // .asset(
          //   'assets/images/Nodata.png',
          //   height: Get.height * 0.35,
          // ),
          Column(
            children: [
              // Text(
              //   "Ooops!!!".tr,
              //   style: const TextStyle(fontWeight: FontWeight.bold),
              // ),
              Text(
                errormsg ?? 'Something went wrong'.tr,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
