import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../colors.dart';

var toolTipsForNumber = Tooltip(
  triggerMode: TooltipTriggerMode.tap,
  message: 'pleaseEnterNumberInEnglishLanguage'.tr,
  child: const Icon(
    Icons.info,
    color: MLColors.blue,
    size: 20,
  ),
);
toolTipsForExpiryDate(msg) => Tooltip(
      triggerMode: TooltipTriggerMode.tap,
      message: msg,
      child: const Icon(
        Icons.info,
        color: MLColors.blue,
        size: 20,
      ),
    );
