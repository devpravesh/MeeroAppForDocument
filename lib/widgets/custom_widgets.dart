import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../FPO/widgets/label.dart';
import '../utils/constants.dart';

Widget requiredField(String label, {double? fontSize}) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Label(
        label: label.tr,
        fontSize: fontSize,
        // color: Colors.red,
      ),
      const SizedBox(
        width: 5,
      ),
      redstar
    ],
  );
}

String formatIndianNumber(dynamic number) {
  if (number == null) return '';
  // ignore: unused_local_variable
  int numValue;
  if (number is String) {
    numValue = int.tryParse(number.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  } else if (number is int) {
    numValue = number;
  } else if (number is double) {
    numValue = number.toInt();
  } else {
    return number.toString();
  }
  String amtStr = numValue.toStringAsFixed(0);
  int len = amtStr.length;
  if (len <= 3) return amtStr;
  String lastThree = amtStr.substring(len - 3);
  String rest = amtStr.substring(0, len - 3);
  List<String> parts = [];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '${parts.join(',')},$lastThree';
}

String maskAadharNo(String? aadharNo) {
  if (aadharNo == null || aadharNo.length < 4) return '';
  // Show only last 4 digits, mask the rest
  final maskedLength = aadharNo.length - 4;
  final masked = 'X' * maskedLength;
  return masked + aadharNo.substring(maskedLength);
}
