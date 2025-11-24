import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:maps_toolkit/maps_toolkit.dart' as mp;
import 'package:meerolink/new_advisory/controller/advisory_controller_farmer.dart';
import 'package:meerolink/new_advisory/model/advisory_details.dart';
import 'package:meerolink/new_advisory/model/gps_image.dart';
import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/api_params.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
// ignore: depend_on_referenced_packages
import 'package:path/path.dart' as pathh;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../utils/Widget/dialog_utils.dart';
import '../../utils/constants.dart';

class AdvisoryDetailsController extends NetworkClient {
  var diseasList = List<dynamic>.empty(growable: true).obs;
  var pestList = List<dynamic>.empty(growable: true).obs;

  final _advisoryController = Get.find<AdvisoryController>();
  var isAdvisoryDetailsLoading = false.obs;
  var isAdvisoryDetailsLoadingError = false.obs;
  var imagesList = List<dynamic>.empty(growable: true).obs;
  var advisoryDetailsList = List<dynamic>.empty(growable: true).obs;
  var responseList = List<dynamic>.empty(growable: true).obs;
  AdvisoryDetails? advisoryDetails;
  TextEditingController farmerResponseController = TextEditingController();
  var isAudioLoadingToS3 = false.obs;
  var isFarmerResponseSubmitting = false.obs;
  GPSImage? uploadFarmerImage1, uploadFarmerImage2, uploadFarmerImage3;
  var isUploadImage1Selected = false.obs;
  var isUploadImage2Selected = false.obs;
  var isUploadImage3Selected = false.obs;
  var isFarmerDataUploadingToS3 = false.obs;
  var isAdvisoryClosed = false.obs;
  var isSubmitingForm = false.obs;

  var isAudioSelected = false.obs;
  // var isRecording = false.obs;

  String audioFileName = '';
  String audioPath = "";
  File? audioFile;

  // var playing = false.obs;
  // var recoding_now = true.obs;
  var isAudioNotPickedError = false.obs;
  // late AudioRecorder audioRecord;
  // late AudioPlayer audioPlayer;

  void advisoryDetailsInit() {
    diseasList.clear();
    pestList.clear();
    farmerResponseController.clear();
    audioFile = null;
    audioFileName = '';
    audioPath = "";
    isAudioSelected.value = false;
    isAudioNotPickedError.value = false;
    isUploadImage1Selected.value = false;
    isUploadImage2Selected.value = false;
    isUploadImage3Selected.value = false;
    isAdvisoryClosed.value = false;
    _advisoryController.initS3Data();
    initAudioVariables();
  }

  var detailsKey = GlobalKey<FormState>();
  // ignore: prefer_typing_uninitialized_variables
  var s3Month, s3Year;
  var isDataLoadingOnS3 = false.obs;
  var selectedRecordingLanguage = "".obs;

  Future<void> validateData(var id, bool isClosed) async {
    try {
      isSubmitingForm(true);
      debugPrint(advisoryDetails!.advisory![0].createDate!);
      var createDate = advisoryDetails!.advisory![0].createDate!.split("-");
      s3Year = int.parse(createDate[0].toString());
      s3Month = int.parse(createDate[1].toString());

      if (isAudioSelected.value) {
        if (selectedRecordingLanguage.isEmpty) {
          DialogUtils.getwarningsnack("Please select recording language".tr);
          return;
        }
        if (audioPath.isEmpty) {
          isAudioNotPickedError.value = true;
        } else {
          var isAudioUploaded =
              await _advisoryController.uploadAudioImageDataToS3(
                  uploadFile: audioFile!,
                  id: id,
                  bucketYear: s3Year,
                  bucketMonth: s3Month,
                  isAudio: true,
                  fileName: '$audioFileName.wav');
          if (isAudioUploaded) {
            if (uploadFarmerImage1 != null ||
                uploadFarmerImage2 != null ||
                uploadFarmerImage3 != null) {
              await uploadImageToS3(id, isClosed);
            } else {
              await submitFarmerResponse(id, isClosed);
            }
          } else {
            Fluttertoast.showToast(msg: 'serverError'.tr);
          }
          // uploadAudioToS3(id);
        }
      } else {
        var istextValidated = detailsKey.currentState!.validate();
        if (istextValidated == true) {
          debugPrint('Text Valid ');

          if (uploadFarmerImage1 != null ||
              uploadFarmerImage2 != null ||
              uploadFarmerImage3 != null) {
            await uploadImageToS3(id, isClosed);
          } else {
            await submitFarmerResponse(id, isClosed);
          }
          // submitFarmerResponse(id);
        } else {
          debugPrint('Text Invalid');
        }
      }
    } finally {
      isSubmitingForm(false);
    }
  }

