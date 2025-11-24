import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/Farmer/feedback/model/feedbackList.dart';
import 'package:meerolink/Stickering/Model/feedbackdetail.dart';
import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/api_params.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

class FarmerFeedBackController extends NetworkClient {
  var showFilterForFeedBackList = false.obs;
  var isloadingfeedback = false.obs;
  var isloadingfeedbackDetail = false.obs;
  FarmerFeedbackListResponse? farmerFeedbackListResponse;
  FeedbackdetailModel? feedbackdetailModel;

  var feedBackListResponse = List<dynamic>.empty(growable: true).obs;
  var dashBoardcontroller = Get.find<DashboardController>();

  getFeedback({var fromdate, todate}) async {
    Map<String, dynamic> data = {};
    data[ApiParams.farmerId] = dashBoardcontroller.farmerId;
    data[ApiParams.toDate] = todate;
    data[ApiParams.fromDate] = fromdate;

    await get(
            url: ApiEndPoints.feedbackListForFarmer,
            params: data,
            isCompanyId: false)
        .then((value) {
      farmerFeedbackListResponse =
          farmerFeedbackListResponseFromJson(value.toString());
      if (farmerFeedbackListResponse!.status == "success") {
        feedBackListResponse.clear();

        feedBackListResponse
            .addAll(farmerFeedbackListResponse!.feedbacks as Iterable);

        isloadingfeedback.value = false;
      } else {
        isloadingfeedback.value = false;
        Fluttertoast.showToast(
            msg: farmerFeedbackListResponse!.status ?? 'Error');
      }
    }).catchError((error) {
      debugPrint('Error in farmerFeedbackListResponse is ${error}');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: "No Internet Connection".tr);
      }
      isloadingfeedback.value = false;
      //return null;
    });
  }

  getFeedbackDetail({var id}) async {
    Map<String, dynamic> data = {};

    await get(
            url: ApiEndPoints.feedbackdetail,
            params: data,
            id: id.toString(),
            isCompanyId: false)
        .then((value) {
      feedbackdetailModel = feedbackdetailModelFromJson(value.toString());
      if (feedbackdetailModel!.status == "success") {
        isloadingfeedbackDetail.value = false;
      } else {
        isloadingfeedbackDetail.value = false;
        Fluttertoast.showToast(msg: feedbackdetailModel!.status ?? 'Error');
      }
    }).catchError((error) {
      debugPrint('Error in feedbackdetail is ${error}');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: "No Internet Connection".tr);
      }
      isloadingfeedbackDetail.value = false;
      //return null;
    });
  }
}
