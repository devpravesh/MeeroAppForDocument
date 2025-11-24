import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/widgets/custom_widgets.dart';

import '../../utils/Widget/imagepicker.dart';
import '../../utils/colors.dart';
import '../../utils/constants.dart';
import '../controller/cpp_controller.dart';
import 'pick_current_page.dart';

class AddPitFormPage extends StatefulWidget {
  final int farmerId;
  final RxString selectedType;

  const AddPitFormPage({
    super.key,
    required this.farmerId,
    required this.selectedType,
  });

  @override
  State<AddPitFormPage> createState() => _AddPitFormPageState();
}

class _AddPitFormPageState extends State<AddPitFormPage> {
  final cppController = Get.put(CppController());
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _longController = TextEditingController();

  double? latitude;
  double? longitude;

  // Future<void> _getCurrentLocation() async {
  //   bool serviceEnabled;
  //   LocationPermission permission;

  //   serviceEnabled = await Geolocator.isLocationServiceEnabled();
  //   if (!serviceEnabled) {
  //     Get.snackbar("Error", "Location services are disabled.");
  //     return;
  //   }

  //   permission = await Geolocator.checkPermission();
  //   if (permission == LocationPermission.denied) {
  //     permission = await Geolocator.requestPermission();
  //     if (permission == LocationPermission.denied) {
  //       Get.snackbar("Error", "Location permission denied.");
  //       return;
  //     }
  //   }

  //   if (permission == LocationPermission.deniedForever) {
  //     Get.snackbar("Error", "Location permission permanently denied.");
  //     return;
  //   }

  //   final Position position = await Geolocator.getCurrentPosition(
  //       desiredAccuracy: LocationAccuracy.high);

  //   setState(() {
  //     latitude = position.latitude;
  //     longitude = position.longitude;
  //     _latController.text = latitude.toString();
  //     _longController.text = longitude.toString();
  //   });
  // }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Show loader
    Get.dialog(
      const Center(child: LoadingBox()
          // CircularProgressIndicator()
          ),
      barrierDismissible: false,
    );

    try {
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        Get.back(); // Close loader
        Get.snackbar("Error", "Location services are disabled.");
        return;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          Get.back();
          Get.snackbar("Error", "Location permission denied.");
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        Get.back();
        Get.snackbar("Error", "Location permission permanently denied.");
        return;
      }

      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        latitude = position.latitude;
        longitude = position.longitude;
        _latController.text = latitude.toString();
        _longController.text = longitude.toString();
      });
    } catch (e) {
      Get.snackbar("Error", "Failed to get location: $e");
    } finally {
      // Close loader in all cases
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      latitude = double.tryParse(_latController.text);
      longitude = double.tryParse(_longController.text);

      if (latitude == null || longitude == null) {
        Get.snackbar("Error", "Invalid latitude or longitude");
        return;
      }

      // 🔥 Required Image Check
      if (cppController.imageFile == null) {
        Get.snackbar(
          "Image Required",
          "Please upload image",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      await cppController.storePitData(
        title: _titleController.text.trim(),
        farmerId: widget.farmerId,
        type: widget.selectedType.value,
        latitude: latitude!,
        longitude: longitude!,
        imageFile: cppController.imageFile,
      );

      // Reset form
      _formKey.currentState!.reset();
      _titleController.clear();
      _latController.clear();
      _longController.clear();
      cppController.imageFile = null;
      setState(() {});
    }
  }

  // Future<void> _submitForm() async {
  //   if (_formKey.currentState!.validate()) {
  //     latitude = double.tryParse(_latController.text);
  //     longitude = double.tryParse(_longController.text);

  //     if (latitude == null || longitude == null) {
  //       Get.snackbar("Error", "Invalid latitude or longitude");
  //       return;
  //     }

  //     await cppController.storePitData(
  //       title: _titleController.text.trim(),
  //       farmerId: widget.farmerId,
  //       type: widget.selectedType.value,
  //       latitude: latitude!,
  //       longitude: longitude!,
  //       imageFile: cppController.imageFile,
  //     );

  //     _formKey.currentState!.reset();
  //     _titleController.clear();
  //     _latController.clear();
  //     _longController.clear();
  //     cppController.imageFile = null;
  //     // Get.back();
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(
          widget.selectedType == 'CPP' ? "addPit".tr : 'addBed'.tr),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                      // border: OutlineInputBorder(
                      //     borderRadius: BorderRadius.circular(10)),
                      label: requiredField("title".tr)),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "enterPitTitle".tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text("Latitude / Longitude".tr,
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _latController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                            label: requiredField("Enter Latitude".tr)),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Enter latitude or get location from GPS".tr;
                          }
                          return null;
                        },
                        onChanged: (val) {
                          latitude = double.tryParse(val);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _longController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                            label: requiredField("Enter Longitude".tr)),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Enter longitude or get location from GPS"
                                .tr;
                          }
                          return null;
                        },
                        onChanged: (val) {
                          longitude = double.tryParse(val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: _getCurrentLocation,
                      // icon: const Icon(Icons.my_location),
                      child: Text("PickCurrentLocation".tr),
                    ),
                    OutlinedButton(
                        onPressed: () async {
                          final LatLng? result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PickLocationPage(
                                initialLat: latitude,
                                initialLng: longitude,
                              ),
                            ),
                          );

                          if (result != null) {
                            setState(() {
                              latitude = result.latitude;
                              longitude = result.longitude;
                              _latController.text = latitude.toString();
                              _longController.text = longitude.toString();
                            });
                          }
                        },
                        child: Text('chooseOnMap'.tr)),
                  ],
                ),
                SizedBox(
                  height: 10,
                ),
                ImagePickerWidget(
                  title: 'Upload Image'.tr,
                  image: cppController.imageFile,
                  isNetworkImage: false,
                  onImagePicked: (image) {
                    cppController.imageFile = image;
                    setState(() {});
                  },
                  showCameraButton: true,
                  // isRequired: true,
                ),
                const SizedBox(height: 40),
                Center(
                  child:
                      // ElevatedButton(
                      //   onPressed: _submitForm,
                      //   child: Text("submit".tr),
                      // ),

                      SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _submitForm,
                      // icon: const Icon(
                      //   Icons.photo_library,
                      //   size: 18,
                      //   color: MLColors.whiteColor,
                      // ),
                      label:
                          Label(label: "submit".tr, color: MLColors.whiteColor),
                      // Text(
                      //   "submit".tr,
                      //   style:
                      //       const TextStyle(fontSize: 14, color: Colors.white),
                      // ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MLColors.blue,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
