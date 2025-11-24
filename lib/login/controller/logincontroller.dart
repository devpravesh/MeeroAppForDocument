import 'dart:developer';

import 'package:meerolink/utils/sharedPrefrences/sharedPrefrences.dart';
import 'package:flutter/Material.dart';
import 'package:get/get.dart';

import '../../utils/constants.dart';
import '../../utils/routes.dart';
import '../../utils/Packages/storage.dart';
import '../Model/loginModel.dart';
import '../services/loginservices.dart';

class LoginController extends GetxController {
  final SecureStorage secureStorage = SecureStorage();
  // var language = ''.obs;
  var lang = 'en';
  var imageLoading = true.obs;
  var userMobile = ''.obs;

  @override
  onInit() async {
    // lang = await secureStorage
    //     .readSecureStorage(key: MLconst.language)
    //     .then((value) {
    //   imageLoading.value = false;
    //   log(value.toString(), name: "Language");
    //   return value;
    // });
    lang = (await SessionManager().getString(SessionManager.language)) ?? "en";
    super.onInit();
  }

  RxList<LoginModel> loginResponse = <LoginModel>[].obs;
  var isLoading = false.obs;

  login({@required var user, @required var pass}) async {
    loginResponse.clear();
    await secureStorage.deleteAllData();
    isLoading(true);
    try {
      var response = await LoginServices()
          .login(username: user, password: pass, lang: lang);
      log(response.toString(), name: "controller resp");
      if (response != null) {
        loginResponse.assign(response);
        debugPrint('Farmer Id of FPO ${loginResponse[0].farmerId.toString()}');
        await secureStorage.writeSecureData(
            key: MLconst.apiToken, value: loginResponse[0].apiToken!);
        secureStorage.writeSecureData(
            key: MLconst.userId, value: loginResponse[0].userId.toString());
        secureStorage.writeSecureData(
            key: MLconst.userName, value: loginResponse[0].userName!);

        secureStorage.writeSecureData(
            key: MLconst.salutation, value: loginResponse[0].salutation!);
        secureStorage.writeSecureData(
            key: MLconst.firstName, value: loginResponse[0].firstName!);
        secureStorage.writeSecureData(
            key: MLconst.lastName, value: loginResponse[0].lastName!);
        secureStorage.writeSecureData(
            key: MLconst.role, value: loginResponse[0].role.toString());
        secureStorage.writeSecureData(
            key: MLconst.companyId,
            value: loginResponse[0].companyId.toString());
        secureStorage.writeSecureData(
            key: MLconst.farmerId, value: loginResponse[0].farmerId.toString());
        Get.offAllNamed(Routes.dashboard);
        log(await secureStorage.readSecureStorage(key: MLconst.apiToken));
      }
    } catch (e) {
      log(e.toString(), name: "controller exception");

      // Fluttertoast.showToast(msg: e.toString());
    } finally {
      isLoading(false);
    }
  }
}
