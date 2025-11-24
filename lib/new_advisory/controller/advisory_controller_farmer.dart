import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';
import 'package:maps_toolkit/maps_toolkit.dart' as mp;
import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/new_advisory/model/advisory_summary.dart';
import 'package:meerolink/new_advisory/model/farmblock_list.dart';
import 'package:meerolink/new_advisory/model/generate_ticket.dart';
import 'package:meerolink/new_advisory/model/gps_image.dart';
import 'package:meerolink/new_advisory/model/physiological_disorder_model.dart';
import 'package:meerolink/new_advisory/model/soil_nutrient_model.dart';
import 'package:meerolink/new_advisory/view/advisory_details.dart';
import 'package:meerolink/utils/Packages/storage.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/api_params.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:meerolink/utils/utils.dart';
import 'package:path/path.dart' as pathh;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../Farmer/Model/crop_stage_disease_pest_model.dart'
    show CropStageDiseasePestModel;
import '../../Farmer/Model/crop_stage_model.dart';
import '../../Farmer/Model/crop_variety_model.dart';
import '../../Farmer/Model/disease_model.dart';
import '../../Farmer/Model/pest_model.dart';
import '../../Farmer/Model/plantation_crop_model.dart';
import '../../Farmer/services/farmer_services.dart';
import '../model/cluster_model.dart';
import '../model/last_advisory_model.dart';
import '../model/leaf_color_model.dart';
import '../model/level_model.dart';
import '../model/stress_condition_model.dart';

class AdvisoryController extends NetworkClient {
  PhysiologicalDisorder? selectedDisorder;
  RxList<PhysiologicalDisorder> physiologicalDisorder =
      <PhysiologicalDisorder>[].obs;
  bool? hasPhysiologicalDisorder;
  List<Map<String, String>> physiologicalDisorderPresentList = [];

  ///..     ..///
  ///.. Soil Nutrient  ..///

  List<SoilNutrientModel> soilNutrientData = [];
  SoilNutrientModel? selectedSoilNutrient;
  bool? hasSoilNutrientDeficiency;
  List<Map<String, String>> soilNutrienPresenttList = [];
//IndexPageInitValues
  void indexScreenInitValues() {
    isFarmBlockSelected.value = false;
    // isScanningSelected.value = false;
    isFarmBlockLoading.value = false;
    isFarmBlockLoadingError.value = false;
    farmBlockList.clear();
    farmBlockForAdvisory = null;
    _handleLocationPermission();
  }

//Farmblock data
  var isFarmBlockSelected = false.obs;
  var isScanningSelected = false.obs;
  var isViewAllSelected = true.obs;
  //===========getFarmblockData=====================
  var isFarmBlockLoading = false.obs;
  var isFarmBlockLoadingError = false.obs;
  var farmBlockList = List<dynamic>.empty(growable: true).obs;
  final dashboardController = Get.find<DashboardController>();
  FarmBlockForAdvisory? farmBlockForAdvisory;

  Future<void> getFarmBlockData() async {
    if (dashboardController.role == "7") {
      await getDataForOfflineAdvisory(dashboardController.farmerId);
    }
    Map<String, dynamic> data = {};
    data[ApiParams.farmerId] = dashboardController.farmerId;

    ///
    ///
    ///
    ///

    // Check network connectivity
    bool hasInternet = await Utils.hasInternetConnection();
    if (!hasInternet) {
      logger.w("No internet. Fetching farm block data from offline storage...");
      farmBlockList.clear();
      // Retrieve offline data
      var offlineData = await retrieveOfflineAdvisoryData(
          dashboardController.farmerId.toString());
      if (offlineData != null) {
        logger.d(offlineData);
        farmBlockForAdvisory =
            farmBlockForAdvisoryFromJson(jsonEncode(offlineData));
        farmBlockList.addAll(farmBlockForAdvisory!.farmBlock as Iterable);
        isFarmBlockLoading.value = false;
        isFarmBlockLoadingError.value = false;
        return;
      } else {
        Fluttertoast.showToast(msg: 'No internet connection');
        isFarmBlockLoading.value = false;
        isFarmBlockLoadingError.value = true;
        return;
      }
    }

    ///
    ///
    ///

    await get(
            url: ApiEndPoints.getFarmBlockForAdvisory,
            params: data,
            isCompanyId: false)
        .then((value) {
      farmBlockForAdvisory = farmBlockForAdvisoryFromJson(value.toString());
      if (farmBlockForAdvisory!.status == "success") {
        farmBlockList.addAll(farmBlockForAdvisory!.farmBlock as Iterable);
        isFarmBlockLoading.value = false;
        isFarmBlockLoadingError.value = false;
      } else {
        debugPrint('value is ${value.data['msg']}');
        isFarmBlockLoading.value = false;
        isFarmBlockLoadingError.value = true;
        Fluttertoast.showToast(msg: '${value.data['msg']}');
      }
    }).catchError((err) {
      Fluttertoast.showToast(msg: 'serverError'.tr);
      isFarmBlockLoading.value = false;
      isFarmBlockLoadingError.value = true;
    });
  }

  //================================================

  //===========LoadAdvisoryforFarmBlock=============
  var isAdvisoryLoading = false.obs;
  var isAdvisoryLoadingError = false.obs;
  var farmBlockId;
  var msiMasterId;
  var indicatorType;
  var farmBlockCordinatesList = List<dynamic>.empty(growable: true).obs;
  var advisoryList = List<dynamic>.empty(growable: true).obs;
  AdvisorySummary? advisorySummary;
  Set<Polygon> polygonData = HashSet<Polygon>();
  List<LatLng> polygonLatLngList = [];
  var latLngBounds;
  var farmblockAdvisoryLoading = false.obs;
  var farmblockAdvisoryLoadingError = false.obs;

  //Function to display farmblock at centre of map
  LatLngBounds boundsFromLatLngList(List<LatLng> list) {
    assert(list.isNotEmpty);
    double x0 = 0, x1 = 0, y0 = 0, y1 = 0;
    for (LatLng latLng in list) {
      if (x0 == 0) {
        x0 = x1 = latLng.latitude;
        y0 = y1 = latLng.longitude;
      } else {
        if (latLng.latitude > x1) x1 = latLng.latitude;
        if (latLng.latitude < x0) x0 = latLng.latitude;
        if (latLng.longitude > y1) y1 = latLng.longitude;
        if (latLng.longitude < y0) y0 = latLng.longitude;
      }
    }
    return LatLngBounds(northeast: LatLng(x1, y1), southwest: LatLng(x0, y0));
  }

  //List of Images for marker
  List<String> markerImages = [
    'assets/images/edit.png',
    'assets/images/sticker.png',
    'assets/images/shield.png',
    'assets/images/u88.png'
  ];
  final List<Marker> markers = <Marker>[];
  final List<Circle> circles = <Circle>[];
  Set<TileOverlay> overlays = <TileOverlay>{};

  String getMarkerImage({required String status}) {
    String result = '';
    switch (status) {
      case "Register":
        result = "assets/images/advisory_marker_request.png";
        break;
      case "Viewed By Agronomist":
        result = "assets/images/advisory_marker_aggronomist_seen.png";
        break;
      case "Replied By Agronomist":
        result = "assets/images/advisory_marker_replied_by_aggronomist.png";
        break;
      case "Sent Back to Agronomist":
        result = "assets/images/advisory_marker_action_by_farmer.png";
        break;
      case "Closed":
        result = "assets/images/pinkMarker.png";
        break;
      case "Archived":
        result = "assets/images/archived.png";
        break;
      default:
        result = "assets/images/advisory_marker_request.png";
    }
    return result;
  }

  //Convert Image to marker icon
  Future<Uint8List> getImages(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(),
        targetHeight: width);
    ui.FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!
        .buffer
        .asUint8List();
  }

  String? spectralImageUrl;
  List? cluster;
  RxString selectedViewOption = ''.obs; // nothing selected by default

  var selectedmultiSpectralDateAndType;
