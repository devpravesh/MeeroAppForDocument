import 'package:flutter/material.dart';

import 'constants.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
              child: Image.asset(
            MLconst.clogo,
            scale: 10,
          )),
          // const Text("Welcome to MeeroLink")
        ],
      ),
    );
  }
}
