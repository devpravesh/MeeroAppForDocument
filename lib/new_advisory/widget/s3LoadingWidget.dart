import 'package:meerolink/FPO/widgets/label.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class S3UploadingWidget extends StatelessWidget {
  const S3UploadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          'assets/images/uploadToS3.gif',
          height: Get.height * 0.2,
          width: Get.width * 0.5,
        ),
        const SizedBox(
          height: 15,
        ),
        Label(
          label: 's3Uploading'.tr,
          textAlign: TextAlign.center,
        )
      ],
    );
  }
}