//Advisory Summary
  var multispectralList = List<dynamic>.empty(growable: true).obs;
  Future getAdvisoryData(
      {bool mappedAdvisory = false,
      msiMasterId,
      msiType,
      viewMapped,
      status}) async {
    isCreatingTicket(true);
    // Clear existing data if viewMapped is empty string
    if (viewMapped == "") {
      advisoryList.clear();
      markers.clear();
      circles.clear();
      // polygonData.clear();
      farmblockAdvisoryLoading.value = false;
      return;
    }
    farmblockAdvisoryLoading.value = true;
    farmBlockCordinatesList.clear();
    advisoryList.clear();
    mapUtil.clear();
    if (!mappedAdvisory) overlays.clear();
    if (!mappedAdvisory) multispectralList.clear();
    if (!mappedAdvisory) selectedmultiSpectralDateAndType = null;
    if (!mappedAdvisory) spectralImageUrl = null;
    if (!mappedAdvisory) cluster?.clear();

    markers.clear();
    circles.clear();
    polygonLatLngList.clear();
    polygonData.clear();

    Map<String, dynamic> data = {
      'msiMasterId': msiMasterId ?? "",
      'msiType': msiType ?? "",
      'viewMapped': viewMapped ?? "",
      'status': status ?? ""
    };
    data[ApiParams.farmBlockId] = farmBlockId;
    bool hasInternet = await Utils.hasInternetConnection();
    if (!hasInternet) {
      farmBlockCordinatesList.clear();
      multispectralList.clear();

      await retrieveOfflineAdvisoryData(
          dashboardController.farmerId.toString());
      logger.i(storedDataForOfflineAdvisory);
      if (storedDataForOfflineAdvisory.isNotEmpty) {
        Map<String, dynamic>? selectedFarmBlock =
            (storedDataForOfflineAdvisory[0]['farmBlock'] as List)
                .cast<Map<String, dynamic>>()
                .firstWhere(
                  (block) => block['farmBlockId'] == farmBlockId,
                  orElse: () => {},
                );
        logger.d(selectedFarmBlock);
        if (selectedFarmBlock.isNotEmpty) {
          farmBlockCordinatesList.assignAll(
            (selectedFarmBlock['farmBlockCoordinate'] as List).map((e) {
              logger.d(e);
              return FarmBlockCoordinate.fromJson(e as Map<String, dynamic>);
            }).toList(),
          );
          multispectralList.assignAll(
            (selectedFarmBlock['multispectral'] as List)
                .map((e) => Multispectral.fromJson(e as Map<String, dynamic>))
                .toList(),
          );
          // logger.d(farmBlockCordinatesList.toString());

          if (farmBlockCordinatesList.isNotEmpty) {
            // Create a copy of farmBlockCordinatesList for safe iteration
            List farmBlockCordinatesListCopy =
                List.from(farmBlockCordinatesList);

            for (var item in farmBlockCordinatesListCopy) {
              polygonLatLngList.add(LatLng(
                  double.parse(item.latitude), double.parse(item.longitude)));
            }

            latLngBounds = boundsFromLatLngList(polygonLatLngList);
            polygonData.add(Polygon(
              zIndex: 3,
              polygonId: const PolygonId('1'),
              points: polygonLatLngList,
              geodesic: false,
              fillColor: Colors.blue.withOpacity(0.0),
              strokeWidth: 5,
              strokeColor: Colors.blue.shade900,
            ));
          }

          // Safely iterate over polygonLatLngList and add to mapUtil
          if (polygonLatLngList.isNotEmpty) {
            List polygonLatLngListCopy = List.from(polygonLatLngList);

            for (var item in polygonLatLngListCopy) {
              mp.LatLng value = mp.LatLng(item.latitude, item.longitude);
              mapUtil.add(value);
            }
          }
        }
      }
      farmblockAdvisoryLoading.value = false;
      farmblockAdvisoryLoadingError.value = false;
      return;
    }
    await get(
            url: ApiEndPoints.getAdvisorySummaryForFarmBlock,
            params: data,
            isCompanyId: false)
        .then((value) async {
      logger.d(value.data);
      advisorySummary = advisorySummaryFromJson(value.toString());
      if (advisorySummary!.status == "success") {
        farmBlockCordinatesList
            .addAll(advisorySummary!.farmBlockCoordinate as Iterable);
        advisoryList.addAll(advisorySummary!.advisory as Iterable);
        if (!mappedAdvisory) {
          multispectralList.addAll(advisorySummary!.multispectral as Iterable);
        }
        //Create polygon from farmBlockCordinatesList
        if (farmBlockCordinatesList.isNotEmpty) {
          // Create a copy of farmBlockCordinatesList for safe iteration
          List farmBlockCordinatesListCopy = List.from(farmBlockCordinatesList);

          for (var item in farmBlockCordinatesListCopy) {
            polygonLatLngList.add(LatLng(
                double.parse(item.latitude), double.parse(item.longitude)));
          }

          latLngBounds = boundsFromLatLngList(polygonLatLngList);
          polygonData.add(Polygon(
            zIndex: 3,
            polygonId: const PolygonId('1'),
            points: polygonLatLngList,
            geodesic: false,
            fillColor: Colors.blue.withOpacity(0.0),
            strokeWidth: 5,
            strokeColor: Colors.blue.shade900,
          ));
        }

        // Safely iterate over polygonLatLngList and add to mapUtil
        if (polygonLatLngList.isNotEmpty) {
          List polygonLatLngListCopy = List.from(polygonLatLngList);

          for (var item in polygonLatLngListCopy) {
            mp.LatLng value = mp.LatLng(item.latitude, item.longitude);
            mapUtil.add(value);
          }
        }

        //Create custom markers from advisory list
        if (advisoryList.isNotEmpty) {
          Uint8List customMarker;

          // Safely iterate over advisoryList to avoid concurrent modification
          List advisoryListCopy = List.from(advisoryList);

          for (var item in advisoryListCopy) {
            customMarker =
                await getImages(getMarkerImage(status: item.status), 100);

            markers.add(Marker(
              markerId: MarkerId(item.id.toString()),
              icon: BitmapDescriptor.fromBytes(customMarker),
              position: LatLng(
                  double.parse(item.latitude), double.parse(item.longitude)),
              onTap: () {
                debugPrint(item.id.toString());
                Get.to(() => AdvisoryDetailsScreen(id: item.id.toString()));
              },
            ));
          }
        }

        farmblockAdvisoryLoading.value = false;
        farmblockAdvisoryLoadingError.value = false;
      } else {
        debugPrint('value is ${value.data['msg']}');
        farmblockAdvisoryLoading.value = false;
        farmblockAdvisoryLoadingError.value = true;
        Fluttertoast.showToast(msg: '${value.data['msg']}');
      }
    }).catchError((err) {
      debugPrint(err.toString());
      Fluttertoast.showToast(msg: 'serverError'.tr);
      farmblockAdvisoryLoading.value = false;
      farmblockAdvisoryLoadingError.value = true;
    });
    isCreatingTicket(false);
  }

  Future getPendingAdvisoryData({
    bool mappedAdvisory = false,
    msiMasterId,
    msiType,
    viewMapped,
  }) async {
    // Clear existing data if viewMapped is empty string
    if (viewMapped == "") {
      advisoryList.clear();
      markers.clear();
      circles.clear();
      // polygonData.clear();
      farmblockAdvisoryLoading.value = false;
      return;
    }
    farmblockAdvisoryLoading.value = true;
    farmBlockCordinatesList.clear();
    advisoryList.clear();
    mapUtil.clear();
    if (!mappedAdvisory) overlays.clear();
    if (!mappedAdvisory) multispectralList.clear();
    if (!mappedAdvisory) selectedmultiSpectralDateAndType = null;
    if (!mappedAdvisory) spectralImageUrl = null;
    if (!mappedAdvisory) cluster?.clear();

    markers.clear();
    circles.clear();
    polygonLatLngList.clear();
    polygonData.clear();

    Map<String, dynamic> data = {
      'msiMasterId': msiMasterId ?? "",
      'msiType': msiType ?? "",
      'viewMapped': viewMapped ?? "",
      'status': "Replied By Agronomist"
    };
    data[ApiParams.farmBlockId] = farmBlockId;
    bool hasInternet = await Utils.hasInternetConnection();
    if (!hasInternet) {
      farmBlockCordinatesList.clear();
      multispectralList.clear();

      await retrieveOfflineAdvisoryData(
          dashboardController.farmerId.toString());
      logger.i(storedDataForOfflineAdvisory);
      if (storedDataForOfflineAdvisory.isNotEmpty) {
        Map<String, dynamic>? selectedFarmBlock =
            (storedDataForOfflineAdvisory[0]['farmBlock'] as List)
                .cast<Map<String, dynamic>>()
                .firstWhere(
                  (block) => block['farmBlockId'] == farmBlockId,
                  orElse: () => {},
                );
        logger.d(selectedFarmBlock);
        if (selectedFarmBlock.isNotEmpty) {
          farmBlockCordinatesList.assignAll(
            (selectedFarmBlock['farmBlockCoordinate'] as List).map((e) {
              logger.d(e);
              return FarmBlockCoordinate.fromJson(e as Map<String, dynamic>);
            }).toList(),
          );
          multispectralList.assignAll(
            (selectedFarmBlock['multispectral'] as List)
                .map((e) => Multispectral.fromJson(e as Map<String, dynamic>))
                .toList(),
          );
          // logger.d(farmBlockCordinatesList.toString());

          if (farmBlockCordinatesList.isNotEmpty) {
            // Create a copy of farmBlockCordinatesList for safe iteration
            List farmBlockCordinatesListCopy =
                List.from(farmBlockCordinatesList);

            for (var item in farmBlockCordinatesListCopy) {
              polygonLatLngList.add(LatLng(
                  double.parse(item.latitude), double.parse(item.longitude)));
            }

            latLngBounds = boundsFromLatLngList(polygonLatLngList);
            polygonData.add(Polygon(
              zIndex: 3,
              polygonId: const PolygonId('1'),
              points: polygonLatLngList,
              geodesic: false,
              fillColor: Colors.blue.withOpacity(0.0),
              strokeWidth: 5,
              strokeColor: Colors.blue.shade900,
            ));
          }

          // Safely iterate over polygonLatLngList and add to mapUtil
          if (polygonLatLngList.isNotEmpty) {
            List polygonLatLngListCopy = List.from(polygonLatLngList);

            for (var item in polygonLatLngListCopy) {
              mp.LatLng value = mp.LatLng(item.latitude, item.longitude);
              mapUtil.add(value);
            }
          }
        }
      }
      farmblockAdvisoryLoading.value = false;
      farmblockAdvisoryLoadingError.value = false;
      return;
    }
    await get(
            url: ApiEndPoints.getAdvisoryListToView,
            params: data,
            isCompanyId: false)
        .then((value) async {
      logger.d(value.data);
      advisorySummary = advisorySummaryFromJson(value.toString());
      if (advisorySummary!.status == "success") {
        farmBlockCordinatesList
            .addAll(advisorySummary!.farmBlockCoordinate as Iterable);
        advisoryList.addAll(advisorySummary!.advisory as Iterable);
        if (!mappedAdvisory) {
          multispectralList.addAll(advisorySummary!.multispectral as Iterable);
        }
        //Create polygon from farmBlockCordinatesList
        if (farmBlockCordinatesList.isNotEmpty) {
          // Create a copy of farmBlockCordinatesList for safe iteration
          List farmBlockCordinatesListCopy = List.from(farmBlockCordinatesList);

          for (var item in farmBlockCordinatesListCopy) {
            polygonLatLngList.add(LatLng(
                double.parse(item.latitude), double.parse(item.longitude)));
          }

          latLngBounds = boundsFromLatLngList(polygonLatLngList);
          polygonData.add(Polygon(
            zIndex: 3,
            polygonId: const PolygonId('1'),
            points: polygonLatLngList,
            geodesic: false,
            fillColor: Colors.blue.withOpacity(0.0),
            strokeWidth: 5,
            strokeColor: Colors.blue.shade900,
          ));
        }

        // Safely iterate over polygonLatLngList and add to mapUtil
        if (polygonLatLngList.isNotEmpty) {
          List polygonLatLngListCopy = List.from(polygonLatLngList);

          for (var item in polygonLatLngListCopy) {
            mp.LatLng value = mp.LatLng(item.latitude, item.longitude);
            mapUtil.add(value);
          }
        }

        //Create custom markers from advisory list
        if (advisoryList.isNotEmpty) {
          Uint8List customMarker;

          // Safely iterate over advisoryList to avoid concurrent modification
          List advisoryListCopy = List.from(advisoryList);

          for (var item in advisoryListCopy) {
            customMarker =
                await getImages(getMarkerImage(status: item.status), 100);

            markers.add(Marker(
              markerId: MarkerId(item.id.toString()),
              icon: BitmapDescriptor.fromBytes(customMarker),
              position: LatLng(
                  double.parse(item.latitude), double.parse(item.longitude)),
              onTap: () {
                debugPrint(item.id.toString());
                Get.to(() => AdvisoryDetailsScreen(id: item.id.toString()));
              },
            ));
          }
        }

        farmblockAdvisoryLoading.value = false;
        farmblockAdvisoryLoadingError.value = false;
      } else {
        debugPrint('value is ${value.data['msg']}');
        farmblockAdvisoryLoading.value = false;
        farmblockAdvisoryLoadingError.value = true;
        Fluttertoast.showToast(msg: '${value.data['msg']}');
      }
    }).catchError((err) {
      debugPrint(err.toString());
      Fluttertoast.showToast(msg: 'serverError'.tr);
      farmblockAdvisoryLoading.value = false;
      farmblockAdvisoryLoadingError.value = true;
    });
  }

  List<mp.LatLng> mapUtil = [];
  var isPushingOnS3Bucket = false.obs;
  File? audioFile;
  var isImageNotPickedError = false.obs;
  var isAudioNotPickedError = false.obs;
  TextEditingController remarkController = TextEditingController();

  var key = GlobalKey<FormState>();
  bool isAdvisoryInitializing = true;
  void initFormData() {
    remarkController.clear();
    //  mapUtil.clear();
//    gpsImageList.clear();
    image1 = null;
    image2 = null;
    image3 = null;
    image4 = null;
    image5 = null;
    image6 = null;
    isImage1Selected.value = false;
    isImage2Selected.value = false;
    isImage3Selected.value = false;
    isImage4Selected.value = false;
    isImage5Selected.value = false;
    isImage6Selected.value = false;
    pickedImage = null;
    isImagePicked.value = false;
    isPushingOnS3Bucket.value = false;

    isGenerateTicketLoading = false.obs;
    audioFile = null;
    isAudioSelected.value = false;
    isRecording = false.obs;
    audioFileName = '';
    audioPath = "";
    playing = false.obs;
    recoding_now = true.obs;
    isAudioNotPickedError.value = false;

    isImageNotPickedError.value = false;
    isS3DataSuccessfullyLoaded = false;
    s3BucketId = '';
    s3BucketMonth = '';
    s3BucketYear = '';
    audioPlayer = AudioPlayer();
    audioRecord = AudioRecorder();
    // for (var item in polygonLatLngList) {
    //   mp.LatLng value = mp.LatLng(item.latitude, item.longitude);
    //   mapUtil.add(value);
    // }
  }