  Future uploadImageToS3(var id, bool isClosed) async {
    if (uploadFarmerImage1 != null) {
      var upLoadResult = await _advisoryController.uploadAudioImageDataToS3(
          uploadFile: uploadFarmerImage1!.imageFile,
          id: id,
          bucketYear: s3Year,
          bucketMonth: s3Month,
          isAudio: false,
          fileName: uploadFarmerImage1!.fileName);
      if (upLoadResult != true) {
        return;
      }
    }
    if (uploadFarmerImage2 != null) {
      var upLoadResult = await _advisoryController.uploadAudioImageDataToS3(
          uploadFile: uploadFarmerImage2!.imageFile,
          id: id,
          bucketYear: s3Year,
          bucketMonth: s3Month,
          isAudio: false,
          fileName: uploadFarmerImage2!.fileName);
      if (upLoadResult != true) {
        return;
      }
    }
    if (uploadFarmerImage3 != null) {
      var upLoadResult = await _advisoryController.uploadAudioImageDataToS3(
          uploadFile: uploadFarmerImage3!.imageFile,
          id: id,
          bucketYear: s3Year,
          bucketMonth: s3Month,
          isAudio: false,
          fileName: uploadFarmerImage3!.fileName);
      if (upLoadResult != true) {
        return;
      }
    }
    submitFarmerResponse(id, isClosed);
  }
var physiologicalDisorderList = List<dynamic>.empty(growable: true).obs;
  var nutrientDeficiencyList = List<dynamic>.empty(growable: true).obs;
  Future<void> loadAdvisoryDetailData(var id) async {
    isAdvisoryDetailsLoading.value = true;
    advisoryDetailsList.clear();
    imagesList.clear();
    responseList.clear();
     physiologicalDisorderList.clear();
    nutrientDeficiencyList.clear();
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
        imagesList.addAll(advisoryDetails!.photo as Iterable);
        responseList.addAll(advisoryDetails!.response as Iterable);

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
      Fluttertoast.showToast(msg: 'Something Went wrong!!!');
      isAdvisoryDetailsLoading.value = false;
      isAdvisoryDetailsLoadingError.value = true;
    });
  }

  Future submitFarmerResponse(var id, bool isClosed) async {
    isFarmerResponseSubmitting.value = true;
    isAdvisoryClosed.value = true;
    Map<String, dynamic> data = {};
    data[ApiParams.id] = id;
    data[ApiParams.audioLanguageCode] = selectedRecordingLanguage.value;
    data[ApiParams.response] =
        isAudioSelected.value ? '' : farmerResponseController.text;
    data[ApiParams.audioFileName] =
        isAudioSelected.value ? "$audioFileName.wav" : '';
    data[ApiParams.createIP] = '-';
    data[ApiParams.status] = isClosed ? 'Close' : 'Send Back to Agronomist';
    data[ApiParams.photoFileName] =
        '${uploadFarmerImage1 != null ? uploadFarmerImage1!.fileName.trim() : ''.trim()}${uploadFarmerImage2 != null && uploadFarmerImage1 == null ? uploadFarmerImage2!.fileName.trim() : uploadFarmerImage2 != null && uploadFarmerImage1 != null ? ',${uploadFarmerImage2!.fileName}'.trim() : ''.trim()}${uploadFarmerImage3 != null && uploadFarmerImage1 == null && uploadFarmerImage2 == null ? uploadFarmerImage3!.fileName.trim() : uploadFarmerImage3 != null && (uploadFarmerImage1 != null || uploadFarmerImage2 != null) ? ',${uploadFarmerImage3!.fileName}' : ''.trim()}'
            .trim();

    await post(
            url: ApiEndPoints.storeFarmerAction,
            params: data,
            isCompanyId: false)
        .then((value) async {
      if (value.data['status'] == "success") {
        //await getAdvisoryData();
        isFarmerResponseSubmitting.value = false;
        isAdvisoryClosed.value = false;
        await loadAdvisoryDetailData(id);
        Get.back();
      } else {
        isFarmerResponseSubmitting.value = false;
        isAdvisoryClosed.value = false;
        Fluttertoast.showToast(msg: '${value.data['msg']}');
      }
    }).catchError((err) {
      Fluttertoast.showToast(msg: 'serverError'.tr);
      isFarmerResponseSubmitting.value = false;
      isAdvisoryClosed.value = false;
      debugPrint('Error in storeFarmerAction is $err');
    });
  }

