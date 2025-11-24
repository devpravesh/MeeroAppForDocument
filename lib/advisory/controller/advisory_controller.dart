// ignore_for_file: prefer_typing_uninitialized_variables

import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:maps_toolkit/maps_toolkit.dart' as mp;
import 'package:meerolink/Advisory/model/advisory_details.dart';
import 'package:meerolink/Advisory/model/advisory_summary.dart';
import 'package:meerolink/Advisory/view/advisory_details.dart';
import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/api_params.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:path/path.dart' as pathh;
import 'package:record/record.dart';

import '../../../lib copy/Advisory/model/farmblock_list.dart';
import '../../../lib/Farmer/Model/addressModels.dart' as ad;
import '../../../lib/Farmer/services/farmer_services.dart';
import '../../../lib/utils/Widget/dialog_utils.dart';
import '../../../lib/utils/constants.dart';

class AllAdvisoryController extends NetworkClient {
  var diseasList = List<dynamic>.empty(growable: true).obs;
  var pestList = List<dynamic>.empty(growable: true).obs;

//IndexPageInitValues
  void indexScreenInitValues() {
    // diseasList.clear();
    // pestList.clear();
    isFarmBlockSelected.value = false;
    isFarmBlockLoading.value = false;
    isFarmBlockLoadingError.value = false;
    farmBlockList.clear();
    // farmBlockForAdvisory = null;
  }

  RxList<ad.StateModel> stateResp = <ad.StateModel>[].obs;
  RxList<ad.CityPincodeModel> cityAndPincodeResp = <ad.CityPincodeModel>[].obs;

  String? spectralImageUrl;
  List? cluster;

  var selectedmultiSpectralDateAndType;
//Advisory Summary
  var multispectralList = List<dynamic>.empty(growable: true).obs;
  var selectedstate = Rx<ad.State?>(null);
  var selectedcity = Rx<ad.City?>(null);
  var stateId;
  var cityandPincode;
  List cityList = [].obs;
//Farmblock data
  var isFarmBlockSelected = false.obs;

  //===========getFarmblockData=====================
  var isFarmBlockLoading = false.obs;
  var isFarmBlockLoadingError = false.obs;
  var farmBlockList = List<dynamic>.empty(growable: true).obs;
  final dashboardController = Get.find<DashboardController>();
  // FarmBlockForAdvisory? farmBlockForAdvisory;

  //================================================

  //===========LoadAdvisoryforFarmBlock=============
  var isAdvisoryLoading = false.obs;
  var isAdvisoryLoadingError = false.obs;
  var farmBlockId;
  var farmBlockCordinatesList = List<dynamic>.empty(growable: true).obs;
  var advisoryList = List<dynamic>.empty(growable: true).obs;
  AdvisorySummary? advisorySummary;
  Set<Polygon> polygonData = HashSet<Polygon>();
  List<LatLng> polygonLatLngList = [];
  var latLngBounds;
  var farmblockAdvisoryLoading = false.obs;
  var farmblockAdvisoryLoadingError = false.obs;

  var selectedStatus = "All".obs;
  var fromDate = Rxn<DateTime>();
  var toDate = Rxn<DateTime>();
  var searchController = TextEditingController();

  RxString selectedViewOption = ''.obs;
  // Method to select the "From Date"
  void selectFromDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: fromDate.value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != fromDate.value) {
      fromDate.value = picked;
    }
  }

  // Method to select the "To Date"
  void selectToDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: toDate.value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != toDate.value) {
      toDate.value = picked;
    }
  }

  // Method to clear the search field
  void clearSearch() {
    if (selectedStatus.value != "All" ||
        searchController.text.isNotEmpty ||
        selectedstate.value != null ||
        selectedcity.value != null ||
        fromDate.value != null ||
        toDate.value != null) {
      // Clear all fields
      searchController.clear();
      selectedStatus = "All".obs;
      selectedstate.value = null;
      selectedcity.value = null;
      fromDate.value = null;
      toDate.value = null;

      // Close the bottom sheet or dialog if it's open
      Get.back();

      // Call the API to get all data without filters
      getAllAdvisory();
    }
    //  else {
    //   Get.back();
    // }
  }

  void applyFilter() {
    // Validate if at least one filter is applied
    if (selectedStatus.value.isNotEmpty ||
        searchController.text.isNotEmpty ||
        selectedstate.value != null ||
        selectedcity.value != null ||
        fromDate.value != null ||
        toDate.value != null) {
      Get.back();
      getAllAdvisory();
    } else {
      DialogUtils.getwarningsnack("Please select at least one filter.");
    }
  }

  Future getstate() async {
    try {
      // isDropdownLoading(true);
      var res = await FarmerServices().getstate(1);
      if (res != null) {
        stateResp.assign(res);
      }
    } finally {
      // isDropdownLoading(false);
    }
  }

  Future getCityAndPincode(var stateId) async {
    cityAndPincodeResp.clear();
    try {
      // isDropdownLoading(true);
      var res = await FarmerServices().getcityAndPincode(stateId);
      logger.d(res);
      if (res != null) {
        cityAndPincodeResp.assign(res);
        if (cityAndPincodeResp.isNotEmpty) {
          cityList.assign(cityAndPincodeResp[0].city);
        }
      }
    } finally {
      // isDropdownLoading(false);
    }
  }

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

  RxBool isViewAllSelected = true.obs;
  Set<TileOverlay> overlays = <TileOverlay>{};