//Function to check if lat long is inside polygon
  bool checkLocationIfInsidePolygon(mp.LatLng definedPoint) {
    bool result = false;
    logger.i('$mapUtil');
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

//Pick Multiple Image
  final ImagePicker _picker = ImagePicker();

  //var gpsImageList = [].obs;
  var isImagePicked = false.obs;
  File? pickedImage;
  var isImage2Selected = false.obs;
  var isImage1Selected = false.obs;
  var isImage3Selected = false.obs;
  var isImage4Selected = false.obs;
  var isImage5Selected = false.obs;
  var isImage6Selected = false.obs;

  GPSImage? image1, image2, image3, image4, image5, image6;

  Future<void> pickImage(int index) async {
    var selectedImages = await _picker.pickImage(
        source: kDebugMode ? ImageSource.gallery : ImageSource.camera);
    if (selectedImages != null) {
      pickedImage = File(selectedImages.path);
      isImagePicked.value = true;
      addImageToList(pickedImage!, index);
    }
  }

//Test Lat Lng
/*
  "latitude": "19.49326406369482",
            "longitude": "75.83242915570737",
*/

  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        Fluttertoast.showToast(msg: 'allowLocAccess'.tr);

        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      Fluttertoast.showToast(msg: 'allowLocAccess'.tr);
      return false;
    }
    return true;
  }

  Future<LatLng?>? getCurrentLatLng() async {
    LatLng? currentLocation;
    Position? position;
    final hasPermission = await _handleLocationPermission();
    if (!hasPermission) return null;

    position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high)
        .then((Position position) {
      // position.longitude;
      // log(position.latitude.toString());
      return position;
      //setState(() => _currentPosition = position);
    }).catchError((e) {
      debugPrint(e);
      Fluttertoast.showToast(msg: 'locationError'.tr);
      // return;
    });
    debugPrint('$position');
    currentLocation = LatLng(position.latitude, position.longitude);
    debugPrint('current $currentLocation');
    return currentLocation;
  }

  Future<void> addImageToList(File imageFile, int index) async {
    //check if image is less than 10 MB
    var isImageWithinSizeLimit = getFileSize(imageFile);
    if (isImageWithinSizeLimit) {
      LatLng? currentLatLng;
      //check current location location of image
      currentLatLng = await getCurrentLatLng();
      logger.d(currentLatLng.toString());
      if (currentLatLng != null) {
        mp.LatLng latLng =
            mp.LatLng(currentLatLng.latitude, currentLatLng.longitude);
        var isValidImage =
            kDebugMode ? true : checkLocationIfInsidePolygon(latLng);
        if (isValidImage) {
          debugPrint('Valid Image');
          if (index == 1) {
            image1 = GPSImage(
                currentLatLng.latitude,
                currentLatLng.longitude,
                imageFile,
                '${DateTime.now().microsecondsSinceEpoch}imageFile${pathh.extension(imageFile.path)}');
            isImage1Selected.value = true;
          } else if (index == 2) {
            image2 = GPSImage(
                currentLatLng.latitude,
                currentLatLng.longitude,
                imageFile,
                '${DateTime.now().microsecondsSinceEpoch}imageFile${pathh.extension(imageFile.path)}');
            isImage2Selected.value = true;
          } else if (index == 3) {
            image3 = GPSImage(
                currentLatLng.latitude,
                currentLatLng.longitude,
                imageFile,
                '${DateTime.now().microsecondsSinceEpoch}imageFile${pathh.extension(imageFile.path)}');
            isImage3Selected.value = true;
          } else if (index == 4) {
            image4 = GPSImage(
                currentLatLng.latitude,
                currentLatLng.longitude,
                imageFile,
                '${DateTime.now().microsecondsSinceEpoch}imageFile${pathh.extension(imageFile.path)}');
            isImage4Selected.value = true;
          } else if (index == 5) {
            image5 = GPSImage(
                currentLatLng.latitude,
                currentLatLng.longitude,
                imageFile,
                '${DateTime.now().microsecondsSinceEpoch}imageFile${pathh.extension(imageFile.path)}');
            isImage5Selected.value = true;
          } else {
            image6 = GPSImage(
                currentLatLng.latitude,
                currentLatLng.longitude,
                imageFile,
                '${DateTime.now().microsecondsSinceEpoch}imageFile${pathh.extension(imageFile.path)}');
            isImage6Selected.value = true;
          }
          // gpsImageList.insert(
          //     index,
          //     GPSImage(
          //         currentLatLng.latitude,
          //         currentLatLng.longitude,
          //         imageFile,
          //         '${DateTime.now().microsecondsSinceEpoch}imageFile${pathh.extension(imageFile.path)}'));

          pickedImage = null;
          isImagePicked.value = false;
          isImageNotPickedError.value = false;
        } else {
          Fluttertoast.showToast(msg: 'farmblockLocationError'.tr);
          isImageNotPickedError.value = true;
        }
      } else {
        Fluttertoast.showToast(msg: 'allowLocAccess'.tr);
        isImageNotPickedError.value = true;
      }
    } else {
      Fluttertoast.showToast(msg: 'imageSizeNote'.tr);
      isImageNotPickedError.value = true;
    }
  }