//Pick Image

  final ImagePicker _picker = ImagePicker();
  Future<void> pickImage(int index) async {
    var selectedImage = await _picker.pickImage(source: ImageSource.camera);
    if (selectedImage != null) {
      var pickedImage = File(selectedImage.path);
      addImageToList(pickedImage, index);
    }
  }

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
        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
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
    var isImageWithinSizeLimit = _advisoryController.getFileSize(imageFile);
    if (isImageWithinSizeLimit) {
      LatLng? currentLatLng;
      //check current location location of image
      currentLatLng = await getCurrentLatLng();
      //LatLng(37.80557957831826, -122.39785384386778)
      // getCurrentLatLng();
      //     const LatLng(37.80557957831826, -122.39785384386778);
      // debugPrint('${currentLatLng.latitude}');
      logger.d(currentLatLng.toString());

      if (currentLatLng != null) {
        mp.LatLng latLng =
            mp.LatLng(currentLatLng.latitude, currentLatLng.longitude);
        var isValidImage =
            _advisoryController.checkLocationIfInsidePolygon(latLng);
        if (isValidImage) {
          debugPrint('Valid Image');
          if (index == 1) {
            uploadFarmerImage1 = GPSImage(
                currentLatLng.latitude,
                currentLatLng.longitude,
                imageFile,
                '${DateTime.now().microsecondsSinceEpoch}imageFile${pathh.extension(imageFile.path)}');
            isUploadImage1Selected.value = true;
          } else if (index == 2) {
            uploadFarmerImage2 = GPSImage(
                currentLatLng.latitude,
                currentLatLng.longitude,
                imageFile,
                '${DateTime.now().microsecondsSinceEpoch}imageFile${pathh.extension(imageFile.path)}');
            isUploadImage2Selected.value = true;
          } else {
            uploadFarmerImage3 = GPSImage(
                currentLatLng.latitude,
                currentLatLng.longitude,
                imageFile,
                '${DateTime.now().microsecondsSinceEpoch}imageFile${pathh.extension(imageFile.path)}');
            isUploadImage3Selected.value = true;
          }
        } else {
          Fluttertoast.showToast(msg: 'farmblockLocationError'.tr);
        }
      } else {
        Fluttertoast.showToast(msg: 'allowLocAccess'.tr);
      }
    } else {
      Fluttertoast.showToast(msg: 'imageSizeNote'.tr);
    }
  }

