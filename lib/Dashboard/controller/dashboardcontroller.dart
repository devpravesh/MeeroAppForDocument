// ignore_for_file: prefer_typing_uninitialized_variables, non_constant_identifier_names, strict_top_level_inference

import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io' show NetworkInterface, Platform;
import 'dart:ui';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:meerolink/Dashboard/Models/contactusmodel.dart';
import 'package:meerolink/Dashboard/Models/updatePhoto.dart';
import 'package:meerolink/Dashboard/services.dart';
import 'package:meerolink/Stickering/controller/controller.dart';
import 'package:meerolink/Views/profileModel.dart';
import 'package:meerolink/utils/Analytics/analytics.dart';
import 'package:meerolink/utils/Notification/notification_services.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/api_params.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:meerolink/utils/sharedPrefrences/sharedPrefrences.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../NFT/nftmodel.dart';
import '../../Plan_Payment/View/payment_index.dart';
import '../../login/Model/loginModel.dart';
import '../../utils/Packages/storage.dart';
import '../../utils/Widget/loading.dart';
import '../../utils/colors.dart';
import '../../utils/constants.dart';
import '../../utils/routes.dart';
import '../Models/dailydataModel.dart';
import '../Models/monthlydatamodel.dart';
import '../Models/weeklydataModel.dart';

class DashboardController extends NetworkClient {
  final SecureStorage secureStorage = SecureStorage();
  late ProfilePhotoUpdateResponse photoUpdateResponse;
  var isPhotoUploaded = false.obs;
  var ipadd;
  var api_token;
  var userId;
  var gatewayId;
  var firstname;
  var lastname;
  var salutaion;
  var role;
  var companyId;
  var farmerId;
  var deviceimei = "1";
  var language = 'en';
  var linkingRequestPending = 0;

  RxBool payLaterValue = false.obs;

  var isCropLevelData = false;
  bool? isFPO;
  bool? isBMCOpted;
  bool? isPaymentApplicable;
  int? paymentDueDays;
  List? moisturesensors;
  RxList<DailydataModel> dailydataresp = <DailydataModel>[].obs;
  RxList<WeeklydataModel> weeklydataresp = <WeeklydataModel>[].obs;
  RxList<MonthlydataModel> monthlydataresp = <MonthlydataModel>[].obs;
  RxList<ProfileModel> profileresp = <ProfileModel>[].obs;
  RxBool isLoading = false.obs;
  RxBool isprofileLoading = true.obs;
  var isChartSelected = true;
  var isSoilTestKitOpted = false;
  // final DashboardBloc dashboardBloc = DashboardBloc();
  RxString? error;
  var dataEntryAt;
  var isCompanyWebsiteMapped = false.obs;

  @override
  void onInit() async {
    api_token = await secureStorage.readSecureStorage(key: MLconst.apiToken);
    userId = await secureStorage.readSecureStorage(key: MLconst.userId);
    salutaion = await secureStorage.readSecureStorage(key: MLconst.salutation);
    firstname = await secureStorage.readSecureStorage(key: MLconst.firstName);
    lastname = await secureStorage.readSecureStorage(key: MLconst.lastName);
    role = await secureStorage.readSecureStorage(key: MLconst.role);
    companyId = await secureStorage.readSecureStorage(key: MLconst.companyId);
    farmerId = await secureStorage.readSecureStorage(key: MLconst.farmerId);
    language =
        await secureStorage.readSecureStorage(key: MLconst.language) ?? "en";
    _setUsers();
    log('Pay Later Value-----$payLaterValue');
    log(api_token, name: "API Token");
    log(userId.toString(), name: "UserId");
    log(farmerId.toString(), name: "farmerId");
    log(role.toString(), name: "Role");
    _setUsers();
    // updateLanguage();
    super.onInit();
    error = ''.obs;
    await updateLanguage();
    await getRefreshData();
    if (role == "2" || role == "3" || role == "7" || role == "12") {
      await getProfile();
    } else {
      isprofileLoading(false);
    }
    checkversion();
    await getfcmtoken();
    checkconnection();
    await getdeviceInfo();
    // debugPrint(
    //     'Dashboard controller getting called${(refreshResp[0].isMoistureSensorOpted ?? false) && role != "17"}');
    getMoistureSensorDistrictCrop();

    NotificationService().ifClickNotification();
  }

