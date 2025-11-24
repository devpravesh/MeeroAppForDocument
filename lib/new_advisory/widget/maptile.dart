import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'dart:developer' as d;
import 'package:google_maps_flutter/google_maps_flutter.dart';

class DebugTileProvider implements TileProvider {
  final String url;

  DebugTileProvider({required this.url});

  static const int width = 256;
  static const int height = 256;

  @override
  Future<Tile> getTile(int x, int y, int? zoom) async {
    debugPrint("getTile currentZoom $zoom");

    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);

    // final int tileRange = 1 << zoom!;
    // final int invertedY = tileRange - y - 1;

    // Fetch the image from the network
    String _url = '$url/$zoom/$x/$y.png';
    debugPrint(_url);

    // Get network image
    ui.Image image = await getNetworkImage(_url);

    // Define paint with transparency
    final Paint paint = Paint()
      ..color = Colors.black; // Adjust opacity here

    // Draw the image with transparency
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(),
          image.height.toDouble()), // Source rectangle
      Rect.fromLTWH(
          0, 0, width.toDouble(), height.toDouble()), // Destination rectangle
      paint,
    );

    final ui.Picture picture = recorder.endRecording();
    final Uint8List byteData = await picture
        .toImage(width, height)
        .then((ui.Image img) => img.toByteData(format: ui.ImageByteFormat.png))
        .then((ByteData? byteData) => byteData!.buffer.asUint8List());

    return Tile(width, height, byteData);
  }
}

Future<ui.Image> getNetworkImage(String url, {int? width, int? height}) async {
  final http.Response response = await http.get(Uri.parse(url));
  if (response.statusCode == 200) {
    d.log(url);
    final Uint8List data = response.bodyBytes;
    final ui.Codec codec = await ui.instantiateImageCodec(
      data,
      targetWidth: width,
      targetHeight: height,
    );
    final ui.FrameInfo fi = await codec.getNextFrame();
    return fi.image;
  } else {
    throw Exception('Failed to load network image');
  }
}

Future<BitmapDescriptor> createTextMarker(String text) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final textPainter = TextPainter(
    text: TextSpan(
      text: text,
      style: const TextStyle(
        // fontSize: 50,
        color: Colors.black,
        fontWeight: FontWeight.bold,
      ),
    ),
    textDirection: TextDirection.ltr,
  );

  textPainter.layout();
  textPainter.paint(canvas, const Offset(0, 0));

  final picture = recorder.endRecording();
  final image = await picture.toImage(
    textPainter.width.toInt(),
    textPainter.height.toInt(),
  );
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

  return BitmapDescriptor.bytes(byteData!.buffer.asUint8List());
}