//Record Audio

  late AudioRecorder audioRecord;
  late AudioPlayer audioPlayer;
  String audioFileName = '';

  var isAudioSelected = false.obs;

  var isRecording = false.obs;
  String audioPath = "";
  var playing = false.obs;
  var recoding_now = true.obs;

  //Start Recording
  Future<void> startRecording() async {
    try {
      if (await audioRecord.hasPermission()) {
        final Directory appDirectory = await getApplicationDocumentsDirectory();
        final String filePath = pathh.join(appDirectory.path,
            DateTime.now().microsecondsSinceEpoch.toString());
        await audioRecord.start(const RecordConfig(encoder: AudioEncoder.wav),
            path: filePath);
        isRecording.value = true;
      }
    } catch (e) {
      debugPrint("Error in START RECODING  is $e");
    }
  }

  //Stop/Save Recording
  Future<void> stopRecording() async {
    try {
      String? path = await audioRecord.stop();
      debugPrint('path is $path');
      recoding_now.value = false;
      isRecording.value = false;
      audioPath = path!;
      audioFile = File(audioPath);
      audioFileName =
          '${DateTime.now().microsecondsSinceEpoch}${pathh.extension(audioFile!.path)}';
      isAudioNotPickedError.value = false;
    } catch (e) {
      debugPrint("Error in STOP RECODING $e");
      isAudioNotPickedError.value = true;
    }
  }

  //Play Recording
  Future<void> playRecording() async {
    try {
      playing.value = true;
      Source urlSource = UrlSource(audioPath);
      debugPrint('audioPathplaying is $audioPath');
      await audioPlayer.play(urlSource);
      // Add an event listener to be notified when the audio playback completes
      audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
        if (state == PlayerState.completed) {
          playing.value = false;
        }
      });
    } catch (e) {
      debugPrint("AUDIO PLAYING error $e");
    }
  }

  //Pause Recording
  Future<void> pauseRecording() async {
    try {
      playing.value = false;

      await audioPlayer.pause();

      //print('Hive Playing Recording ${voiceRecordingsBox.values.cast<String>().toList().toString()}');
    } catch (e) {
      print("Error in AUDIO PAUSED $e");
    }
  }

  //Delete Recording
  Future<void> deleteRecording() async {
    if (audioPath.isNotEmpty) {
      try {
        recoding_now.value = true;
        File file = File(audioPath);
        if (file.existsSync()) {
          file.deleteSync();
          // var snackBar = SnackBar(
          //   content: Text('recordingDeleted'.tr),
          // );
          isAudioNotPickedError.value = true;
        }
      } catch (e) {
        print(
            "FILE NOT DELETED++++++++++++++++$e+++++++++++++++++++++++++++++++++");
        isAudioNotPickedError.value = false;
      }
      audioPath = "";
      audioFile = null;
      audioFileName = '';
    }
  }

