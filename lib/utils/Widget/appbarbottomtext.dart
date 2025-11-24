import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../colors.dart';

class AppBarBottomText extends StatelessWidget {
  const AppBarBottomText({
    required this.text,
    this.text1 = "",
    this.height = 40,
    this.design =
        AppBarDesign.greenDesign, // Set a default design value if needed.
    Key? key,
  }) : super(key: key);

  final String text;
  final String text1;
  final double height;
  final AppBarDesign design;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: BorderRadius.circular(_borderRadius()),
      ),
      height: height,
      width: Get.width,
      child: Padding(
          padding: const EdgeInsets.only(left: 8.0), child: textalignment()),
    );
  }

  textalignment() {
    switch (design) {
      case AppBarDesign.greenDesignwithTextRow:
        return Padding(
          padding: const EdgeInsets.only(right: 10, left: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                text,
                style: _getTextStyle(),
              ),
              Text(
                text1,
                style: _getTextStyle(),
              ),
            ],
          ),
        );
      default:
        return Center(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              text,
              style: _getTextStyle(),
            ),
          ),
        );
    }
  }

  Color _getBackgroundColor() {
    switch (design) {
      case AppBarDesign.greenDesign:
        return MLColors.lightBlueColor;
      case AppBarDesign.greenDesignwithTextRow:
        return MLColors.lightBlueColor;
      case AppBarDesign.greenDesignWithRoundedBorder:
        return MLColors.lightBlueColor;
      default:
        return Colors.transparent; // Return a default background color here.
    }
  }

  TextStyle _getTextStyle() {
    switch (design) {
      case AppBarDesign.greenDesign:
        return const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
        );
      case AppBarDesign.greenDesignWithRoundedBorder:
        return const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
        );
      default:
        return const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ); // Return a default text style here.
    }
  }

  double _borderRadius() {
    switch (design) {
      case AppBarDesign.greenDesignWithRoundedBorder:
        return 12;
      // Add more cases for other designs if needed.
      default:
        return 0; // Return a default background color here.
    }
  }
}

enum AppBarDesign {
  transparentDesign,
  greenDesign,
  greenDesignwithTextRow,
  greenDesignWithRoundedBorder
  // Add more design variants as needed.
}
