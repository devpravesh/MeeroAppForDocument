import 'package:meerolink/frida_server_detection.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:flutter/material.dart';

class TestFrida extends StatefulWidget {
  const TestFrida({super.key});

  @override
  State<TestFrida> createState() => _TestFridaState();
}

class _TestFridaState extends State<TestFrida> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Frida Detection"),
      ),
      body: Center(
        child: MLButton(
          onTap: () {
            // RootJailbreakChecker().checkRootDevice();
            checkForSuspiciousServers();
          },
        ),
      ),
    );
  }
}
