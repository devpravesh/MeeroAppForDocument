import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:location/location.dart';
import 'package:maps_toolkit/maps_toolkit.dart' as mp;

class SavedAdvisory extends StatefulWidget {
  const SavedAdvisory({super.key});

  @override
  State<SavedAdvisory> createState() => _SavedAdvisoryState();
}

class _SavedAdvisoryState extends State<SavedAdvisory> {
  var latitude = 0.0;
  var longitude = 0.0;

  Future<LocationData> getCurrentLocation() async {
    Location location = Location();
    final serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      final result = await location.requestService;
      if (result == true) {
        print('Service has been enabled');
      } else {
        throw Exception('GPS service not enabled');
      }
    }

    final locationData = await location.getLocation();
    debugPrint(
        'longitude = ${locationData.longitude}\n latitude = ${locationData.latitude}');

    latitude = locationData.latitude ?? 0.0;
    longitude = locationData.longitude ?? 0.0;
    setState(() {});
    return locationData;
  }

  List<mp.LatLng> mapUtil = [
    mp.LatLng(37.80613560153408, -122.40020882338287),
    mp.LatLng(37.80697214501192, -122.3975480720401),
    mp.LatLng(37.805095869152325, -122.39774823188782),
  ];

  bool checkLocationIfInsidePolygon(mp.LatLng definedPoint) {
    bool result = false;
    //  result
    int isPointonEdgeOrPath = mp.PolygonUtil.locationIndexOnEdgeOrPath(
        definedPoint, mapUtil, true, false, 5);
    bool isPointInside =
        mp.PolygonUtil.containsLocation(definedPoint, mapUtil, false);
    result = isPointonEdgeOrPath != -1 || isPointInside ? true : false;
    //mp.PolygonUtil.containsLocation(definedPoint, mapUtil, false);
    debugPrint('Point Inside : $result');
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar('Saved Advisory List'),
      body: SizedBox(
        height: Get.height,
        width: Get.width,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Label(label: 'Latitude => ${latitude}, Longitude =>${longitude}'),
            MLButton(onTap: () {
              getCurrentLocation();
            }),
            MLButton(
              onTap: () {
                latitude = 0.0;
                longitude = 0.0;
                setState(() {});
              },
              text: 'Reset',
            ),
            GestureDetector(
              onTap: () {
                checkLocationIfInsidePolygon(
                    mp.LatLng(37.80562964442011, -122.39808417856693));
              },
              child: Label(
                label: 'Check inside or outside',
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
