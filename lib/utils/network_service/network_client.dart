import 'dart:convert';
import 'dart:io';
import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/utils/Packages/storage.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/network_service/exception.dart';
import 'package:dio/dio.dart';
import 'package:flutter/Material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart' as x;
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:meerolink/utils/utils.dart';

import '../routes.dart';
import 'api_request_queue.dart';

class NetworkClient extends GetxController {
  Dio _dio = Dio();
  String baseUrl = MLconst.apiUrl;  
  NetworkClient() {
    BaseOptions baseOptions = BaseOptions(
      // receiveTimeout: 80 * 1000,
      // connectTimeout: 80 * 1000,
      baseUrl: baseUrl,
      maxRedirects: 2,
      responseType: ResponseType.json,
    );
    _dio = Dio(baseOptions);
    // adding logging interceptor.
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      error: true,
      request: true,
      requestHeader: true,
      responseBody: true,
      responseHeader: true,
    ));
  }

  Future<Response> get(
      {required String url,
      required Map<String, dynamic> params,
      required bool isCompanyId,
      bool shouldCache = false,
      String? id}) async {
    return await ApiRequestQueue().addRequest(() async {
      // Fetch token and userId from SecureStorage instead of the controller
      SecureStorage secureStorage = SecureStorage();
      var apiToken =
          await secureStorage.readSecureStorage(key: MLconst.apiToken);
      var role = await secureStorage.readSecureStorage(
          key: MLconst.role); // Add role if stored in secure storage
      var userId = await secureStorage.readSecureStorage(key: MLconst.userId);
// Convert role to an integer for easier comparison
      int? roleId = int.tryParse(role ?? '');

      // Check if role requires companyId (role is 2, 3, or between 12-17)
      if (roleId != null &&
          (roleId == 2 || roleId == 8 || (roleId >= 12 && roleId <= 17))) {
        var companyId =
            await secureStorage.readSecureStorage(key: MLconst.companyId);

        // Add companyId to params if isCompanyId is true and role requires it
        if (isCompanyId || companyId != null) {
          params.addEntries({'companyId': companyId}.entries);
          logger.d('Company ID added: $companyId');
        }
      }

      ///
      ///
      ///
      ///
      ///
      /// **Check for internet connectivity**
      bool hasInternet = await Utils.hasInternetConnection();
      if (shouldCache && !hasInternet) {
        logger.w("No internet connection. Fetching from local storage...");
        String storageKey = _generateStorageKey(url, params);
        // Fetch from local storage
        var localData = await secureStorage.readSecureStorage(
            key: storageKey); // Example storage key
        if (localData != null) {
          return Response(
            requestOptions: RequestOptions(path: url),
            data: jsonDecode(
                localData), // Ensure data is returned in the same format
            statusCode: 200,
          );
        } else {
          logger.i("API_END_POINT $url");
          logger.w("No internet and no cached data available");
          return Future.error("No internet and no cached data available");
        }
      }

      ///
      ///
      ///
      ///
      ///
      ///

      Response response;
      try {
        var queryParameters = {
          "userId": userId,
          "role": role,
        };
        var headers = {
          "api-token": apiToken,
          "User-Agent": "com.meerolink.app"
        };
        if (id != null) {
          response = await _dio.get('$url/$id',
              queryParameters: queryParameters,
              data: params,
              options: Options(headers: headers));
        } else {
          response = await _dio.get(url,
              queryParameters: queryParameters,
              data: params,
              options: Options(headers: headers));
        }
        // Save response data locally for offline use
        if (shouldCache) {
          await _saveToLocalStorage(url, params, response.data);
        }
        // Check for token in response headers and update it in SecureStorage
        if (response.headers['api-token'] != null) {
          var newToken = response.headers['api-token']?.first;
          if (newToken != null) {
            await _updateToken(
                newToken); // Function to update token in SecureStorage
          }
        }
      } on DioException catch (exception) {
        if (exception.response?.statusCode == 403) {
          // If status code is 403 (INVALIDTOKEN), trigger logout
          await _handleInvalidToken(); // Function to handle invalid token and log out
        }
        final errorMessage = DioExceptions.fromDioError(exception).errorMessage;
        return Future.error(errorMessage.toString());
      } catch (exception) {
        return Future.error(exception);
      }

      return response;
    });
  }

  Future<void> _updateToken(String newToken) async {
    // Update token in SecureStorage
    SecureStorage secureStorage = SecureStorage();
    await secureStorage.writeSecureData(key: MLconst.apiToken, value: newToken);

    // Update token in DashboardController
    var dashboardController = x.Get.find<DashboardController>();
    dashboardController.api_token = newToken;
  }

  Future<void> _handleInvalidToken() async {
    await SecureStorage().deleteAllData();

    // Reset values in DashboardController (or delete the controller)
    x.Get.delete<DashboardController>(force: true);

    // Navigate to login screen
    x.Get.offAllNamed(Routes.login);
  }

  Future<Response> getdata(
      {required String url,
      required Map<String, dynamic>? params,
      required bool isCompanyId,
      String? id}) async {
    Response response;
    try {
      if (id != null) {
        response = await _dio.get('$url/$id',
            queryParameters: {"lang": x.Get.locale?.languageCode ?? "en"},
            data: params,
            options: Options(headers: {}));
      } else {
        response = await _dio.get(url,
            queryParameters: {"lang": x.Get.locale?.languageCode ?? "en"},
            data: params,
            options: Options(headers: {}));
      }
    } on DioException catch (exception) {
      final errorMessage = DioExceptions.fromDioError(exception).errorMessage;
      return Future.error(errorMessage.toString());
    } catch (exception) {
      return Future.error(exception);
    }
    return response;
  }

  Future<Response> post({
    required String url,
    required Map<String, dynamic> params,
    required bool isCompanyId,
    String? id,
  }) async {
    return await ApiRequestQueue().addRequest(() async {
      SecureStorage secureStorage = SecureStorage();
      var apiToken =
          await secureStorage.readSecureStorage(key: MLconst.apiToken);
      var userId = await secureStorage.readSecureStorage(key: MLconst.userId);
      var role = await secureStorage.readSecureStorage(
          key: MLconst.role); // Add role if stored in secure storage
// Convert role to an integer for easier comparison
      int? roleId = int.tryParse(role ?? '');

      // Check if role requires companyId (role is 2, 3, or between 12-17)
      if (roleId != null &&
          (roleId == 2 || roleId == 8 || (roleId >= 12 && roleId <= 17))) {
        var companyId =
            await secureStorage.readSecureStorage(key: MLconst.companyId);

        // Add companyId to params if isCompanyId is true and role requires it
        if (isCompanyId || companyId != null) {
          params.addEntries({'companyId': companyId}.entries);
          logger.d('Company ID added: $companyId');
        }
      }
      Response response;
      logger.d(params);
      try {
        var queryParameters = {
          "userId": userId,
          "role": role,
          // "lang": x.Get.locale ?? "en"
        };
        var headers = {
          "api-token": apiToken,
          "User-Agent": "com.meerolink.app"
        };
        if (id != null) {
          response = await _dio.post('$url/$id',
              queryParameters: queryParameters,
              data: params,
              options: Options(headers: headers));
        } else {
          response = await _dio.post(url,
              data: params,
              queryParameters: queryParameters,
              options: Options(headers: headers));
        }

        // Check for token in response headers and update it in SecureStorage
        if (response.headers['api-token'] != null) {
          var newToken = response.headers['api-token']?.first;
          if (newToken != null) {
            await _updateToken(
                newToken); // Function to update token in SecureStorage
          }
        }
      } on DioException catch (exception) {
        if (exception.response?.statusCode == 403) {
          // If status code is 403 (INVALIDTOKEN), trigger logout
          await _handleInvalidToken(); // Function to handle invalid token and log out
        }
        final errorMessage = DioExceptions.fromDioError(exception).errorMessage;
        return Future.error(errorMessage.toString());
      } catch (exception) {
        return Future.error(exception);
      }

      return response;
    });
  }

  //S3 BucketPost
  Future<Response> postS3(
      {required String url,
      // required Map<String, dynamic> params,
      required File file,
      required bool isAudio}) async {
    List<int> fileBytes = await file.readAsBytes();

    Map<String, dynamic> headers = {
      'x-api-key': 'vvpN3hWjOK5XcW1LEsf355qMx4e2A2LV4ySxr0EQ',
      //"api-token": apiToken,
      'Content-Type': isAudio ? 'audio/mpeg' : 'image/jpeg'
      // Add more headers as needed
    };

    Options options = Options(
      headers: headers,
    );
    Response response;
    //  logger.d(params);
    try {
      response = await _dio.put('${MLconst.base_S3_URL}$url',
          queryParameters: {}, data: fileBytes, options: options);
    } on DioException catch (exception) {
      final errorMessage = DioExceptions.fromDioError(exception).errorMessage;
      return Future.error(errorMessage.toString());
    } catch (exception) {
      return Future.error(exception);
    }

    return response;
  }

  Future<void> downloadImage(String imageUrl) async {
    try {
      var dio = Dio();
      // var dir = await getApplicationDocumentsDirectory();
      var ext = getFileExtension(imageUrl);
      String savePath =
          '/storage/emulated/0/Download/image_${DateTime.now().millisecondsSinceEpoch}.$ext';

      await dio.download(imageUrl, savePath);
      debugPrint("Image downloaded to $savePath");
      Fluttertoast.showToast(msg: "Image downloaded to $savePath");
    } catch (e) {
      debugPrint("Download failed: $e");
      Fluttertoast.showToast(msg: "Download failed: $e");
    }
  }

  String getFileExtension(String url) {
    try {
      // Use Uri.parse to safely parse the URL
      Uri uri = Uri.parse(url);

      // Get the last part of the path
      String lastSegment = uri.pathSegments.last;

      // Extract the file extension by splitting by the period
      String extension = lastSegment.split('.').last;

      return extension;
    } catch (e) {
      print("Error extracting file extension: $e");
      return ''; // Return an empty string if there's an error
    }
  }

  Future<void> _saveToLocalStorage(
      String url, Map<String, dynamic> params, dynamic data) async {
    SecureStorage secureStorage = SecureStorage();
    String storageKey = _generateStorageKey(url, params); // Create unique key
    await secureStorage.writeSecureData(
        key: storageKey, value: jsonEncode(data));
  }

  String _generateStorageKey(String url, Map<String, dynamic> params) {
    String encodedParams = jsonEncode(params);
    return "$url-$encodedParams"; // Unique key combining URL and params
  }
}
