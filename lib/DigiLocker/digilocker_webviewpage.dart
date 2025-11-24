import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:webview_flutter/webview_flutter.dart';

class DigilockerWebViewScreen extends StatefulWidget {
  final String url;
  const DigilockerWebViewScreen({super.key, required this.url});

  @override
  State<DigilockerWebViewScreen> createState() =>
      _DigilockerWebViewScreenState();
}

class _DigilockerWebViewScreenState extends State<DigilockerWebViewScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    // _controller.runJavaScriptReturningResult("document.title").then((value) {
    //   logger.d(value);
    // });
    return Scaffold(
      appBar: AppBar(
        title: const Text('DigiLocker'),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(); // Navigate back to the previous screen
            },
            child: const Text(
              'Done',
              style: TextStyle(color: kPrimaryColor),
            ),
          )
        ],
      ),
      body: WebViewWidget(controller: _controller),
    );
  }
}
