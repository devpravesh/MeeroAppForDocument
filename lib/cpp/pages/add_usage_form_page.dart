import 'package:flutter/material.dart';

import '../../utils/constants.dart';

class AddUsageFormPage extends StatelessWidget {
  const AddUsageFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar("Add Usage"),
      body: const Center(
        child: Text('Form goes here'),
      ),
    );
  }
}
