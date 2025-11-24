//******WORKING PROPERLY*************///

import 'dart:async';
import 'dart:developer' as d;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:url_launcher/url_launcher.dart';

class ImageOnMap extends StatefulWidget {
  final String imageType;
  final List farmCoords;
  final String networkImage;
  final List clusterList;

  const ImageOnMap({
    super.key,
    required this.imageType,
    required this.farmCoords,
    required this.networkImage,
    required this.clusterList,
  });

  @override
  State<ImageOnMap> createState() => _ImageOnMapState();
}

class _ImageOnMapState extends State<ImageOnMap> {
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();
  GoogleMapController? mapController;

  final Set<Polygon> _polygons = {};
  final Set<Circle> _circles = {};
  final Set<Marker> _markers = {};

  TileOverlay? _tileOverlay;

  @override
  void initState() {
    super.initState();
    _addTileOverlay();
    _addFarmPolygon();
    _addCropHealthClusters(); // Add circles and polygons
  }

  void _addTileOverlay() {
    final TileOverlay tileOverlay = TileOverlay(
      zIndex: 1,
      tileOverlayId: const TileOverlayId('tile_overlay_1'),
      tileProvider: _DebugTileProvider(
        imageType: widget.imageType,
        networkImage: widget.networkImage,
      ),
      transparency: 0.1,
    );
    setState(() {
      _tileOverlay = tileOverlay;
    });
  }

  void _addFarmPolygon() {
    final Polygon farmPolygon = Polygon(
      zIndex: 2,
      polygonId: const PolygonId('farm_polygon'),
      points: widget.farmCoords
          .map((ele) =>
              LatLng(double.parse(ele['lat']), double.parse(ele['long'])))
          .toList(),
      strokeColor: const Color(0XFF0000FF),
      strokeWidth: 3,
      fillColor: Colors.blue.withOpacity(0.0),
    );

    setState(() {
      _polygons.add(farmPolygon);
    });
  }

  Future<BitmapDescriptor> createTextMarker(String text) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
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

  void _addCropHealthClusters() async {
    for (var cluster in widget.clusterList) {
      final clusterType = cluster['clusterType'];

      if (clusterType == "Circle") {
        final double latitude = double.parse(cluster["latitude"]);
        final double longitude = double.parse(cluster["longitude"]);
        final LatLng center = LatLng(latitude, longitude);
        final radius = (double.tryParse(cluster['radius']) as double) * 100000;
        final markerIcon = await createTextMarker(cluster['label'].toString());

        // Add circle
        final Circle circle = Circle(
          zIndex: 3,
          circleId: CircleId('circle${cluster['label'] + cluster['latitude']}'),
          center: center,
          radius: radius,
          strokeColor: kcircleColor,
          strokeWidth: 2,
          fillColor: Colors.black.withOpacity(0.0),
        );
        _circles.add(circle);

        // Add marker with label and onTap to show popup
        final Marker marker = Marker(
          zIndex: 4,
          markerId: MarkerId("Label${cluster['label'] + cluster['latitude']}"),
          position: center,
          icon: markerIcon,
          onTap: () {
            _showClusterDetails(context, cluster['label'], center);
          },
        );
        _markers.add(marker);
      } else if (clusterType == "Polygon") {
        final polygonCoordinates = cluster['coordinates'];
        final polygonPoints = polygonCoordinates.map<LatLng>((coordinate) {
          return LatLng(
            double.tryParse(coordinate['latitude'])!,
            double.tryParse(coordinate['longitude'])!,
          );
        }).toList();

        final Polygon polygon = Polygon(
          zIndex: 3,
          polygonId: PolygonId('polygon${cluster['label']}'),
          points: polygonPoints,
          strokeColor: kcircleColor,
          strokeWidth: 2,
          fillColor: Colors.transparent,
        );
        _polygons.add(polygon);

        // Calculate centroid of the polygon
        double centroidLat = 0;
        double centroidLng = 0;
        for (LatLng point in polygonPoints) {
          centroidLat += point.latitude;
          centroidLng += point.longitude;
        }
        centroidLat /= polygonPoints.length;
        centroidLng /= polygonPoints.length;
        final centroid = LatLng(centroidLat, centroidLng);

        // Add marker with onTap to show popup
        final markerIcon = await createTextMarker(cluster['label'].toString());
        final Marker labelMarker = Marker(
          zIndex: 4,
          markerId: MarkerId("Label${cluster['label']}"),
          position: centroid,
          icon: markerIcon,
          onTap: () {
            _showClusterDetails(context, cluster['label'], centroid);
          },
        );
        _markers.add(labelMarker);
      }
    }
    setState(() {});
  }

  void _openGoogleMaps(double latitude, double longitude) async {
    final Uri googleMapsUrl = Uri.parse(
        "https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude");

    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    } else {
      throw "Could not open Google Maps";
    }
  }

  void _showClusterDetails(BuildContext context, String label, LatLng center) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Cluster Details"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Label: $label"),
              Text("Latitude: ${center.latitude}"),
              Text("Longitude: ${center.longitude}"),
            ],
          ),
          actions: [
            InkWell(
                onTap: () {
                  _openGoogleMaps(center.latitude, center.longitude);
                },
                child: const Text(
                  'Get Directions',
                  style: TextStyle(
                      color: Colors.blue, fontWeight: FontWeight.bold),
                )),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Set<TileOverlay> overlays = <TileOverlay>{
      if (_tileOverlay != null) _tileOverlay!,
    };

    return Scaffold(
      appBar: customAppBar(
        widget.imageType == 'processed'
            ? "Crop Health"
            : widget.imageType == 'orthomosaic'
                ? "Orthomosaic"
                : "Crop Vitality",
      ),
      body: GoogleMap(
        tileOverlays: overlays,
        polygons: _polygons,
        circles: _circles,
        markers: _markers,
        buildingsEnabled: true,
        myLocationButtonEnabled: true,
        myLocationEnabled: true,
        mapType: MapType.hybrid,
        zoomControlsEnabled: true,
        zoomGesturesEnabled: true,
        scrollGesturesEnabled: true,
        compassEnabled: true,
        mapToolbarEnabled: true,
        initialCameraPosition: CameraPosition(
          target: LatLng(double.parse(widget.farmCoords[0]['lat']),
              double.parse(widget.farmCoords[0]['long'])),
          zoom: 17,
        ),
        onMapCreated: (GoogleMapController controller) async {
          _controller.complete(controller);
          mapController = controller;
        },
      ),
    );
  }
}

class _DebugTileProvider implements TileProvider {
  final String imageType;
  final String networkImage;

  _DebugTileProvider({
    required this.imageType,
    required this.networkImage,
  });

  static const int width = 256;
  static const int height = 256;

  @override
  Future<Tile> getTile(int x, int y, int? zoom) async {
    debugPrint("getTile currentZoom $zoom");

    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);

    String url = '$networkImage/$zoom/$x/$y.png';
    debugPrint(url);

    // Get network image
    ui.Image image = await getNetworkImage(url);

    // Define paint with transparency
    final Paint paint = Paint()..color = Colors.black; // Adjust opacity here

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