//Advisory Summary
  Future getAdvisoryData(bool forall,
      {String? status,
      String? search,
      bool mappedAdvisory = false,
      msiMasterId,
      msiType,
      viewMapped}) async {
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
    if (!mappedAdvisory) overlays.clear();
    if (!mappedAdvisory) multispectralList.clear();
    if (!mappedAdvisory) selectedmultiSpectralDateAndType = null;
    if (!mappedAdvisory) spectralImageUrl = null;
    if (!mappedAdvisory) cluster?.clear();
    markers.clear();
    circles.clear();
    polygonLatLngList.clear();
    polygonData.clear();

    // Map<String, dynamic> data = {};
    Map<String, dynamic> data = {
      'msiMasterId': msiMasterId ?? "",
      'msiType': msiType ?? "",
      'viewMapped': viewMapped ?? ""
    };
    data[ApiParams.farmBlockId] = farmBlockId;
    if (forall) data[ApiParams.status] = status;
    if (forall) data["search"] = search;

    await get(
            url: forall
                ? ApiEndPoints.getAdvisoryListToView
                : ApiEndPoints.getPendingDetailsForAgronomist,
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

        //! Create polygon from farmBlockCordinatesList for farmblock
        if (farmBlockCordinatesList.isNotEmpty) {
          for (var item in farmBlockCordinatesList) {
            polygonLatLngList.add(LatLng(
                double.parse(item.latitude), double.parse(item.longitude)));
          }

          // for (var item in polygonLatLngList) {
          //   mapUtil.add(mp.LatLng(item.latitude, item.longitude));
          // }
          latLngBounds = boundsFromLatLngList(polygonLatLngList);
          polygonData.add(Polygon(
            // given polygonId
            zIndex: 4,
            polygonId: const PolygonId('1'),
            points: polygonLatLngList,
            geodesic: false,
            fillColor: Colors.blue.withOpacity(0.0),
            strokeWidth: 5,
            strokeColor: Colors.blue.shade900,
          ));
        }

        //Create custom markers from  advisory list

        if (advisoryList.isNotEmpty) {
          Uint8List customMarker;

          for (var item in advisoryList) {
            customMarker =
                await getImages(getMarkerImage(status: item.status), 100);

            markers.add(Marker(
              // given marker id
              markerId: MarkerId(item.id.toString()),
              // given marker icon
              // ignore: deprecated_member_use
              icon: BitmapDescriptor.fromBytes(customMarker),
              // given position
              position: LatLng(
                  double.parse(item.latitude), double.parse(item.longitude)),
              onTap: () {
                Get.to(() => AdvisoryDetailsScreen(
                          id: item.id.toString(),
                          updateStatus: forall ? false : true,
                        ))!
                    .then((value) async {
                  if (!forall) initFormData();
                  if (!forall) await getAdvisoryData(forall);
                });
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
      Fluttertoast.showToast(msg: 'server error');
      farmblockAdvisoryLoading.value = false;
      farmblockAdvisoryLoadingError.value = true;
    });
  }

  //================================================

  //===========GoToAdvisoryDetails==================
  var isAdvisoryDetailsLoading = false.obs;
  var isAdvisoryDetailsLoadingError = false.obs;
  var imagesList = List<dynamic>.empty(growable: true).obs;
  var advisoryDetailsList = List<dynamic>.empty(growable: true).obs;
  var responseList = List<dynamic>.empty(growable: true).obs;
  var physiologicalDisorderList = List<dynamic>.empty(growable: true).obs;
  var nutrientDeficiencyList = List<dynamic>.empty(growable: true).obs;
  AdvisoryDetails? advisoryDetails;

  Future<void> loadAdvisoryDetailData(var id) async {
    isAdvisoryDetailsLoading.value = true;
    advisoryDetailsList.clear();
    responseList.clear();
    diseasList.clear();
    pestList.clear();
    physiologicalDisorderList.clear();
    nutrientDeficiencyList.clear();
    imagesList.clear();
    Map<String, dynamic> data = {};
    data[ApiParams.id] = id;

    await get(
            url: ApiEndPoints.getAdvisoryDetail,
            params: data,
            isCompanyId: false)
        .then((value) {
      logger.d(value.data);
      advisoryDetails = advisoryDetailsFromJson(value.toString());
      if (advisoryDetails!.status == "success") {
        diseasList.addAll(advisoryDetails?.diseaseList as Iterable);
        pestList.addAll(advisoryDetails?.pestList as Iterable);
        physiologicalDisorderList
            .addAll(advisoryDetails?.physiologicalDisorder as Iterable);
        nutrientDeficiencyList
            .addAll(advisoryDetails?.nutrientDeficiency as Iterable);
        advisoryDetailsList.addAll(advisoryDetails!.advisory as Iterable);
        responseList.addAll(advisoryDetails!.response as Iterable);
        imagesList.addAll(advisoryDetails!.photo as Iterable);
        isAdvisoryDetailsLoading.value = false;
        isAdvisoryDetailsLoadingError.value = false;
      } else {
        debugPrint('value is ${value.data['msg']}');
        isAdvisoryDetailsLoading.value = false;
        isAdvisoryDetailsLoadingError.value = true;
        Fluttertoast.showToast(msg: '${value.data['msg']}');
      }
    }).catchError((err) {
      logger.d(err);
      Fluttertoast.showToast(msg: 'server error');
      isAdvisoryDetailsLoading.value = false;
      isAdvisoryDetailsLoadingError.value = true;
    });
  }

  //================================================

  List<mp.LatLng> mapUtil = [];
  var isPushingOnS3Bucket = false.obs;
  File? audioFile;
  var isImageNotPickedError = false.obs;
  var isAudioNotPickedError = false.obs;
  TextEditingController remarkController = TextEditingController();
  var key = GlobalKey<FormState>();

  void initFormData() {
    remarkController.clear();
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

  Future<void> pauseRecording() async {
    try {
      playing.value = false;

      await audioPlayer.pause();

      //print('Hive Playing Recording ${voiceRecordingsBox.values.cast<String>().toList().toString()}');
    } catch (e) {
      print("Error in AUDIO PAUSED $e");
    }
  }

  //Play Recording
  Future<void> playRecording() async {
    try {
      playing.value = true;
      Source urlSource = UrlSource(audioPath);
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

  var allAdvisoryLoading = false.obs;
  List allAdvisoryResponse = [];
  var totalTicketCount = "".obs;
  var totalFarmerCount = "".obs;
  Future<void> getAllAdvisory() async {
    allAdvisoryLoading(true);
    try {
      var response = await get(
          url: ApiEndPoints.getFarmerListToViewAdvisory,
          params: {
            "status": selectedStatus.value,
            "stateId": selectedstate.value?.stateId ?? "",
            "cityId": selectedcity.value?.cityId ?? "",
            "search": searchController.text,
            "fromDate": fromDate.value != null
                ? DateFormat("yyyy-MM-dd").format(fromDate.value!)
                : "",
            "toDate": toDate.value != null
                ? DateFormat("yyyy-MM-dd").format(toDate.value!)
                : "",
          },
          isCompanyId: true);
      if (response.statusCode == 200) {
        allAdvisoryResponse = response.data['farmer'];
        totalTicketCount.value = response.data['totalTickets'].toString();
        totalFarmerCount.value = response.data['farmerCount'].toString();
      }
    } finally {
      allAdvisoryLoading(false);
    }
  }

  Rxn<FarmBlock> selectedFarmBlock = Rxn<FarmBlock>();

  FarmBlockForAdvisory? farmBlockForAdvisory;
  Future getFarmBlockData(farmerId,
      {bool fromAllAdvisory = false, String? status, search}) async {
    Map<String, dynamic> data = {
      "farmerId": farmerId,
      if (fromAllAdvisory) ApiParams.status: status,
      if (fromAllAdvisory) "search": search
    };

    await get(
            url: ApiEndPoints.getFarmBlockListToViewAdvisory,
            params: data,
            isCompanyId: false)
        .then((value) async {
      farmBlockForAdvisory = farmBlockForAdvisoryFromJson(value.toString());
      if (farmBlockForAdvisory!.status == "success") {
        farmBlockList.addAll(farmBlockForAdvisory!.farmBlock as Iterable);
        isFarmBlockLoading.value = false;
        isFarmBlockLoadingError.value = false;
        if (farmBlockList.isNotEmpty) {
          selectedFarmBlock.value = farmBlockList.first;
          farmBlockId = farmBlockList[0].farmBlockId;
          isFarmBlockSelected.value = true;
          await getAdvisoryData(fromAllAdvisory,
              status: status, search: searchController.text);
        }
      } else {
        debugPrint('value is ${value.data['msg']}');
        isFarmBlockLoading.value = false;
        isFarmBlockLoadingError.value = true;
        Fluttertoast.showToast(msg: '${value.data['msg']}');
      }
    }).catchError((err) {
      Fluttertoast.showToast(msg: 'server error');
      isFarmBlockLoading.value = false;
      isFarmBlockLoadingError.value = true;
    });
  }

  var pendingAdvisoryLoading = false.obs;
  List pendingAdvisoryResponse = [];
  Future<void> getPendingAdvisory() async {
    pendingAdvisoryLoading(true);
    try {
      var response = await get(
          url: ApiEndPoints.getPendingListForAgronomist,
          params: {},
          isCompanyId: true);
      if (response.statusCode == 200) {
        debugPrint(response.data.toString());
        pendingAdvisoryResponse = response.data['advisory'];
      }
    } finally {
      pendingAdvisoryLoading(false);
    }
  }

  Future<void> updateStatus({required String advisoryId}) async {
    var response = await post(
        url: ApiEndPoints.updateAdvisoryViewedByAgronomist,
        params: {"id": advisoryId},
        isCompanyId: false);

    if (response.statusCode == 200) {
      logger.d(response.data);
    } else {
      logger.d(response.data);
    }
  }

  var storingResponse = false.obs;
  Future<void> storeAgrnomistResponse(
      {required String id, String? filename}) async {
    try {
      storingResponse(true);
      var response = await post(
          url: ApiEndPoints.storeAgrnomistResponse,
          params: {
            "id": id,
            "response": remarkController.text,
            "photoFileName": filename ?? "",
            "createIP": Get.find<DashboardController>().deviceimei
          },
          isCompanyId: false);

      if (response.statusCode == 200) {
        if (advisoryList.length > 1) {
          Get.back();
        } else {
          Get.back();
          Get.back();
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
      logger.d(e);
    } finally {
      storingResponse(false);
    }
  }

  var isS3DataSuccessfullyLoaded;
  Future<void> upLoadFile(List<XFile?> imageFiles,
      {required var s3BucketYear,
      required s3BucketMonth,
      required s3BucketId,
      id}) async {
    isPushingOnS3Bucket.value = true;
    List<String> uploadedFileNames = [];

    for (int i = 0; i < imageFiles.length; i++) {
      final XFile? imageFile = imageFiles[i];
      if (imageFile != null) {
        var filename =
            "${DateTime.now().microsecondsSinceEpoch}imageFile${pathh.extension(imageFile.path)}";
        try {
          final response = await postS3(
            url:
                'Uploads/Advisory/$s3BucketYear$s3BucketMonth/$s3BucketId/$filename',
            file: File(imageFile.path),
            isAudio: false,
          );

          if (response.statusCode == 200) {
            debugPrint('Image ${i + 1} uploaded successfully');
            uploadedFileNames.add(filename);
            isS3DataSuccessfullyLoaded = true;
          } else {
            debugPrint('Error uploading image ${i + 1}');
            isS3DataSuccessfullyLoaded = false;
            break;
          }
        } catch (err) {
          Fluttertoast.showToast(msg: 'S3 Bucket Error for image ${i + 1}');
          debugPrint('Server Error on loading S3 bucket image ${i + 1}: $err');
          isS3DataSuccessfullyLoaded = false;
          break;
        }
      } else {
        debugPrint('Image ${i + 1} is null, skipping upload.');
      }
    }

    isPushingOnS3Bucket.value = false;

    final String filenames =
        uploadedFileNames.isNotEmpty ? uploadedFileNames.join(',') : '';

    await storeAgrnomistResponse(id: id, filename: filenames);
  }
}

class GPSImage {
  double latitude;
  double longitude;
  File imageFile;
  String fileName;
  GPSImage(this.latitude, this.longitude, this.imageFile, this.fileName);
}
