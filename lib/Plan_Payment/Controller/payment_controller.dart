import 'dart:developer';

import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:flutter/material.dart';

import '../../utils/constants.dart';
import '../../utils/network_service/api_params.dart';

class PlanPaymentController extends NetworkClient {
  var pendingPaymentList = [];
  var paymentHistoryList = [];
  var isPendingLoading = true.obs;
  //  final TextEditingController _amountController = TextEditingController();
  // ignore: unused_field
  final String _liveRazorPayKey = 'rzp_live_s0mHSgowGxwXst';
  final String _devRazorPayKey = "rzp_test_FNPfwAki7G7WkD";
  // String merchantKey() {
  //   if (!kDebugMode) {
  //     return _liveToken.isNotEmpty ? _liveToken : _devToken;
  //   } else {
  //     return "rzp_test_FNPfwAki7G7WkD";
  //   }
  // }

  late Razorpay _razorpay;

  @override
  void onInit() {
    super.onInit();
    _initializeRazorpay();
  }

  void _initializeRazorpay() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  Future<void> getPendingPaymentListForFarmer() async {
    try {
      pendingPaymentList.clear();
      isPendingLoading(true);
      await get(
        url: ApiEndPoints.getPendingPaymentListForFarmer,
        params: {
          "farmerId": Get.find<DashboardController>().farmerId.toString()
        },
        isCompanyId: false,
      ).then((value) {
        if (value.statusCode == 200) {
          pendingPaymentList.addAll(value.data['pendingPayments']);
        }
      });
    } finally {
      isPendingLoading(false);
    }
  }

  Future<void> getPaymentHistoryForFarmer() async {
    try {
      paymentHistoryList.clear();
      isPendingLoading(true);
      await get(
        url: ApiEndPoints.getPaymentHistoryForFarmer,
        params: {
          "farmerId": Get.find<DashboardController>().farmerId.toString(),
          "lang": Get.find<DashboardController>().language,
          "userId": Get.find<DashboardController>().userId.toString(),
        },
        isCompanyId: false,
      ).then((value) {
        if (value.statusCode == 200) {
          log('API REsponse----${value.data}');
          paymentHistoryList.addAll(value.data['pendingPayments']);
        }
      });
    } finally {
      isPendingLoading(false);
    }
  }

  bool get hasOverduePayments {
    return pendingPaymentList.any((payment) =>
        payment['dayDifference'] != null && payment['dayDifference'] < -1);
  }

  Future generateOrder({required String mappingDetailId}) async {
    try {
      var response = await post(
          url: ApiEndPoints.generateOrderNoForFarmer,
          params: {
            ApiParams.mappingDetailId: mappingDetailId,
          },
          isCompanyId: false);
      if (response.statusCode == 200) {
        return response.data;
      }
    } catch (e) {
      logger.d(e);
      return null;
    }
  }

  // Initialize and open Razorpay payment
  void openCheckout({required String mapDetailID}) async {
    var response = await generateOrder(mappingDetailId: mapDetailID);
    if (response == null) {
      return;
    }
    log(response.toString(), name: "Response");

    var options = {
      'key':
          // _liveRazorPayKey,
          kDebugMode ? _devRazorPayKey : _liveRazorPayKey, // _devRazorPayKey,
      'amount': response['amount'].toString(),
      'name': 'Meero Digital Labs Private Limited.',
      'theme.color': '#03a212',
      'order_id': response['orderId'].toString(),
      'description': 'Adhunikta se Unnati',
      'image': 'https://www.meerolabs.com/images/logo.png',
      'retry': {'enabled': true, 'max_count': 1},
      'send_sms_hash': true,
      'prefill': {
        'contact': response['mobile'].toString(),
        'email': response['emailId'].toString(),
      },
      'method': {
        'upi': true,
        'card': false,
        'netbanking': false,
        'wallet': false,
        'paylater': false
      },
      // 'external': {
      //   'wallets': ['paytm']
      // }
    };

    try {
      logger.d(options);
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  // Success handler
  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    Get.snackbar('Payment Success', 'Payment ID: ${response.paymentId}',
        snackPosition: SnackPosition.TOP,
        colorText: Colors.white,
        backgroundColor: Colors.green);
    await getPendingPaymentListForFarmer();
  }

  // Failure handler
  void _handlePaymentError(PaymentFailureResponse response) {
    Get.snackbar('Payment Failed', response.message ?? 'Unknown error',
        snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red);
  }

  // External wallet handler
  void _handleExternalWallet(ExternalWalletResponse response) {
    Get.snackbar('External Wallet', 'Wallet Name: ${response.walletName}',
        snackPosition: SnackPosition.BOTTOM);
  }

  @override
  void onClose() {
    _razorpay.clear();
    super.onClose();
  }
}
