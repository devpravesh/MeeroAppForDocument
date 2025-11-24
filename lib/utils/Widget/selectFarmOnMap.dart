// ignore: duplicate_ignore
// ignore_for_file: file_names

import 'dart:async';

import 'package:flutter/Material.dart';
import 'package:flutter/cupertino.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../lib/Farmer/Controller/farmer_controller.dart';
import '../constants.dart';

class SelectFarmOnMap extends StatefulWidget {
  const SelectFarmOnMap({super.key});

  @override
  State<SelectFarmOnMap> createState() => SelectFarmOnMapState();
}

class SelectFarmOnMapState extends State<SelectFarmOnMap> {
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();
  GoogleMapController? mapController;
  RxDouble latitude = 0.0.obs;
  RxDouble longitude = 0.0.obs;

  Future<void> getcurrentlatlong() async {
    PermissionStatus status = await Permission.location.request();
    if (status.isGranted) {
      Position position = await Geolocator.getCurrentPosition();
      latitude.value = position.latitude;
      longitude.value = position.longitude;
    } else if (status.isDenied) {
      await Permission.location.request();
    } else if (status.isPermanentlyDenied) {
      openAppSettings();
    }
  }

  @override
  void initState() {
    getcurrentlatlong();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fcontroller.listOfLatLong?.clear();
      _fcontroller.calculatedArea.value = 0.0;
    });

    // _fcontroller.clearlatlongvarible();

    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    // if (mounted) {
    //   _fcontroller.clearlatlongvarible();
    // }
  }

  TextEditingController searchController = TextEditingController();
  LatLng? searchedLocation;

  List<Marker> addedMarkers = [];

  Set<Marker> markers = {};
  // ignore: non_constant_identifier_names
  List<LatLng> LatlongPoints = [];
  final FarmerController _fcontroller = Get.find<FarmerController>();
  int _polygonIdCounter = 1;
  RxBool locationPermissionEnabled = false.obs;
  void permissionCheck() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Showing Toast
      Fluttertoast.showToast(msg: "LocationServicesDisabled".tr);
      return;
    }

    // Check location permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle accordingly
      Fluttertoast.showToast(msg: "LocationPermissionPermanentlyDenied".tr);
      return;
    }

    if (permission == LocationPermission.denied) {
      // Request location permissions
      permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        // Permissions are denied, handle accordingly
        Fluttertoast.showToast(msg: "LocationPermissionDenied".tr);
        return;
      }
    }
    locationPermissionEnabled(true);
  }

  Future getCurrentLocationAndAddMarker() async {
    if (!locationPermissionEnabled.value) {
      permissionCheck();
    }
    Position position = await Geolocator.getCurrentPosition(
        // desiredAccuracy: LocationAccuracy.high,
        );

    getLocationAndAddMarker(LatLng(position.latitude, position.longitude));
  }

  void getLocationAndAddMarker(LatLng latLng) {
    // print("${lat} $long");
    setState(() {
      LatlongPoints.add(LatLng(latLng.latitude, latLng.longitude));
    });
    _fcontroller.getlatlongfromMap(
        latLng.latitude.toString(), latLng.longitude.toString());
    _polygonIdCounter++;
    final newMarker = Marker(
      markerId: MarkerId(latLng.latitude.toString()),
      position: LatLng(latLng.latitude, latLng.longitude),
      icon: BitmapDescriptor.defaultMarker,
    );
    addedMarkers.add(newMarker);
    markers.add(newMarker);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: MLColors.blue,
        title: Text(
          "Google Map".tr,
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextButton.icon(
              onPressed: () {
                _fcontroller.calculateArea();
                Get.back();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              icon: const Icon(Icons.check_sharp),
              label: Text("Done".tr),
            ),
          )
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton.extended(
        foregroundColor: Colors.white,
        backgroundColor: Colors.green,
        onPressed: getCurrentLocationAndAddMarker,
        label: Row(
          children: [
            const Icon(Icons.location_searching),
            const SizedBox(
              width: 10,
            ),
            Text("PickCurrentLocation".tr)
          ],
        ),
      ),
      body: Stack(children: [
        GoogleMap(
          myLocationButtonEnabled: true,
          myLocationEnabled: true,
          // indoorViewEnabled: false,
          onTap: getLocationAndAddMarker,
          polygons: {
            if (LatlongPoints.isNotEmpty)
              Polygon(
                  fillColor: Colors.transparent,
                  polygonId: PolygonId('polygon_id_$_polygonIdCounter'),
                  points: LatlongPoints,
                  visible: LatlongPoints.isEmpty ? false : true,
                  geodesic: false,
                  strokeWidth: 5,
                  strokeColor: Colors.yellow),
          },
          mapType: MapType.hybrid,
          zoomControlsEnabled: true,
          zoomGesturesEnabled: true,
          scrollGesturesEnabled: true,
          compassEnabled: true,
          mapToolbarEnabled: true,
          initialCameraPosition: const CameraPosition(
            target: LatLng(0.0, 0.0), // dummy coordinates
            zoom: 1, // minimal zoom out until we know real location
          ),
          markers: markers,
          onMapCreated: (GoogleMapController controller) async {
            _controller.complete(controller);
            mapController = controller;

            // Get current location only after map is created
            Position position = await Geolocator.getCurrentPosition(
                // desiredAccuracy: LocationAccuracy.high,
                );

            final LatLng userLocation =
                LatLng(position.latitude, position.longitude);

            // Animate camera to current location
            controller.animateCamera(
              CameraUpdate.newCameraPosition(
                CameraPosition(
                  target: userLocation,
                  zoom: 16.0,
                ),
              ),
            );

            // Update state variables if needed
            latitude.value = position.latitude;
            longitude.value = position.longitude;
          },
        ),
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.8),
                  borderRadius: BorderRadius.circular(12)),
              height: 50,
              width: Get.width * 0.8,
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  hintText: 'Enter a location'.tr,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: _searchLocation,
                  ),
                ),
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 5),
            child: SizedBox(
              width: 100,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InkWell(
                    onTap: () {
                      setState(() {
                        LatlongPoints.clear();
                        _fcontroller.listOfLatLong!.clear();
                        markers.clear();
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            const Icon(
                              CupertinoIcons.clear_thick,
                              color: MLColors.blue,
                            ),
                            Text("Clear All".tr)
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: () {
                      setState(() {
                        LatlongPoints.removeLast();
                        _fcontroller.listOfLatLong!.removeLast();
                        _removeLastMarker();
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            const Icon(
                              CupertinoIcons.arrow_turn_up_left,
                              color: MLColors.blue,
                            ),
                            Text("Undo Mark".tr)
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ]),
    );
  }

  void _removeLastMarker() {
    if (addedMarkers.isNotEmpty) {
      final removedMarker = addedMarkers.removeLast();
      setState(() {
        markers.remove(removedMarker);
      });
    }
  }

  Future<void> _searchLocation() async {
    final query = searchController.text;
    if (query.isEmpty) return;

    try {
      List<Location> locations = await locationFromAddress(query);
      logger.d(locations);
      if (locations.isNotEmpty) {
        final searchedLatLng =
            LatLng(locations[0].latitude, locations[0].longitude);
        setState(() {
          searchedLocation = searchedLatLng;
        });
        mapController
            ?.animateCamera(CameraUpdate.newLatLngZoom(searchedLatLng, 15));
      }
    } catch (e) {
      print('Error searching location: $e');
    }
  }
}
