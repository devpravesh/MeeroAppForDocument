import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

import '../colors.dart';
import 'general_bottom_sheet.dart';

class DialogUtils {
  static Future displayToast(String message) {
    Fluttertoast.cancel();
    return Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.TOP,
        timeInSecForIosWeb: 2,
        backgroundColor: Colors.green[300],
        // backgroundColor: ColorUtils.secondaryColor,
        textColor: Colors.white,
        fontSize: 14);
  }

  /// General Purpose Bottom Sheet
  static Future<bool> generalBottomSheet({
    required BuildContext context,
    required String title,
    required Widget subTitle,
    required String acceptButtonTitle,
    required String rejectButtonTitle,
    required Function acceptButtonClick,
    required Function rejectButtonClick,
    Widget? content,
  }) async {
    return await showModalBottomSheet(
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
            context: context,
            isScrollControlled: true,
            isDismissible: false,
            enableDrag: false,
            builder: (context) {
              return WillPopScope(
                onWillPop: () async => true,
                child: GeneralBottomSheet(
                  content: content,
                  title: title,
                  subTitle: subTitle,
                  acceptButtonTitle: acceptButtonTitle,
                  rejectButtonTitle: rejectButtonTitle,
                  acceptButtonClick: acceptButtonClick,
                  rejectButtonClick: rejectButtonClick,
                ),
              );
            }) ??
        false;
  }

  /// SnackBar
  static SnackbarController getsuccesssnack(dynamic msg) => Get.snackbar(
        "Success".tr,
        "$msg",
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
        backgroundColor: MLColors.green,
        icon: const Icon(
          CupertinoIcons.checkmark_alt_circle,
          color: MLColors.green,
        ),
      );
  static SnackbarController getwarningsnack(dynamic msg) => Get.snackbar(
        "Ooops!!!".tr,
        "$msg",
        duration: const Duration(seconds: 5),
        colorText: Colors.black,
        backgroundColor: kWarninngColor,
        icon: const Icon(
          CupertinoIcons.exclamationmark_octagon,
        ),
      );
}
