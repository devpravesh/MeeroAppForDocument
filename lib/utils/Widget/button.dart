// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:async';
import 'package:flutter/Material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../colors.dart';
import '../utils.dart';
import 'dialog_utils.dart';

class Debouncer {
  final int? milliseconds;
  VoidCallback? action;
  Timer? _timer;
  Debouncer({
    this.milliseconds,
  });
  run(VoidCallback action) {
    if (_timer != null) {
      _timer!.cancel();
    }
    _timer = Timer(Duration(milliseconds: milliseconds!), action);
  }
}

// ignore: must_be_immutable
class MLButton extends StatelessWidget {
  final onTap;
  final String? text;
  Color? color;

  MLButton({
    super.key,
    this.text,
    this.color,
    this.onTap,
  });
  Debouncer debouncer = Debouncer(milliseconds: 500);
  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      style: ButtonStyle(
          // elevation: MaterialStateProperty.all<double>(10),
          // shadowColor: MaterialStateProperty.all<Color>(Colors.black),

          backgroundColor: color == null
              ? WidgetStateProperty.all<Color>(
                  onTap != null ? MLColors.newAppBarColor : Colors.grey)
              : WidgetStateProperty.all<Color>(color!),
          foregroundColor: WidgetStateProperty.all<Color>(Colors.white),
          shape: WidgetStateProperty.all<RoundedRectangleBorder>(
              RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  side: BorderSide(
                      color: color == null
                          ? onTap != null
                              ? MLColors.newAppBarColor
                              : Colors.grey
                          // MLColors.activeGreenColor
                          : color!)))),
      onPressed: onTap != null
          ? () async {
              debouncer.run(() async {
                // if (!await Utils.checkInternet()) {
                //   DialogUtils.displayToast("Internet Not Connected".tr);
                // } else {
                return onTap();
                // }
              });
            }
          : null,
      child: SizedBox(
          width: Get.width * 0.6,
          height: Get.height * 0.05,
          child: Center(
              child: Text(
            text ?? "Continue".tr,
            style: const TextStyle(fontSize: 16),
          ))),
    );
  }
}

class RoundedButton extends StatelessWidget {
  final String text;
  final Color backgroundColor;
  final VoidCallback onPressed;

  const RoundedButton({
    super.key,
    required this.text,
    required this.backgroundColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SizedBox(
          width: double.infinity, // Flexible width
          // height: 60,
          child: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(60),
              // fixedSize: Size(200, 60),
              backgroundColor: backgroundColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0),
              ),
            ),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16.0, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

class ListTileButtonWidget extends StatelessWidget {
  const ListTileButtonWidget({
    required this.title,
    required this.subtitle,
    this.ontap,
    super.key,
  });
  final String title;
  final String subtitle;
  final VoidCallback? ontap;
  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: ontap,
      contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      tileColor: MLColors.faintBlueColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      title: Text(
        title,
        style:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
                color: const Color.fromARGB(255, 58, 105, 200),
                borderRadius: BorderRadius.circular(30)),
            child: const Padding(
              padding: EdgeInsets.all(5),
              child: Icon(CupertinoIcons.chevron_forward, color: Colors.white),
            ),
          ),
        ],
      ),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white)),
    );
  }
}

class FilterButton extends StatelessWidget {
  final String text;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;
  final VoidCallback onPressed;
  final bool isFilled; // Determines if the button is filled or outlined

  const FilterButton({
    super.key,
    required this.text,
    this.backgroundColor = kSecondaryColor,
    this.borderColor = kSecondaryColor,
    this.textColor = kSecondaryColor,
    required this.onPressed,
    this.isFilled = true, // Default style is filled
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () async {
        // if (!await Utils.checkInternet()) {
        //   DialogUtils.displayToast("Internet Not Connected");
        // } else {
        return onPressed();
        // }
      },
      style: OutlinedButton.styleFrom(
        backgroundColor: isFilled ? backgroundColor : Colors.transparent,
        foregroundColor: isFilled ? Colors.white : textColor,
        side: isFilled
            ? BorderSide.none
            : BorderSide(color: borderColor, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16.0,
          color: isFilled ? Colors.white : textColor,
        ),
      ),
    );
  }
}
