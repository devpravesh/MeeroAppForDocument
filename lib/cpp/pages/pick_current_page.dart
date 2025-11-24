import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/utils.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../utils/constants.dart';

class PickLocationPage extends StatefulWidget {
  final double? initialLat;
  final double? initialLng;

  const PickLocationPage({super.key, this.initialLat, this.initialLng});

  @override
  State<PickLocationPage> createState() => _PickLocationPageState();
}

class _PickLocationPageState extends State<PickLocationPage> {
  GoogleMapController? _mapController;
  LatLng? _pickedLocation;

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  Future<void> _determinePosition({bool moveCamera = true}) async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    setState(() {
      _pickedLocation = LatLng(
        widget.initialLat ?? position.latitude,
        widget.initialLng ?? position.longitude,
      );
    });

    if (moveCamera && _mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(position.latitude, position.longitude),
          16,
        ),
      );
    }
  }

  void _onMapTap(LatLng position) {
    setState(() {
      _pickedLocation = position;
    });
  }

  void _onDone() {
    if (_pickedLocation != null) {
      Navigator.pop(context, _pickedLocation);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(
        "chooseOnMap".tr,
        action: [
          TextButton(
            onPressed: _onDone,
            child: Text(
              "Done".tr,
              style: const TextStyle(color: Colors.white),
            ),
          )
        ],
      ),
      body: Stack(
        children: [
          _pickedLocation == null
              ? const Center(child: CircularProgressIndicator())
              : GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _pickedLocation!,
                    zoom: 16,
                  ),
                  onMapCreated: (controller) {
                    _mapController = controller;
                    if (_pickedLocation != null) {
                      _mapController!.animateCamera(
                        CameraUpdate.newLatLngZoom(_pickedLocation!, 16),
                      );
                    }
                  },
                  markers: {
                    Marker(
                      markerId: const MarkerId("picked"),
                      position: _pickedLocation!,
                    ),
                  },
                  onTap: _onMapTap,
                  myLocationEnabled: true, // ✅ Blue dot
                  myLocationButtonEnabled:
                      false, // ❌ Disable default Google button
                ),

          // ✅ Custom "Go to Current Location" button
          Positioned(
            bottom: 20,
            left: 20,
            child: FloatingActionButton(
              backgroundColor: Colors.white,
              child: const Icon(Icons.my_location, color: Colors.blue),
              onPressed: () async {
                await _determinePosition(moveCamera: true);
              },
            ),
          ),
        ],
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:get/utils.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';

// import '../../utils/constants.dart';

// class PickLocationPage extends StatefulWidget {
//   final double? initialLat;
//   final double? initialLng;

//   const PickLocationPage({super.key, this.initialLat, this.initialLng});

//   @override
//   State<PickLocationPage> createState() => _PickLocationPageState();
// }

// class _PickLocationPageState extends State<PickLocationPage> {
//   GoogleMapController? _mapController;
//   LatLng? _pickedLocation;

//   @override
//   void initState() {
//     super.initState();
//     _determinePosition();
//   }

//   Future<void> _determinePosition() async {
//     bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (!serviceEnabled) return;

//     LocationPermission permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//       if (permission == LocationPermission.denied) return;
//     }
//     if (permission == LocationPermission.deniedForever) return;

//     Position position = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.high);

//     setState(() {
//       _pickedLocation = LatLng(
//         widget.initialLat ?? position.latitude,
//         widget.initialLng ?? position.longitude,
//       );
//     });
//   }

//   void _onMapTap(LatLng position) {
//     setState(() {
//       _pickedLocation = position;
//     });
//   }

//   void _onDone() {
//     if (_pickedLocation != null) {
//       Navigator.pop(context, _pickedLocation);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: customAppBar(
//         "Pick Location".tr,
//         action: [
//           TextButton(
//             onPressed: _onDone,
//             child: Text(
//               "Done".tr,
//               style: TextStyle(color: Colors.white),
//             ),
//           )
//         ],
//       ),
//       // AppBar(
//       //   title: const Text("Pick Location"),
//       //   actions: [
//       //     TextButton(
//       //       onPressed: _onDone,
//       //       child: const Text(
//       //         "Done",
//       //         style: TextStyle(color: Colors.white),
//       //       ),
//       //     )
//       //   ],
//       // ),

//       body: _pickedLocation == null
//           ? const Center(child: CircularProgressIndicator())
//           : GoogleMap(
//               initialCameraPosition: CameraPosition(
//                 target: _pickedLocation!,
//                 zoom: 16,
//               ),

//               onMapCreated: (controller) {
//                 _mapController = controller;
//               },
//               markers: _pickedLocation != null
//                   ? {
//                       Marker(
//                         markerId: const MarkerId("picked"),
//                         position: _pickedLocation!,
//                       ),
//                     }
//                   : {},
//               onTap: _onMapTap,
//               myLocationEnabled: true,
//               myLocationButtonEnabled: true,
//             ),
//     );
//   }
// }
