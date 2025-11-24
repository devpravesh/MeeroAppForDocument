import 'package:flutter/material.dart';

class Label extends StatelessWidget {
  String label;
  Color? color;
  FontWeight? fontWeight;
  FontStyle? fontStyle;
  TextAlign? textAlign;
  double? fontSize;
  TextOverflow? overflow;
  int? maxlines;
  TextDecoration? decoration;

  Label(
      {super.key,
      required this.label,
      this.color,
      this.fontWeight,
      this.fontStyle,
      this.textAlign,
      this.fontSize,
      this.overflow,
      this.maxlines,
      this.decoration});

  @override
  Widget build(BuildContext context) {
    return Text(label,
        maxLines: maxlines,
        textAlign: textAlign ?? TextAlign.start,
        style: TextStyle(
            overflow: overflow,
            fontSize: fontSize ?? 16,
            color: color ?? Colors.black,
            fontWeight: fontWeight ?? FontWeight.w500,
            fontStyle: fontStyle ?? FontStyle.normal,
            decoration: decoration,
            decorationColor: color)
        // GoogleFonts.montserrat(
        //   textStyle:
        //   TextStyle(
        //     overflow: overflow,
        //     fontSize: fontSize ?? 18,
        //     color: color ?? Colors.black,
        //     fontWeight: fontWeight ?? FontWeight.w500,
        //     fontStyle: fontStyle ?? FontStyle.normal,
        //   ),
        // )
        );
  }
}