//Archive

  var isAdvisoryArchived = false.obs;

  Future<void> archiveAdvisory(var id) async {
    final controller = Get.find<AdvisoryController>();
    isAdvisoryArchived.value = true;
    Map<String, dynamic> data = {};
    data[ApiParams.id] = id;

    data[ApiParams.createIP] = '-';

    await post(
            url: ApiEndPoints.archiveAdvisory, params: data, isCompanyId: false)
        .then((value) async {
      if (value.data['status'] == "success") {
        Fluttertoast.showToast(msg: '${value.data['msg']}');
        //await getAdvisoryData();
        isAdvisoryArchived.value = false;
        controller.getAdvisoryData();
        // call advisory detail
        Get.close(1);
      } else {
        isAdvisoryArchived.value = false;
        Fluttertoast.showToast(msg: '${value.data['msg']}');
      }
    }).catchError((err) {
      Fluttertoast.showToast(msg: 'serverError'.tr);
      isAdvisoryArchived.value = false;
      debugPrint('Error in archiveAdvisory is $err');
    });
  }

//==============================================AUDIO==========================================================

//Audio variables
  var isAudioRecordingNow = true.obs;
  var isAudioRecordingEmpty = false.obs;
  var isAudioRecordingPlaying = false.obs;
  var isAudioRecordingStarted = false.obs;
  late AudioRecorder audioRecorderObject;
  late AudioPlayer audioPlayerOject;

  void initAudioVariables() {
    isAudioRecordingNow.value = true;
    isAudioRecordingEmpty.value = false;
    isAudioRecordingPlaying.value = false;
    isAudioRecordingStarted.value = false;
    audioPlayerOject = AudioPlayer();
    audioRecorderObject = AudioRecorder();
    onlineAudioPlayerOject = AudioPlayer();
    selectedIndex = -1;
    isOnlineAudioRecordingPlaying.value = false;
  }

  void initVariablesForCreateResponse() {
    isAudioRecordingNow.value = true;
    isAudioRecordingEmpty.value = false;
    isAudioRecordingPlaying.value = false;
    isAudioRecordingStarted.value = false;
    farmerResponseController.clear();
    audioFile = null;
    audioFileName = '';
    audioPath = "";
    isAudioSelected.value = false;
    isAudioNotPickedError.value = false;
    isUploadImage1Selected.value = false;
    isUploadImage2Selected.value = false;
    isUploadImage3Selected.value = false;
    uploadFarmerImage1 = null;
    uploadFarmerImage2 = null;
    uploadFarmerImage3 = null;
    isAdvisoryClosed.value = false;
    _advisoryController.initS3Data();
  }

  void audioDisposeMethod() {
    audioPlayerOject.dispose();
    audioRecorderObject.dispose();
  }

//Start Recording==============================================================================================
  Future<void> startAudioRecording() async {
    try {
      if (await audioRecorderObject.hasPermission()) {
        final Directory appDirectory = await getApplicationDocumentsDirectory();
        final String filePath = pathh.join(appDirectory.path,
            DateTime.now().microsecondsSinceEpoch.toString());
        await audioRecorderObject.start(
            const RecordConfig(encoder: AudioEncoder.wav),
            path: filePath);
        isAudioRecordingStarted.value = true;
      }
    } catch (e) {
      debugPrint("Error startAudioRecording  is $e");
    }
  }
//Code Ends Here===============================================================================================

//Stop and Save Recording======================================================================================
  Future<void> stopAudioRecording() async {
    try {
      String? path = await audioRecorderObject.stop();
      debugPrint('path is $path');
      isAudioRecordingNow.value = false;
      isAudioRecordingStarted.value = false;

      audioPath = path!;
      audioFile = File(audioPath);
      audioFileName =
          '${DateTime.now().microsecondsSinceEpoch}${pathh.extension(audioFile!.path)}';
      // isAudioNotPickedError.value = false;
    } catch (e) {
      debugPrint("Error in stopAudioRecording is $e");
      //isAudioNotPickedError.value = true;
    }
  }
