// import 'dart:async';
// import 'package:flutter/Material.dart';
// import 'package:get/get.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';

// class ViewCoordsOnMap extends StatelessWidget {
//   ViewCoordsOnMap({Key? key, required this.latlongPoints}) : super(key: key);
//   final RxList latlongPoints;

//   final Completer<GoogleMapController> _controller =
//       Completer<GoogleMapController>();
//   GoogleMapController? mapController;

//   // ignore: non_constant_identifier_names
//   // final FarmerController _fcontroller = Get.find<FarmerController>();
//   Set<Marker> markers = {};
//   @override
//   Widget build(BuildContext context) {
//     List<LatLng> LatlongPoints = [
//       for (var i = 0; i < latlongPoints.length; i++)
//         LatLng(double.parse(latlongPoints[i]['lat']),
//             double.parse(latlongPoints[i]['long'])),
//     ];
//     for (var latlong in latlongPoints) {
//       markers.add(Marker(
//         markerId: MarkerId(latlong['lat'].toString()),
//         position:
//             LatLng(double.parse(latlong['lat']), double.parse(latlong['long'])),
//         icon: BitmapDescriptor.defaultMarker,
//       ));
//     }
//     return Scaffold(
//       appBar: AppBar(
//         iconTheme: const IconThemeData(color: Colors.white),
//         backgroundColor: Colors.green,
//         title: Text(
//           "Google Map".tr,
//           style: const TextStyle(color: Colors.white),
//         ),
//       ),
//       body: GoogleMap(
//         // mapToolbarEnabled: true,

//         myLocationButtonEnabled: false,

//         polygons: {
//           if (LatlongPoints.isNotEmpty)
//             Polygon(
//               fillColor: Colors.transparent,
//               polygonId: const PolygonId('MeeroLink'),
//               points: LatlongPoints,
//               visible: LatlongPoints.isEmpty ? false : true,
//               geodesic: false,
//               strokeWidth: 5,
//               strokeColor: Colors.yellow,
//             ),
//         },
//         zoomControlsEnabled: true,
//         zoomGesturesEnabled: true,
//         scrollGesturesEnabled: true,
//         compassEnabled: true,
//         mapToolbarEnabled: true,
//         mapType: MapType.hybrid,
//         markers: markers,
//         initialCameraPosition: CameraPosition(
//           target: LatLng(double.parse(latlongPoints[0]['lat']),
//               double.parse(latlongPoints[0]['long'])),
//           zoom: 16.4746,
//         ),
//         onMapCreated: (GoogleMapController controller) {
//           _controller.complete(controller);
//           mapController = controller;
//         },
//       ),
//     );
//   }
// }

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../Farmer/Model/farmblockdetailModel.dart';

class ViewCoordsOnMap extends StatelessWidget {
  ViewCoordsOnMap({
    super.key,
    required this.latlongPoints,
    this.allFBCoordinates,
  });

  final RxList latlongPoints;
  final List<AllFBCoordinates>? allFBCoordinates;

  final Completer<GoogleMapController> _controller = Completer();
  GoogleMapController? mapController;