  Future<void> _setUsers() async {
    AnalyticsService().setUserId(userId);
    AnalyticsService().setUserProperty('UserName', "$firstname $lastname");
  }

  Future updateLanguage() async {
    // var language = await secureStorage.readSecureStorage(key: MLconst.language);
    // debugPrint('language is ${language}');
    var lan = await SessionManager().getString(SessionManager.language);
    log(lan.toString(), name: "From Dashboard Controller");
    if (lan == null) {
      await DashboardServices().updateLanguage('en');
    } else {
      await DashboardServices().updateLanguage(lan);
    }
  }

  getdeviceInfo() async {
    final DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();
    // var data;
    if (Platform.isIOS) {
      var data = await deviceInfoPlugin.iosInfo;
      deviceimei = data.identifierForVendor ?? "1";
    } else {
      var data1 = await deviceInfoPlugin.androidInfo;
      deviceimei = data1.serialNumber;
    }
    logger.d(deviceimei);
  }

  // StreamSubscription<List<ConnectivityResult>> _connectivity;
  final Connectivity _connectivity = Connectivity();
  RxBool isInternetAvailable = true.obs;
  bool _isOfflineCalled = false;
  checkconnection() {
    RxBool isConnected = true.obs;
    _connectivity.onConnectivityChanged.listen((ConnectivityResult result) {
      if (result == ConnectivityResult.none) {
        isInternetAvailable(false);
        isConnected(false);
        logger.d("Not Connected");
        if (!_isOfflineCalled) {
          // Prevent multiple calls
          _isOfflineCalled = true;
          DialogUtils.getwarningsnack("Please check your internet".tr);
        }
      } else {
        try {
          if (refreshResp.isEmpty) {
            // onInit();
          }

          isInternetAvailable(true);
        } finally {
          isConnected(true);
        }
        // Internet connection available
        // Add your desired actions here

        logger.i("Connected");
      }
    });
  }

  final DeviceInfoPlugin _deviceInf = DeviceInfoPlugin();
  String? plantformInfo;

  getfcmtoken() async {
    FirebaseMessaging.instance.requestPermission();
    final fcmToken = await FirebaseMessaging.instance.getToken();
    log(fcmToken.toString(), name: "FCMTOKEN");
    BaseDeviceInfo deviceinfo = await _deviceInf.deviceInfo;
    if (Platform.isAndroid) {
      plantformInfo = 'android';
    } else {
      plantformInfo = 'ios';
    }
    await DashboardServices().pushNotificationToken(
        fcmToken.toString(), plantformInfo!, deviceinfo.data['model']);
  }

