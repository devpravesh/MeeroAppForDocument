import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PoweredBy extends StatelessWidget {
  const PoweredBy({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade200,
      height: 70,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text("PoweredBy".tr),
          const SizedBox(
            width: 5,
          ),
          Image.asset(
            "assets/images/ncdexlogo.png",
            scale: 2.5,
          ),
        ],
      ),
    );
  }
}