//Code Ends Here===============================================================================================

//Play Recording===============================================================================================
  Future<void> playAudioRecording(String audioFile) async {
    debugPrint('audioFilePath is $audioFile');
    if (audioFile.isEmpty) {
      Fluttertoast.showToast(msg: 'Invalid audio file');
    } else {
      try {
        isAudioRecordingPlaying.value = true;
        Source urlSource = UrlSource(audioFile);
        debugPrint("state $urlSource ");
        await audioPlayerOject.play(urlSource);
        // Add an event listener to be notified when the audio playback completes
        audioPlayerOject.onPlayerStateChanged.listen((PlayerState state) {
          debugPrint("state  $state");
          log(isAudioRecordingPlaying.value.toString());
          if (state == PlayerState.completed) {
            isAudioRecordingPlaying.value = false;
          }
        });
      } catch (e) {
        Fluttertoast.showToast(msg: 'Error in playing audio file');
        debugPrint("AUDIO playAudioRecording error $e");
      }
    }
  }
//Code Ends Here===============================================================================================

//Pause Recording==============================================================================================
  Future<void> pauseAudioRecording() async {
    try {
      isAudioRecordingPlaying.value = false;
      await audioPlayerOject.pause();
    } catch (e) {
      print("Error in pauseAudioRecording $e");
    }
  }
//Code Ends Here===============================================================================================

//Delete Recording==============================================================================================
  Future<void> deleteAudioRecording() async {
    if (audioPath.isNotEmpty) {
      try {
        isAudioRecordingNow.value = true;

        File file = File(audioPath);
        if (file.existsSync()) {
          file.deleteSync();
          isAudioRecordingPlaying.value = false;
        }
      } catch (e) {
        print("Error in deleting file is $e");
      }
      audioPath = "";
      audioFile = null;
      audioFileName = '';
    }
  }
//Code Ends Here================================================================================================

//Online AudioPlayer============================================================================================
  int selectedIndex = -1;
  late AudioPlayer onlineAudioPlayerOject;
  var isOnlineAudioRecordingPlaying = false.obs;

  void playOnlineAudio(var index, String path) {
    debugPrint('$index $selectedIndex');
    if (index == selectedIndex &&
        isOnlineAudioRecordingPlaying.value == false) {
      debugPrint('1');

      playOnlineAudioRecording(path);
    } else {
      debugPrint('3');
      onlineAudioPlayerOject.stop();
      isOnlineAudioRecordingPlaying.value = false;
    }
  }

  //Online Playing Function
  //Play Recording===============================================================================================
  Future<void> playOnlineAudioRecording(String audioFile) async {
    debugPrint('audioFilePath is $audioFile');
    if (audioFile.isEmpty) {
      Fluttertoast.showToast(msg: 'Invalid audio file');
    } else {
      try {
        isOnlineAudioRecordingPlaying.value = true;
        Source urlSource = UrlSource(audioFile);
        await onlineAudioPlayerOject.play(urlSource);
        // Add an event listener to be notified when the audio playback completes
        onlineAudioPlayerOject.onPlayerStateChanged.listen((PlayerState state) {
          if (state == PlayerState.completed) {
            isOnlineAudioRecordingPlaying.value = false;
          }
        });
      } catch (e) {
        Fluttertoast.showToast(msg: 'Error in playing audio file');
        debugPrint("AUDIO playAudioRecording error $e");
      }
    }
  }
//Code Ends Here===============================================================================================

//Pause Recording==============================================================================================
  Future<void> pauseOnlineAudioRecording() async {
    try {
      isOnlineAudioRecordingPlaying.value = false;
      await onlineAudioPlayerOject.pause();
    } catch (e) {
      print("Error in pauseAudioRecording $e");
    }
  }
//Code Ends Here===============================================================================================

//==============================================END OF AUDIO CODE==============================================
}
