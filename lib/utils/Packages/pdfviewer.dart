import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:share_plus/share_plus.dart';

class PDFViewerPage extends StatelessWidget {
  final String pdfAssetPath; // Replace with the path to your PDF file

  const PDFViewerPage({super.key, required this.pdfAssetPath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Viewer'),
        actions: [
          IconButton(
              onPressed: () {
                Share.shareXFiles([XFile(pdfAssetPath)]);
              },
              icon: const Icon(CupertinoIcons.share))
        ],
      ),
      body: PDFView(
        filePath: pdfAssetPath, // Provide the path to your PDF file
        enableSwipe: true, // Enable or disable swipe to change pages
        swipeHorizontal: true, // Swipe horizontally to change pages
      ),
    );
  }
}
