import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meerolink/utils/colors.dart';

class CustomTooltip extends StatelessWidget {
  const CustomTooltip({super.key});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: "pleaseEnterNumberInEnglishLanguage".tr, // Fixed message
      textStyle: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(8),
      ),
      child:
          const Icon(Icons.info_outline, color: kSecondaryColor), // Fixed icon
    );
  }
}
