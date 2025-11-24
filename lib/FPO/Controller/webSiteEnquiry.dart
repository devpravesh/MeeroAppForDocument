import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/FPO/Models/enquiriesList.dart';
import 'package:meerolink/FPO/Models/enquiryDetails.dart';
import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/api_params.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:flutter/foundation.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

class WebSiteEnquiryController extends NetworkClient {
  late EnquiriesResponse enquiriesResponse;
  var enquiryDetailsResponse;

  var dashboardController = Get.find<DashboardController>();
  var enquiryList = List<dynamic>.empty(growable: true).obs;
  var isEnquiryListLoading = false.obs;
  var isEnquiryListLoadingError = false.obs;
  var isEnquiryDetailsLoading = false.obs;
  var isEnquiryDetailsLoadingError = false.obs;
  int id = 0;

  getEnquiryList() async {
    // var dashboardController = Get.put(DashboardController());
    Map<String, dynamic> data = {};
    data[ApiParams.companyId] = dashboardController.companyId;
    data[ApiParams.userId] = dashboardController.userId;
    //  data[ApiParams.userId] = Get.find<DashboardController>().userId;

    await get(
            url: ApiEndPoints.getCompanyMappedWebsiteSummary,
            params: data,
            isCompanyId: false,
            id: null)
        .then((value) {
      enquiriesResponse = enquiriesResponseFromJson(value.toString());
      if (enquiriesResponse.status == "success") {
        enquiryList.clear();
        enquiryList.addAll(enquiriesResponse.contactUs as Iterable);
        isEnquiryListLoading.value = false;
        isEnquiryListLoadingError.value = false;
      } else {
        Fluttertoast.showToast(msg: enquiriesResponse.status ?? 'Error');
        isEnquiryListLoading.value = false;
        isEnquiryListLoadingError.value = false;
      }
    }).catchError((error) {
      isEnquiryListLoadingError.value = true;
      debugPrint('Error in getCompanyMappedWebsiteSummary is ${error}');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: error.toString());
      }
      isEnquiryListLoading.value = false;
    });
  }

  getEnquiryDetails() async {
    Map<String, dynamic> data = {};
    //  data[ApiParams.companyId] = dashboardController.companyId;
    data[ApiParams.userId] = dashboardController.userId;
    //  data[ApiParams.userId] = Get.find<DashboardController>().userId;

    await get(
            url: ApiEndPoints.getCompanyMappedWebsiteDetailsById,
            params: data,
            isCompanyId: false,
            id: id.toString())
        .then((value) {
      enquiryDetailsResponse = enquiryDetailsResponseFromJson(value.toString());
      if (enquiryDetailsResponse.status == "success") {
        isEnquiryDetailsLoading.value = false;
        isEnquiryDetailsLoadingError.value = false;
      } else {
        Fluttertoast.showToast(msg: enquiryDetailsResponse.status ?? 'Error');
        isEnquiryDetailsLoading.value = false;
        isEnquiryDetailsLoadingError.value = false;
      }
    }).catchError((error) {
      isEnquiryDetailsLoadingError.value = true;
      debugPrint('Error in getCompanyMappedWebsiteDetailsById is ${error}');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: error.toString());
      }
      isEnquiryDetailsLoading.value = false;
    });
  }
}