//Function to check file size
  double bytesToMegabytes(int bytes) {
    return bytes / 1048576;
  }

  bool getFileSize(File file) {
    bool validFile = false;
    var fileSize = file.lengthSync();
    var fileSizeInMB = bytesToMegabytes(fileSize);
    debugPrint('file size is $fileSizeInMB');
    if (fileSizeInMB <= 10) {
      validFile = true;
    } else {
      validFile = false;
    }
    return validFile;
  }

  var selectedRecordingLanguage = "".obs;
  var isCreatingTicket = false.obs;
  Future<void> checkValidation({bool saveTicket = false}) async {
    try {
      isCreatingTicket(true);
      if (isAudioSelected.value) {
        if (selectedRecordingLanguage.isEmpty) {
          DialogUtils.getwarningsnack("Please select recording language".tr);
          return;
        }
        if (audioPath.isEmpty &&
            (image1 == null &&
                image2 == null &&
                image3 == null &&
                image4 == null &&
                image5 == null &&
                image6 == null)) {
          isAudioNotPickedError.value = true;
          isImageNotPickedError.value = true;
        } else if (audioPath.isNotEmpty &&
            (image1 == null &&
                image2 == null &&
                image3 == null &&
                image4 == null &&
                image5 == null &&
                image6 == null)) {
          isAudioNotPickedError.value = false;
          isImageNotPickedError.value = true;
        } else if (audioPath.isEmpty &&
            (image1 != null ||
                image2 != null ||
                image3 != null ||
                image4 != null ||
                image5 != null ||
                image6 != null)) {
          isAudioNotPickedError.value = true;
          isImageNotPickedError.value = false;
        } else if (audioPath.isNotEmpty &&
            (image1 != null ||
                image2 != null ||
                image3 != null ||
                image4 != null ||
                image5 != null ||
                image6 != null)) {
          //All ok
          debugPrint('OK');
          await generateTicket(saveTKTLocal: saveTicket);
        }
      } else {
        bool textValidation = key.currentState!.validate();
        debugPrint('$textValidation');
        if (textValidation == false &&
            (image1 == null &&
                image2 == null &&
                image3 == null &&
                image4 == null &&
                image5 == null &&
                image6 == null)) {
          isImageNotPickedError.value = true;
          debugPrint('1');
        } else if (textValidation == false &&
            (image1 != null ||
                image2 != null ||
                image3 != null ||
                image4 != null ||
                image5 != null ||
                image6 != null)) {
          isImageNotPickedError.value = false;
          debugPrint('2');
        } else if (textValidation == true &&
            (image1 == null &&
                image2 == null &&
                image3 == null &&
                image4 == null &&
                image5 == null &&
                image6 == null)) {
          isImageNotPickedError.value = true;
          debugPrint('3');
        } else if ((textValidation == true &&
            (image1 != null ||
                image2 != null ||
                image3 != null ||
                image4 != null ||
                image5 != null ||
                image6 != null))) {
          debugPrint('OK');
          await generateTicket(saveTKTLocal: saveTicket);
        }
      }
    } finally {
      isCreatingTicket(false);
    }
  }

  //S3 Bucket Code
  var s3BucketId, s3BucketMonth, s3BucketYear;
  GenerateTicketResponse? generateTicketResponse;
  var isGenerateTicketLoading = false.obs;
  bool? hasDisease;
  bool? hasPest;

  //New Added Fields
  final cropStageController = TextEditingController();
  final dateofPlantationController = TextEditingController();
  final plantinfDistanceController = TextEditingController();
  final noOfPlantsPerAcreController = TextEditingController();
  final averagePlantHeightController = TextEditingController();
  final averagePlantDiameterController = TextEditingController();
  final noOfFruitsPerPlantController = TextEditingController();
  final leafColorController = TextEditingController();
  final stressConditionController = TextEditingController();
  final stressLevelController = TextEditingController();
  final overallPlantHealthController = TextEditingController();
  final fruitQualityController = TextEditingController();
  final diseaseDataController = TextEditingController();
  final pestDataController = TextEditingController();
  // final overallPlantHealthController = TextEditingController();
  // final fruitQualityController = TextEditingController();
  String? selectedCanopyLevel;
  String? stressCondition;
  String? stressLevel;
  List<Map<String, String>> diseaseList = [];
  List<Map<String, String>> pestList = [];
  String? clusterId;

  String? selectedOption; // Variable to store the selected dropdown value

  //generate Ticket

  Future generateTicket(
      {bool saveTKTLocal = false, Map<String, dynamic>? offlineData}) async {
    Map<String, dynamic> data = {};
    data[ApiParams.cropId] = cropid;
    data[ApiParams.cropVarietyId] = cropvarietyid;
    data[ApiParams.farmerId] = dashboardController.farmerId;
    data[ApiParams.createIP] = '-';
    data[ApiParams.farmBlockId] = farmBlockId;
    data[ApiParams.audioLanguageCode] = selectedRecordingLanguage.value;
    // data[ApiParams.latitude] = image1 != null
    //     ? image1!.latitude
    //     : image2 != null
    //         ? image2!.latitude
    //         : image3!.latitude;
    // // gpsImageList[0].latitude;
    // data[ApiParams.longitude] = image1 != null
    //     ? image1!.longitude
    //     : image2 != null
    //         ? image2!.longitude
    //         : image3!.longitude;
    data[ApiParams.latitude] = image1 != null
        ? image1!.latitude
        : image2 != null
            ? image2!.latitude
            : image3 != null
                ? image3!.latitude
                : image4 != null
                    ? image4!.latitude
                    : image5 != null
                        ? image5!.latitude
                        : image6?.latitude;

    data[ApiParams.longitude] = image1 != null
        ? image1!.longitude
        : image2 != null
            ? image2!.longitude
            : image3 != null
                ? image3!.longitude
                : image4 != null
                    ? image4!.longitude
                    : image5 != null
                        ? image5!.longitude
                        : image6?.longitude;
    data[ApiParams.remarks] =
        isAudioSelected.value ? '' : remarkController.text;
    data[ApiParams.audioFileName] =
        isAudioSelected.value ? "$audioFileName.wav" : '';
    if (selectedStgeId != null) {
      data['cropStageId'] = selectedStgeId;
    } else {
      data['cropStage'] = cropStageController.text;
    }
    // data['cropStage'] = cropStageController.text;
    data['dateOfPlantation'] = dateofPlantationController.text;
    data['plantingDistance'] = plantinfDistanceController.text;
    data['noOfPlantsPerAcre'] = noOfPlantsPerAcreController.text;
    data['canopyLevelId'] = selectedCanopyLevel;
    data['averagePlantHeight'] = averagePlantHeightController.text;
    data['averagePlantDiameter'] = averagePlantDiameterController.text;
    data['noOfFruitsPerPlant'] = noOfFruitsPerPlantController.text;

    // data['leafColor'] = selectedOption == 'other'.tr
    //     ? leafColorController.text
    //     : selectedOption;
    // data['stressCondition'] = stressCondition;
    // data['stressLevel'] = stressLevel;

    data['leafColor'] = leafColorController.text;
    data['leafColorId'] = selectedOption == 'Other' ? '' : selectedOption;
    data['stressConditionId'] =
        stressCondition == 'None' ? '' : stressCondition;
    data['stressLevelId'] = stressLevel;

    data['overallPlantHealth'] = overallPlantHealthController.text;
    data['fruitQuality'] = fruitQualityController.text;
    data['diseaseData'] = jsonEncode(diseaseList);
    data['pestData'] = jsonEncode(pestList);
    data['isDiseasePresent'] = hasDisease == true ? '1' : '0';
    data['isPestPresent'] = hasPest == true ? '1' : '0';
    data['msiMasterId'] = msiMasterId ?? '';
    data['indicatorType'] = indicatorType ?? "";
    data['clusterId'] = clusterId ?? "";
    data['isPhysiologicalDisorderPresent'] =
        hasPhysiologicalDisorder == true ? '1' : '0';
    data['isNutrientDeficiencyPresent'] =
        hasSoilNutrientDeficiency == true ? '1' : '0';
    data['physiologicalDisorderData'] =
        jsonEncode(physiologicalDisorderPresentList);
    data['nutrientDeficiencyData'] = jsonEncode(soilNutrienPresenttList);
    //Added Processed data
    // data['msiMasterId'] = '';
    // data['msiType'] = '';
    if (saveTKTLocal) {
      await saveFormData(data: data);
    } else {
      await post(
              url: ApiEndPoints.generateTicketForAdvisory,
              params: offlineData ?? data,
              isCompanyId: false)
          .then((value) async {
        generateTicketResponse =
            generateTicketResponseFromJson(value.toString());
        if (generateTicketResponse!.status == "success") {
          s3BucketId = generateTicketResponse!.id.toString();
          s3BucketMonth = generateTicketResponse!.month.toString();
          s3BucketYear = generateTicketResponse!.year.toString();
          isGenerateTicketLoading.value = false;
          await upLoadFile();
          if (isS3DataSuccessfullyLoaded == true) {
            saveImageForAdvisory();
          }
        } else {
          debugPrint('value is ${value.data['msg']}');
          isGenerateTicketLoading.value = false;
          Fluttertoast.showToast(msg: '${value.data['msg']}');
        }
      }).catchError((err) {
        isGenerateTicketLoading.value = false;
        Fluttertoast.showToast(msg: 'Server error');
      });
    }
  }

  bool isS3DataSuccessfullyLoaded = false;

  Future<void> upLoadFile() async {
    isCreatingTicket(true);
    isPushingOnS3Bucket.value = true;
    if (audioPath.isNotEmpty) {
      await postS3(
              url:
                  'Uploads/Advisory/$s3BucketYear$s3BucketMonth/$s3BucketId/$audioFileName.wav',
              file: audioFile!,
              isAudio: true)
          .then((value) {
        if (value.statusCode == 200) {
          isPushingOnS3Bucket.value = false;
          isS3DataSuccessfullyLoaded = true;
        } else {
          isPushingOnS3Bucket.value = true;
          debugPrint('s3 bucket audio file error');
          isS3DataSuccessfullyLoaded = false;
        }
      }).catchError((err) {
        isPushingOnS3Bucket.value = true;
        isS3DataSuccessfullyLoaded = false;
        Fluttertoast.showToast(msg: 'S3 Bucket Error');
        debugPrint('Server Error on loading s3 bucket audio file is $err');
      });
    }

    if (image1 != null) {
      await postS3(
              url:
                  'Uploads/Advisory/$s3BucketYear$s3BucketMonth/$s3BucketId/${image1!.fileName}',
              file: image1!.imageFile,
              isAudio: false)
          .then((value) {
        if (value.statusCode == 200) {
          isPushingOnS3Bucket.value = false;
          isS3DataSuccessfullyLoaded = true;
        } else {
          isPushingOnS3Bucket.value = true;
          debugPrint('s3 bucket image 1 file error');
          isS3DataSuccessfullyLoaded = false;
        }
      }).catchError((err) {
        isPushingOnS3Bucket.value = true;
        Fluttertoast.showToast(msg: 'S3 Bucket Error');
        debugPrint('Server Error on loading s3 bucket image1 file is $err');
        isS3DataSuccessfullyLoaded = false;
      });
    }
    if (image2 != null) {
      await postS3(
              url:
                  'Uploads/Advisory/$s3BucketYear$s3BucketMonth/$s3BucketId/${image2!.fileName}',
              file: image2!.imageFile,
              isAudio: false)
          .then((value) {
        if (value.statusCode == 200) {
          isPushingOnS3Bucket.value = false;
          isS3DataSuccessfullyLoaded = true;
        } else {
          isPushingOnS3Bucket.value = true;
          Fluttertoast.showToast(msg: 'S3 Bucket Error');
          debugPrint('s3 bucket image 2 file error');
          isS3DataSuccessfullyLoaded = false;
        }
      }).catchError((err) {
        isPushingOnS3Bucket.value = true;
        Fluttertoast.showToast(msg: 'S3 Bucket Error');
        debugPrint('Server Error on loading s3 bucket image2 file is $err');
        isS3DataSuccessfullyLoaded = false;
      });
    }
    if (image3 != null) {
      await postS3(
              url:
                  'Uploads/Advisory/$s3BucketYear$s3BucketMonth/$s3BucketId/${image3!.fileName}',
              file: image3!.imageFile,
              isAudio: false)
          .then((value) {
        if (value.statusCode == 200) {
          isPushingOnS3Bucket.value = false;
          isS3DataSuccessfullyLoaded = true;
        } else {
          isPushingOnS3Bucket.value = true;
          debugPrint('s3 bucket image 3 file error');
          isS3DataSuccessfullyLoaded = false;
        }
      }).catchError((err) {
        isPushingOnS3Bucket.value = true;
        Fluttertoast.showToast(msg: 'S3 Bucket Error');
        debugPrint('Server Error on loading s3 bucket image3 file is $err');
        isS3DataSuccessfullyLoaded = false;
      });
    }
    if (image4 != null) {
      await postS3(
              url:
                  'Uploads/Advisory/$s3BucketYear$s3BucketMonth/$s3BucketId/${image4!.fileName}',
              file: image4!.imageFile,
              isAudio: false)
          .then((value) {
        if (value.statusCode == 200) {
          isPushingOnS3Bucket.value = false;
          isS3DataSuccessfullyLoaded = true;
        } else {
          isPushingOnS3Bucket.value = true;
          debugPrint('s3 bucket image 4 file error');
          isS3DataSuccessfullyLoaded = false;
        }
      }).catchError((err) {
        isPushingOnS3Bucket.value = true;
        Fluttertoast.showToast(msg: 'S3 Bucket Error');
        debugPrint('Server Error on loading s3 bucket image4 file is $err');
        isS3DataSuccessfullyLoaded = false;
      });
    }
    if (image5 != null) {
      await postS3(
              url:
                  'Uploads/Advisory/$s3BucketYear$s3BucketMonth/$s3BucketId/${image5!.fileName}',
              file: image5!.imageFile,
              isAudio: false)
          .then((value) {
        if (value.statusCode == 200) {
          isPushingOnS3Bucket.value = false;
          isS3DataSuccessfullyLoaded = true;
        } else {
          isPushingOnS3Bucket.value = true;
          debugPrint('s3 bucket image 5 file error');
          isS3DataSuccessfullyLoaded = false;
        }
      }).catchError((err) {
        isPushingOnS3Bucket.value = true;
        Fluttertoast.showToast(msg: 'S3 Bucket Error');
        debugPrint('Server Error on loading s3 bucket image5 file is $err');
        isS3DataSuccessfullyLoaded = false;
      });
    }
    if (image6 != null) {
      await postS3(
              url:
                  'Uploads/Advisory/$s3BucketYear$s3BucketMonth/$s3BucketId/${image6!.fileName}',
              file: image6!.imageFile,
              isAudio: false)
          .then((value) {
        if (value.statusCode == 200) {
          isPushingOnS3Bucket.value = false;
          isS3DataSuccessfullyLoaded = true;
        } else {
          isPushingOnS3Bucket.value = true;
          debugPrint('s3 bucket image 6 file error');
          isS3DataSuccessfullyLoaded = false;
        }
      }).catchError((err) {
        isPushingOnS3Bucket.value = true;
        Fluttertoast.showToast(msg: 'S3 Bucket Error');
        debugPrint('Server Error on loading s3 bucket image6 file is $err');
        isS3DataSuccessfullyLoaded = false;
      });
    }
    isCreatingTicket(false);
  }

  Future<void> saveImageForAdvisory() async {
    Map<String, dynamic> data = {};
    data[ApiParams.id] = s3BucketId;
    data[ApiParams.createIP] = '-';
    data[ApiParams.month] = s3BucketMonth;
    data[ApiParams.year] = s3BucketYear;
    data[ApiParams.photoFileName] = [
      image1?.fileName,
      image2?.fileName,
      image3?.fileName,
      image4?.fileName,
      image5?.fileName,
      image6?.fileName,
    ]
        .where((name) => name != null && name.trim().isNotEmpty)
        .map((name) => name!.trim())
        .join(',');
    isCreatingTicket(true);
    await post(
            url: ApiEndPoints.saveAdvisoryImage,
            params: data,
            isCompanyId: false)
        .then((value) async {
      if (value.data['status'] == 'success') {
        await getAdvisoryData();
        isPushingOnS3Bucket.value = false;
        Get.close(1);
      } else {
        isPushingOnS3Bucket.value = false;
        Fluttertoast.showToast(msg: 'Error in saving image');
      }
    }).catchError((err) {
      Fluttertoast.showToast(msg: 'Server error in saving image');
      debugPrint('Error in saveAdvisoryImage => $err');
      isPushingOnS3Bucket.value = false;
    });
    isCreatingTicket(false);
  }

