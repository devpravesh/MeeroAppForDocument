import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../utils/constants.dart';

class ViewPitOnMap extends StatelessWidget {
  ViewPitOnMap({super.key, this.lat, this.lng});
  dynamic lat;
  dynamic lng;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(
        "viewOnMap".tr,
      ),
      body: GoogleMap(
        mapType: MapType.normal,
        initialCameraPosition: CameraPosition(
          target: LatLng(lat, lng),
          zoom: 15,
        ),
        markers: {
          Marker(
            markerId: const MarkerId("pit_location"),
            position: LatLng(lat, lng),
            infoWindow: InfoWindow(
              // title: "Pit Location",
              snippet: "Lat: $lat, Lng: $lng",
            ),
          ),
        },
        zoomControlsEnabled: true,
      ),
    );
  }
}
