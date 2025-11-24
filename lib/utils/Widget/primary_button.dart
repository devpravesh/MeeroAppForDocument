import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'dialog_utils.dart';

///*
/// Common Primary Button
///
class PrimaryButton extends StatelessWidget {
  final Function onClick;
  final String text;
  final double paddingBottom;
  final double paddingTop;
  final double paddingLeft;
  final double paddingRight;
  final int maxLines;
  final bool isPrimary;
  final bool isDisabled;
  final double fontSize;
  final bool customWidth;
  final Color? buttonColor;

  const PrimaryButton({
    Key? key,
    required this.onClick,
    required this.text,
    this.paddingBottom = 40,
    this.maxLines = 1,
    this.fontSize = 20,
    this.paddingTop = 0,
    this.paddingLeft = 90,
    this.paddingRight = 90,
    this.isPrimary = true,
    this.isDisabled = false,
    this.customWidth = false,
    this.buttonColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: EdgeInsets.only(
          left: paddingLeft,
          right: paddingRight,
          bottom: paddingBottom,
          top: paddingTop,
        ),
        // ignore: deprecated_member_use
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                  borderRadius: customWidth
                      ? const BorderRadius.all(Radius.circular(36))
                      : const BorderRadius.all(Radius.circular(5)),
                  side: BorderSide(
                      width: isPrimary ? 0 : 1,
                      style: BorderStyle.solid,
                      color: Colors.transparent)),
              elevation: 0,
              // disabledElevation: 0,
              // focusElevation: 1,
              // highlightElevation: 2,

              disabledBackgroundColor: buttonColor ?? Colors.grey,
              backgroundColor:
                  buttonColor ?? ((isPrimary) ? kPrimaryColor : kDisableColor)),
          onPressed: () async {
            if (!await Utils.checkInternet()) {
              DialogUtils.displayToast("Internet Not Connected".tr);
            } else {
              return onClick();
            }
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: double.minPositive),
            margin: const EdgeInsets.symmetric(vertical: 5),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                maxLines: maxLines,
                overflow: TextOverflow.clip,
                style: TextStyle(color: Colors.white, fontSize: fontSize),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ));
  }
}