//Common functions for entire module

//Upload Data to S3============================================================================================
  var isDataUploadingOnS3 = false.obs;
  //ar isDataUploadedOnS3 = false;

  void initS3Data() {
    isDataUploadingOnS3.value = false;
    //  isDataUploadedOnS3 = false;
  }

  Future<bool> uploadAudioImageDataToS3(
      {required File uploadFile,
      required var id,
      required var bucketYear,
      required var bucketMonth,
      required bool isAudio,
      required var fileName}) async {
    var isUploaded = false;
    isDataUploadingOnS3.value = true;
    debugPrint(
        'Uploading path is ${'Uploads/Advisory/$bucketYear$bucketMonth/$id/$fileName'}');
    await postS3(
            url: 'Uploads/Advisory/$bucketYear$bucketMonth/$id/$fileName',
            file: uploadFile,
            isAudio: isAudio)
        .then((value) {
      if (value.statusCode == 200) {
        // isFarmerDataUploadingToS3.value = false;
        isDataUploadingOnS3.value = false;
        isUploaded = true;
      } else {
        isDataUploadingOnS3.value = false;
        isUploaded = false;
      }
    }).catchError((err) {
      isDataUploadingOnS3.value = false;
      isUploaded = false;
      Fluttertoast.showToast(msg: 'S3 Bucket Error');
      debugPrint('Server Error on loading $fileName on s3 and error is $err');
    });

    return isUploaded;
  }

  // As Per request on 25 Oct 24 Need to add Crop and Variety Selection In Advisory Module

  RxList<CropVarietyModel> cropVarietyList = <CropVarietyModel>[].obs;
  RxList<DiseaseModel> diseaseListData = <DiseaseModel>[].obs;
  RxList<PestModel> pestListData = <PestModel>[].obs;
  RxList<CropStageModel> cropStageListData = <CropStageModel>[].obs;

  RxList<PlantationCropModel> plantationCropList = <PlantationCropModel>[].obs;
  RxList<PlantationCropModel> farmersCropList = <PlantationCropModel>[].obs;
  var selectedvariety;
  var cropid;
  var cropvarietyid;
  var selectedStgeId;
  Future<void> getPlantationCrops() async {
    var resp = await FarmerServices().getCrops(); // .getCropsForFarmer();
    if (resp != null) {
      plantationCropList.assign(resp);
    }
  }

  Future<void> getFarmersCrops() async {
    bool hasInternet = await Utils.hasInternetConnection();
    if (hasInternet) {
      var resp = await FarmerServices().getCropsForFarmer();
      if (resp != null) {
        farmersCropList.assign(resp);
      }
    } else {
      if (storedDataForOfflineAdvisory.isNotEmpty &&
          storedDataForOfflineAdvisory[0]['crop'] != null) {
        farmersCropList.assign(
            PlantationCropModel.fromJson(storedDataForOfflineAdvisory[0]));
      } else {
        await retrieveOfflineAdvisoryData(
            Get.find<DashboardController>().farmerId.toString());
        storedDataForOfflineAdvisory.isNotEmpty &&
                storedDataForOfflineAdvisory[0]['crop'] != null
            ? farmersCropList.assign(
                PlantationCropModel.fromJson(storedDataForOfflineAdvisory[0]))
            : logger.d(
                '$storedDataForOfflineAdvisory No offline data found for farmers crops.');
      }
    }
  }

  List<LevelModel> levelList = [];
  List<LeafColorModel> leafColorList = [];
  List<StressConditionModel> stressConditionList = [];
  List<ClusterModel> clusterList = [];
  // Future<LastAdvisoryDataModel?> fetchLastAdvisoryData(int farmBlockId) async {
  //   bool hasInternet = await Utils.hasInternetConnection();
  //   if (hasInternet) {
  //     final response = await FarmerServices().getLastAdvisoryData(farmBlockId);

  //     if (response != null) {
  //       // Load dropdown data into controller
  //       levelList = response.level ?? [];
  //       leafColorList = response.leafColor ?? [];
  //       stressConditionList = response.stressCondition ?? [];

  //       // Optional: log to confirm
  //       log('LevelList Loaded: ${levelList.length}');
  //       return response;
  //     }

  //     return null;
  //   } else {
  //     return null;
  //   }
  // }

  Future<LastAdvisoryDataModel?> fetchLastAdvisoryData(int farmBlockId,
      {var msiMasterId, var indicatorType}) async {
    bool hasInternet = await Utils.hasInternetConnection();

    if (hasInternet) {
      final response = await FarmerServices().getLastAdvisoryData(farmBlockId,
          msiMasterId: msiMasterId, indicatorType: indicatorType);

      if (response != null) {
        // logger.d('Response from fetchLastAdvisoryData: $response');
        levelList = response.level ?? [];
        leafColorList = response.leafColor ?? [];
        stressConditionList = response.stressCondition ?? [];
        clusterList = response.cluster ?? [];
        soilNutrientData = response.soilNutrient ?? [];
        return response;
      }

      return null;
    } else {
      // Check if offline data already exists
      if (storedDataForOfflineAdvisory.isEmpty) {
        await retrieveOfflineAdvisoryData(
            Get.find<DashboardController>().farmerId.toString());
      }

      if (storedDataForOfflineAdvisory.isNotEmpty) {
        final offlineData = storedDataForOfflineAdvisory[0];

        // Assign offline lists
        levelList = (offlineData['level'] as List<dynamic>)
            .map((e) => LevelModel.fromJson(e))
            .toList();

        leafColorList = (offlineData['leafColor'] as List<dynamic>)
            .map((e) => LeafColorModel.fromJson(e))
            .toList();

        stressConditionList = (offlineData['stressCondition'] as List<dynamic>)
            .map((e) => StressConditionModel.fromJson(e))
            .toList();
        clusterList = (offlineData['cluster'] as List<dynamic>)
            .map((e) => ClusterModel.fromJson(e))
            .toList();

        soilNutrientData = (offlineData['soilNutrient'] as List<dynamic>)
            .map((e) => SoilNutrientModel.fromJson(e))
            .toList();

        log('LevelList Loaded (Offline): ${levelList.length}');
      } else {
        log('⚠️ No offline advisory data found for dropdowns.');
      }

      return null;
    }
  }

  bool isLoadingVariety = false;
  Future<void> getcropvariety(var cropId, {offlineCropVariety}) async {
    logger.i(offlineCropVariety);
    cropVarietyList.clear();
    diseaseListData.clear();
    pestListData.clear();
    physiologicalDisorder.clear();
    cropStageListData.clear();
    bool hasInternet = await Utils.hasInternetConnection();
    if (hasInternet) {
      var resp = await FarmerServices().getcropsvariety(cropId);
      if (resp != null) {
        cropVarietyList.assign(resp);
        diseaseListData.assignAll(resp.disease ?? []);
        pestListData.assignAll(resp.pest ?? []);
        cropStageListData.assignAll(resp.cropStage ?? []);
        physiologicalDisorder.assignAll(resp.physiologicalDisorder ?? []);
      }
    } else {
      if (offlineCropVariety != null) {
        cropVarietyList.assign(CropVarietyModel.fromJson(offlineCropVariety));
        diseaseListData.assign(DiseaseModel.fromJson(offlineCropVariety));
        pestListData.assign(PestModel.fromJson(offlineCropVariety));
        cropStageListData.assign(CropStageModel.fromJson(offlineCropVariety));
        physiologicalDisorder
            .assign(PhysiologicalDisorder.fromJson(offlineCropVariety));
      }
    }
  }

  Future<CropStageDiseasePestModel> getCropStageData(
    var cropId,
    var cropStageId,
    var farmBlockId, {
    Map<String, dynamic>? offlineCropStage,
  }) async {
    diseaseListData.clear();
    pestListData.clear();

    final hasInternet = await Utils.hasInternetConnection();

    if (hasInternet) {
      final resp = await FarmerServices()
          .getDiseasePestForCropStage(cropId, cropStageId, farmBlockId);

      if (resp != null) {
        return CropStageDiseasePestModel(
          disease: resp.disease,
          pest: resp.pest,
        );
      }
    } else if (offlineCropStage != null) {
      // Handle offline case - parse the stored JSON
      diseaseListData.assign(DiseaseModel.fromJson(offlineCropStage));
      pestListData.assign(PestModel.fromJson(offlineCropStage));
      return CropStageDiseasePestModel.fromJson(offlineCropStage);
    }

    return CropStageDiseasePestModel(
      disease: [],
      pest: [],
    );
  }