  RxString version = "0.0".obs;
  void checkversion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    version.value = packageInfo.version;
  }

  final DashboardServices services = DashboardServices();

  var daydataResponse;
  var weekdataResponse;
  var monthdataResponse;
  Future<void> callMoistureSensorData(var gatewayid) async {
    try {
      isLoading(true);
      final reps = await services.daydata(gatewayid);
      daydataResponse = reps;
      final reps1 = await services.weekdata(gatewayid);
      weekdataResponse = reps1;
      final reps2 = await services.monthdata(gatewayid);
      monthdataResponse = reps2;
    } finally {
      isLoading(false);
    }
  }

  Future getProfile() async {
    try {
      isprofileLoading(true);
      var resp = await DashboardServices().getProfile();

      if (resp != null) {
        profileresp.assign(resp);
      }
      log(resp.toString());
    } finally {
      isprofileLoading(false);
    }
  }

  /// / Contact Us API Calling and Response handling

  var iscontactUsLoading = true.obs;
  var contactusResp = <ContactUsModel>[].obs;
  Future getContactUs() async {
    try {
      iscontactUsLoading(true);
      var resp = await DashboardServices().getContactusdetails();
      if (resp != null) {
        contactusResp.assign(resp);
      }
      log(resp.toString());
    } finally {
      iscontactUsLoading(false);
    }
  }

  /// / / / Logout function

  void logout() async {
    logoutFromServer();
    await secureStorage.deleteAllData().then((value) {
      api_token = null;
      userId = null;
      gatewayId = null;
      Get.delete<DashboardController>(force: true);
      Get.offAllNamed(Routes.onBoarding);
    });
  }

  var isFPOManagementUser = false.obs;

  RxList<LoginModel> refreshResp = <LoginModel>[].obs;

  RxBool dataisrefreshing = true.obs;

  Future getRefreshData() async {
    var response = await DashboardServices().refreshlogindata();
    debugPrint(jsonEncode(response).toString());
    try {
      dataisrefreshing(true);
      if (response != null) {
        refreshResp.assign(response);
        salutaion = refreshResp[0].salutation;
        firstname = refreshResp[0].firstName;
        lastname = refreshResp[0].lastName;
        farmerId = refreshResp[0].farmerId ?? 0;
        isSoilTestKitOpted = refreshResp[0].isSoilTestKitOpted ?? false;
        dataEntryAt = refreshResp[0].dataEntryAt ?? "";
        isFPO = refreshResp[0].isFPO;
        isBMCOpted = refreshResp[0].isBMCOpted;
        isPaymentApplicable = refreshResp[0].isPaymentApplicable;
        paymentDueDays = refreshResp[0].paymentDueDays;
        linkingRequestPending = refreshResp[0].linkingRequestPending ?? 0;
        isCompanyWebsiteMapped.value =
            refreshResp[0].isCompanyWebsiteMapped ?? false;
        var s = jsonEncode(refreshResp[0].moistureSensorsGateways);
        // isPaymentPending.value =
        //     refreshResp[0].moistureSensorsGateways?[0].isPaymentPending ?? "";
        if (!payLaterValue.value) {
          checkPaymentStatus(isPaymentApplicable, paymentDueDays);
        }

        if (role != "1") {
          if (role != "17") {
            debugPrint('Refresh response is ${s.toString()}');
            if (refreshResp[0].isMoistureSensorOpted ?? false) {
              if (refreshResp[0].moistureSensorsGateways != null &&
                  refreshResp[0].moistureSensorsGateways!.isNotEmpty) {
                nodeName.value =
                    refreshResp[0].moistureSensorsGateways?[0].nodeName ?? "";
              }
              gatewayId = refreshResp[0].moistureSensorsGateways!.isNotEmpty
                  ? refreshResp[0].moistureSensorsGateways![0].gatewayId
                  : 0;

              if (gatewayId != 0) await callMoistureSensorData(gatewayId);
            }
          } else {
            isFPOManagementUser(refreshResp[0].isFPOManagementUser == 1);
          }
        }

        if (refreshResp[0].isMeeroSureOpted!) {
          Get.put<StickeringController>(StickeringController());
        }
        moisturesensors = jsonDecode(s);
        log(moisturesensors.toString(), name: "MoistureSensor Varibale");
        log(s.toString(), name: "jsonDecod");
      }
    } finally {
      dataisrefreshing(false);
      // updateLanguage();
      getNFTdata();
    }
  }

  void checkPaymentStatus(bool? isPaymentApplicable, int? paymentDueDays) {
    if (isPaymentApplicable == true && paymentDueDays != null) {
      String message;

      if (paymentDueDays > 7) {
        return; // No dialog if due in more than 7 days
      } else if (paymentDueDays <= 7 && paymentDueDays > 0) {
        message =
            "payment_due_in_days".tr.replaceAll("{days}", "$paymentDueDays");
      } else if (paymentDueDays == 0) {
        message = "payment_due_today".tr;
      } else if (paymentDueDays == -1) {
        message = "payment_overdue".tr;
      } else {
        message = "payment_overdue_pay_now".tr;
      }

      showPaymentDueDialog(
        "PaymentDue".tr, // Title key
        message,
        handlePayment, // Callback for payment logic
        paymentDueDays <= -2 ? MLColors.newAppBarColor : Colors.green,
        paymentDueDays >= -1 ? MLColors.newAppBarColor : null,
      );
    }
  }

  void showPaymentDueDialog(String titleKey, String message,
      VoidCallback onPayNow, Color payNowColor, Color? payLaterColor) {
    Get.dialog(
      Stack(
        children: [
          // The blur background
          Positioned.fill(
            child: BackdropFilter(
              filter:
                  ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0), // Blur intensity
              child: Container(
                color: Colors.black
                    .withOpacity(0.2), // Add some semi-transparent color
              ),
            ),
          ),
          // Center the dialog
          SafeArea(
            child: Center(
                child: PopScope(
              canPop: false, // Disable back button
              child: AlertDialog(
                backgroundColor: Colors.white, // Dialog background
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                title: Text(titleKey), // Translate the title key here
                content: Text(message), // Display the message
                actions: [
                  if (payLaterColor != null)
                    ElevatedButton(
                      onPressed: () {
                        Get.back(); // Close the dialog
                      },
                      style: ButtonStyle(
                        backgroundColor:
                            WidgetStateProperty.all<Color>(payLaterColor),
                        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      child: Text(
                        "PayLater".tr,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ElevatedButton(
                    onPressed: onPayNow,
                    style: ButtonStyle(
                      backgroundColor:
                          WidgetStateProperty.all<Color>(payNowColor),
                      shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    child: Text(
                      "PayNow".tr,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            )),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void handlePayment() {
    if (kDebugMode) {
      logger.d("Debug mode: Skipping payment navigation.");
      Get.back();
      return;
    }
    Get.back();
    Timer.periodic(const Duration(seconds: 3), (timer) {
      const LoadingBox();
    });
    Get.offAll(
        () => const ListOfPaymentDues()); // Navigate to ListOfPaymentDues
  }

  Future<void> showRequestAgainDialog() async {
    Get.dialog(
      AlertDialog(
        title: const Text("Permission Denied"),
        content: const Text("Please grant permission to access storage."),
        actions: [
          TextButton(
            onPressed: () async {
              Get.back(); // Close the dialog
              const permission = Permission.storage;
              final result = await permission.request();
              if (result.isGranted) {
                // Permission granted
              } else if (result.isDenied) {
                // Permission denied again
              } else if (result.isPermanentlyDenied) {
                openAppSettings();
              }
            },
            child: const Text("Request Again"),
          ),
          TextButton(
            onPressed: () {
              Get.back(); // Close the dialog
            },
            child: const Text("Cancel"),
          ),
        ],
      ),
    );
  }

  ///? Geting Certificate
  RxList<NftModel> nftresp = <NftModel>[].obs;
  final RxBool nftisloading = true.obs;
  final Dio _dio = Dio();

  void getNFTdata() async {
    log("calling", name: "getNFTdata");
    try {
      nftisloading(true);
      if (refreshResp[0].cidHash != null) {
        final response = await _dio.get(refreshResp[0].cidHash!);
        var resp = NftModel.fromJson(response.data);
        nftresp.assign(resp);
      }
    } catch (e) {
      logger.d(e);
    } finally {
      nftisloading(false);
    }
  }

  List? farmblockAndNode;
  var nodeName = ''.obs;
  var isPaymentPending = ''.obs;
  Future<bool> updatePhoto(
      {required String fileExtension, required fileName}) async {
    bool isUpdated = false;
    Map<String, dynamic> data = {};
    data[ApiParams.userId] = userId;
    data[ApiParams.farmerId] = farmerId;
    data[ApiParams.fileExtension] = fileExtension;
    data[ApiParams.fileName] = fileName;

    await post(
            url: ApiEndPoints.updateFarmerProfileImage,
            params: data,
            isCompanyId: false)
        .then((value) {
      photoUpdateResponse =
          profilePhotoUpdateResponseFromJson(value.toString());
      if (photoUpdateResponse.status == 'success') {
        Fluttertoast.showToast(msg: 'photoUpdated'.tr);
        isUpdated = true;
        //    isPhotoUploaded.value = false;
      } else {
        Fluttertoast.showToast(msg: photoUpdateResponse.status.toString());

        //   isPhotoUploaded.value = false;
      }
    }).catchError((error) {
      debugPrint('Error in uploadingPhoto is $error');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: "No Internet Connection".tr);
      }

      // isPhotoUploaded.value = false;
    });
    return isUpdated;
  }

  RxBool checkingAccountRequest = false.obs;
  var accountStatus;
  Future checkAccountDeletionRequest() async {
    await get(
            url: ApiEndPoints.checkAccountDeleteRequest,
            params: {},
            isCompanyId: false)
        .then((value) {
      if (value.statusCode == 200) {
        logger.d(value.data['status']);
        accountStatus = value.data['status'];
        return value.data['status'];
      } else {
        return "";
      }
    });
    // return null;
  }

  Future printIps() async {
    try {
      for (var interface in await NetworkInterface.list()) {
        debugPrint('== Interface: ${interface.name} ==');
        for (var addr in interface.addresses) {
          debugPrint(
              '${addr.address} ${addr.host} ${addr.isLoopback} ${addr.rawAddress} ${addr.type.name}');
          ipadd = addr.address;
        }
        return ipadd ?? "192.168.1.8";
      }
    } on Exception catch (e) {
      logger.e(e);
      return "192.168.1.8";
    }
  }

  Future saveAccountDeletionRequest() async {
    var ipadd = await printIps();
    await post(
            url: ApiEndPoints.saveAccountDeleteRequest,
            params: {"ip": ipadd},
            isCompanyId: false)
        .then((value) {
      if (value.statusCode == 200) {
        if (value.data["status"] == "success") {
          DialogUtils.getsuccesssnack(value.data["msg"]);
        } else {
          DialogUtils.getwarningsnack(value.data["msg"]);
        }
      } else {
        DialogUtils.getwarningsnack(value.statusCode.toString());
      }
    });
  }

  Future logoutFromServer() async {
    await get(url: ApiEndPoints.logout, params: {}, isCompanyId: false)
        .then((value) {
      if (value.statusCode == 200) {
        if (value.data["status"] == "success") {
          DialogUtils.getsuccesssnack(value.data["msg"]);
        } else {
          DialogUtils.getwarningsnack(value.data["msg"]);
        }
      } else {
        DialogUtils.getwarningsnack(value.statusCode.toString());
      }
    });
  }

  Future<void> openlink(var url) async {
    if (!await launchUrl(
        mode: LaunchMode.externalApplication, Uri.parse(url))) {
      throw Exception('Could not launch ');
    }
  }

  List? stateDistrict;
  List? crops;
  var selectedStateIndex = 0.obs;
  var selectedDistrict = 0.obs;
  var selectedCrop = 0.obs;
  var selectedFarmer;
  void setDistrict(int districtId) {
    selectedDistrict.value = districtId;
  }

  Future getMoistureSensorDistrictCrop() async {
    await get(
            url: ApiEndPoints.getMoistureSensorDistrictCrop,
            params: {},
            isCompanyId: true)
        .then((value) {
      if (value.statusCode == 200) {
        stateDistrict = value.data['stateDistrict'] ?? [];
        crops = value.data['crop'] ?? [];
      }
    });
  }

  List? moistureSensorDataList;
  Future<List> getMoistureSensorSearchResult({search}) async {
    return await get(
        url: ApiEndPoints.getMoistureSensorSearchResult,
        isCompanyId: true,
        params: {
          "search": search ?? "",
          "cropId": selectedCrop.value,
          "districtId": selectedDistrict.value
        }).then((value) {
      try {
        if (value.statusCode == 200) {
          moistureSensorDataList = value.data["moistureSensor"];
          logger.d(moistureSensorDataList);
          return moistureSensorDataList ?? [];
        }
        return [];
      } catch (e) {
        rethrow;
      }
    });
  }
}
