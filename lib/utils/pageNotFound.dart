import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Page Not Found'.tr),
        centerTitle: true,
      ),
      body: Center(
        child: Image.asset('assets/images/404.png', scale: 6),
      ),
    );
  }
}