//Code Ends Here===============================================================================================

  RxString cropName = ''.obs;
  RxString cropVarietyName = ''.obs;
  var selectedCrop;
  RxString farmerName = ''.obs;
  RxString farmBlockName = ''.obs;

  ///***********SET NEW FIELDS************///
  RxString canopyName = ''.obs;
  RxString leafColorName = ''.obs;
  RxString stressConditionName = ''.obs;
  RxString stressLevelName = ''.obs;
  RxString selectedLeafColor = ''.obs;
  RxString selectedStageName = ''.obs;
  RxString clusterName = ''.obs;

  ///?
  Future<void> saveFormData({required Map<String, dynamic> data}) async {
    if (Get.find<DashboardController>().role == "7") {
      farmerName.value = Get.find<DashboardController>().firstname +
          " " +
          Get.find<DashboardController>().lastname;
    }
    if (cropName.value.isNotEmpty) {
      data['cropName'] = cropName.value;
    }
    if (cropVarietyName.value.isNotEmpty) {
      data['cropVarietyName'] = cropVarietyName.value;
    }
    if (farmerName.value.isNotEmpty) {
      data['farmerName'] = farmerName.value;
    }
    if (farmBlockName.value.isNotEmpty) {
      data['farmBlockName'] = farmBlockName.value;
    }

    if (selectedStageName.value.isNotEmpty) {
      data['cropStage'] = selectedStageName.value;
    }

    if (clusterName.value.isNotEmpty) {
      data['clusterName'] = clusterName.value;
    }

    ///***********SET NEW FIELDS**************///
    if (canopyName.value.isNotEmpty) {
      data['canopyLevelName'] = canopyName.value;
    }
    if (leafColorName.value.isNotEmpty) {
      data['leafColorName'] = leafColorName.value;
    }

    if (stressConditionName.value.isNotEmpty) {
      data['stressConditionName'] = stressConditionName.value;
    }
    if (stressLevelName.value.isNotEmpty) {
      data['stressLevelName'] = stressLevelName.value;
    }

    ///*************END****************///

    if (audioFile != null) {
      data['audioFile'] = await _convertAudioToBase64(audioFile!);
    }
    if (image1 != null) {
      data['image1'] = await _convertImageToBase64(image1!.imageFile);
    }
    if (image2 != null) {
      data['image2'] = await _convertImageToBase64(image2!.imageFile);
    }
    if (image3 != null) {
      data['image3'] = await _convertImageToBase64(image3!.imageFile);
    }
    if (image4 != null) {
      data['image4'] = await _convertImageToBase64(image4!.imageFile);
    }
    if (image5 != null) {
      data['image5'] = await _convertImageToBase64(image5!.imageFile);
    }
    if (image6 != null) {
      data['image6'] = await _convertImageToBase64(image6!.imageFile);
    }
    final box = await Hive.openBox<String>('pendingForms');
    await box.add(jsonEncode(data));

    // Convert formData to JSON string for storing
    // String formJson = jsonEncode(data);
    // storedData.add(formJson);

    // // Save the list of forms to SharedPreferences
    // await prefs.setStringList('pendingForms', storedData);
    logger.d('Form saved locally!');
    Fluttertoast.showToast(msg: 'advisorySavedLocally'.tr);
    Get.back();
  }

  Future<List<Map<String, dynamic>>> getSavedForms() async {
    final box = await Hive.openBox<String>('pendingForms');
    return box.values
        .map((e) => jsonDecode(e) as Map<String, dynamic>)
        .toList();
  }

  Future<void> deleteSavedForm(int index) async {
    final box = await Hive.openBox<String>('pendingForms');
    await box.deleteAt(index);
  }

  var uploadingSavedForms = false.obs;
  Future<void> uploadSavedForms(
      {required Map<String, dynamic> data, required int index}) async {
    bool hasInternet = await Utils.hasInternetConnection();
    final backupImageBase64s = <String, String>{};
    final backupAudioBase64 = data['audioFile'];
    if (hasInternet) {
      try {
        uploadingSavedForms(true);
        if (data.containsKey('audioFile') && data['audioFileName'].isNotEmpty) {
          audioFile = await _decodeBase64ToFile(
              data['audioFile'], data['audioFileName']);
          audioPath = audioFile!.path;
          audioFileName = data['audioFileName'].split(".")[0];
        }
        if (data.containsKey('image1') && data['image1'].isNotEmpty) {
          image1 = GPSImage(0, 0, File(''), ''); // Initialize image1
          image1!.imageFile =
              await _decodeBase64ToFile(data['image1'], 'image1.jpg');
          image1!.fileName =
              '${DateTime.now().microsecondsSinceEpoch}imageFile${pathh.extension(image1!.imageFile.path)}';
          backupImageBase64s["image1"] = data['image1'];
        }
        if (data.containsKey('image2') && data['image2'].isNotEmpty) {
          image2 = GPSImage(0, 0, File(''), ''); // Initialize image2
          image2!.imageFile =
              await _decodeBase64ToFile(data['image2'], 'image2.jpg');
          image2!.fileName =
              '${DateTime.now().microsecondsSinceEpoch}imageFile${pathh.extension(image2!.imageFile.path)}';
          backupImageBase64s["image2"] = data['image2'];
        }
        if (data.containsKey('image3') && data['image3'].isNotEmpty) {
          image3 = GPSImage(0, 0, File(''), ''); // Initialize image3
          image3!.imageFile =
              await _decodeBase64ToFile(data['image3'], 'image3.jpg');
          image3!.fileName =
              '${DateTime.now().microsecondsSinceEpoch}imageFile${pathh.extension(image3!.imageFile.path)}';
          backupImageBase64s["image3"] = data['image3'];
        }
        if (data.containsKey('image4') && data['image4'].isNotEmpty) {
          image4 = GPSImage(0, 0, File(''), ''); // Initialize image4
          image4!.imageFile =
              await _decodeBase64ToFile(data['image4'], 'image4.jpg');
          image4!.fileName =
              '${DateTime.now().microsecondsSinceEpoch}imageFile${pathh.extension(image4!.imageFile.path)}';
          backupImageBase64s["image4"] = data['image4'];
        }
        if (data.containsKey('image5') && data['image5'].isNotEmpty) {
          image5 = GPSImage(0, 0, File(''), ''); // Initialize image5
          image5!.imageFile =
              await _decodeBase64ToFile(data['image5'], 'image5.jpg');
          image5!.fileName =
              '${DateTime.now().microsecondsSinceEpoch}imageFile${pathh.extension(image5!.imageFile.path)}';
          backupImageBase64s["image5"] = data['image5'];
        }
        if (data.containsKey('image6') && data['image6'].isNotEmpty) {
          image6 = GPSImage(0, 0, File(''), ''); // Initialize image6
          image6!.imageFile =
              await _decodeBase64ToFile(data['image6'], 'image6.jpg');
          image6!.fileName =
              '${DateTime.now().microsecondsSinceEpoch}imageFile${pathh.extension(image6!.imageFile.path)}';
          backupImageBase64s["image6"] = data['image6'];
        }

        data.remove('audioFile');
        data.remove('image1');
        data.remove('image2');
        data.remove('image3');
        data.remove('image4');
        data.remove('image5');
        data.remove('image6');
        await generateTicket(offlineData: data);
        if (isS3DataSuccessfullyLoaded) {
          await deleteSavedForm(index);
        } else {
          // Reinsert base64 images and audio on failure
          data['audioFile'] = backupAudioBase64;
          data.addAll(backupImageBase64s);
          Fluttertoast.showToast(msg: 'Failed to upload. Will retry later.');
          debugPrint('Images added back to data for retry.');
        }
      } catch (e) {
        data['audioFile'] = backupAudioBase64;
        data.addAll(backupImageBase64s);
        Fluttertoast.showToast(msg: 'Upload failed. Retrying later.');
        debugPrint('Upload exception: $e');
      } finally {
        uploadingSavedForms(false);
      }
    } else {
      Fluttertoast.showToast(msg: 'Check your internet connection...'.tr);
    }
  }

  void clearVariablesOfSavedForm() {
    audioFile = null;
    audioPath = "";
    audioFileName = "";
    image1 = null;
    image2 = null;
    image3 = null;
    image4 = null;
    image5 = null;
    image6 = null;
  }

  Future<String> _convertImageToBase64(File image) async {
    List<int> imageBytes = await image.readAsBytes();
    return base64Encode(imageBytes);
  }

  Future<String> _convertAudioToBase64(File audioFile) async {
    List<int> audioBytes = await audioFile.readAsBytes();
    return base64Encode(audioBytes);
  }

  Future<File> _decodeBase64ToFile(String base64String, String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    final filePath = '${directory.path}/$fileName';
    final bytes = base64Decode(base64String);
    return File(filePath)..writeAsBytesSync(bytes);
  }

  ///
  ///
  ///
  ///
  ///
  ///
  ///
  ///
  ///
  ///
  ///
  ///? New Code For Offline Advisory
  Future getDataForOfflineAdvisory(farmerId) async {
    SecureStorage secureStorage = SecureStorage();
    // Check network connectivity
    bool hasInternet = await Utils.hasInternetConnection();

    if (hasInternet) {
      await get(
        url: ApiEndPoints.getDataForOfflineAdvisory,
        params: {
          'farmerId': farmerId,
        },
        isCompanyId: false,
      ).then((value) async {
        logger.w(value.data);
        if (value.data['status'] == 'success') {
          Map<String, dynamic> storedData = {
            'farmerId': farmerId.toString(),
            'data': value.data,
          };
          await secureStorage.writeSecureData(
            key: "offlineAdvisoryformData",
            value: jsonEncode(storedData),
          );
          log('Data stored securely for offline use');
        } else {
          log('Failed to fetch data for offline advisory');
        }
      }).catchError((err) {
        log('Error fetching data for offline advisory: $err');
      });
    } else {
      log('No internet connection. Unable to Store data for offline advisory.');
    }
  }

  var storedDataForOfflineAdvisory = <Map<String, dynamic>>[].obs;
  Future<Map<String, dynamic>?> retrieveOfflineAdvisoryData(
      String farmerId) async {
    try {
      storedDataForOfflineAdvisory.clear();
      SecureStorage secureStorage = SecureStorage();
      String? jsonData =
          await secureStorage.readSecureStorage(key: "offlineAdvisoryformData");
      if (jsonData != null) {
        Map<String, dynamic> storedData = jsonDecode(jsonData);
        if (storedData['farmerId'] == farmerId) {
          storedDataForOfflineAdvisory.assign(storedData['data']);
          return storedData['data'] as Map<String, dynamic>;
        }
        return null; // Return null if no data is found
        // storedDataForOfflineAdvisory.assign(storedData['data']);
        // return storedData['data'] as Map<String, dynamic>;
      }
      return null; // Return null if no data is found
    } catch (e) {
      log('Error retrieving offline advisory data: $e');
      return null;
    }
  }
}
