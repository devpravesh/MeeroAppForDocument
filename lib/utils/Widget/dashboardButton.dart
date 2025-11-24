import 'package:flutter/material.dart';

import '../colors.dart';

class DashboardButton extends StatelessWidget {
  final String? title;
  final IconData? icon;
  final VoidCallback onclick;
  final String image;
  const DashboardButton(
      {super.key, required this.title, this.icon, required this.onclick,required this.image});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        MaterialButton(
          height: 110,
          minWidth: 150,
          onPressed: onclick,
          color: MLColors.newAppBarColor,
          textColor: Colors.white,
          padding: const EdgeInsets.all(16),
          shape: const CircleBorder(),
          child:Image.asset(image,color: Colors.white, height: 50,)
          //  Icon(
          //   icon,
          //   size: 60,
          // ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(title!),
        )
      ],
    );
  }
}