  @override
  Widget build(BuildContext context) {
    // log('Highlight Polygon----$latlongPoints');
    // log('All FB Coordinates----$allFBCoordinates');

    Set<Polygon> polygons = {};
    Set<Marker> markers = {};

    // Convert selected farm block points to LatLng
    List<LatLng> selectedLatLngPoints = latlongPoints
        .map((point) => LatLng(
              double.parse(point['lat']),
              double.parse(point['long']),
            ))
        .toList();

    // Highlight selected polygon in Yellow
    if (selectedLatLngPoints.isNotEmpty) {
      polygons.add(
        Polygon(
          polygonId: const PolygonId("selected_polygon"),
          points: selectedLatLngPoints,
          fillColor: Colors.green.withOpacity(0.3),
          strokeWidth: 5,
          strokeColor: Colors.yellow,
        ),
      );
    }

    // Add all farm block polygons dynamically
    if (allFBCoordinates != null) {
      for (var block in allFBCoordinates!) {
        List<LatLng> polygonPoints = block.fbCoordinate!
            .map((point) => LatLng(
                  double.parse(point.lat!),
                  double.parse(point.long!),
                ))
            .toList();

        if (polygonPoints.length < 3) continue; // Skip if not enough points

        // Check if selected farm block matches this block
        bool isSameBlock =
            _compareCoordinates(selectedLatLngPoints, polygonPoints);

        polygons.add(
          Polygon(
            polygonId: PolygonId(block.farmBlockId.toString()),
            points: polygonPoints,
            fillColor: Colors.grey.withOpacity(0.5),
            strokeWidth: 5,
            strokeColor: isSameBlock ? Colors.yellow : Colors.orange,
          ),
        );

        // Add marker at the centroid of each polygon
        LatLng center = _calculateCentroid(polygonPoints);
        markers.add(
          Marker(
            markerId: MarkerId(block.farmBlockId.toString()),
            position: center,
            icon:
                BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
            // infoWindow: InfoWindow(
            //   title: "${block.farmBlockName}",
            //   snippet: "Acerage: ${block.acerage}\n"
            //       "GPS Area: ${block.areaAsPerGPS}\n"
            //       "Soil Type: ${block.soilType}",
            //   // "Crops: ${block.crops != null && block.crops!.isNotEmpty ? block.crops!.map((crop) => crop.cropName).join(', ') : 'N/A'}",
            //   onTap: () => _showFarmBlockDialog(context, block),
            // ),
            onTap: () => _showFarmBlockDialog(context, block),
          ),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.green,
        title:
            Text("Google Map".tr, style: const TextStyle(color: Colors.white)),
      ),
      body: GoogleMap(
        myLocationButtonEnabled: false,
        zoomControlsEnabled: true,
        zoomGesturesEnabled: true,
        scrollGesturesEnabled: true,
        compassEnabled: true,
        mapToolbarEnabled: true,
        mapType: MapType.hybrid,
        markers: markers,
        polygons: polygons,
        initialCameraPosition: CameraPosition(
          target: selectedLatLngPoints.isNotEmpty
              ? selectedLatLngPoints[0]
              : const LatLng(17.339427, 75.191919), // Default position
          zoom: 17.5,
        ),
        onMapCreated: (GoogleMapController controller) {
          _controller.complete(controller);
          mapController = controller;

          // Move map to selected farm
          if (selectedLatLngPoints.isNotEmpty) {
            Future.delayed(const Duration(milliseconds: 500), () {
              mapController?.animateCamera(
                CameraUpdate.newLatLng(selectedLatLngPoints[0]),
              );
            });
          }
        },
      ),
    );
  }

  /// Show Dialog with Farm Block Details
  void _showFarmBlockDialog(BuildContext context, AllFBCoordinates block) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("farmBlockDetails".tr),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Text("🆔 ID: ${block.farmBlockId}"),
              Text("${'Name'.tr}: ${block.farmBlockName}"),
              Text("${'Acreage :'.tr}: ${block.areaAsPerGPS}"),
              // Text("${'gpsArea'.tr}: ${block.areaAsPerGPS} acres"),
              Text("${'Soil Type : '.tr}: ${block.soilType}"),
              if (block.crops != null && block.crops!.isNotEmpty)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${'crops'.tr} :'),
                    Expanded(
                      child: Text(
                        block.crops!.map((crop) => crop.cropName).join(', '),
                        overflow: TextOverflow
                            .ellipsis, // Prevents text overflow issues
                      ),
                    ),
                  ],
                )
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(), // Close dialog
              child: Text("Close".tr),
            ),
          ],
        );
      },
    );
  }

  /// Calculate the centroid of a polygon to place the marker at the center
  LatLng _calculateCentroid(List<LatLng> points) {
    double latitudeSum = points.fold(0, (sum, p) => sum + p.latitude);
    double longitudeSum = points.fold(0, (sum, p) => sum + p.longitude);
    return LatLng(latitudeSum / points.length, longitudeSum / points.length);
  }

  /// Compare two sets of coordinates to determine if they are the same
  bool _compareCoordinates(List<LatLng> selected, List<LatLng> block) {
    if (selected.length != block.length) return false;

    for (LatLng point in selected) {
      if (!block.any((bPoint) =>
          bPoint.latitude == point.latitude &&
          bPoint.longitude == point.longitude)) {
        return false;
      }
    }
    return true;
  }
}
