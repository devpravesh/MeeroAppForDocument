import 'dart:io';

import 'package:dio/dio.dart';

class DioExceptions implements Exception {
  late String errorMessage;

  DioExceptions.fromDioError(DioException dioError) {
    switch (dioError.type) {
      case DioExceptionType.cancel:
        errorMessage = 'Request to the server was cancelled.';
        break;
      case DioExceptionType.connectionTimeout:
        errorMessage = 'Connection timed out.';
        break;
      case DioExceptionType.receiveTimeout:
        errorMessage = 'Receiving timeout occurred.';
        break;
      case DioExceptionType.sendTimeout:
        errorMessage = 'Request send timeout.';
        break;
      case DioExceptionType.connectionError:
        errorMessage = 'No Internet.';
        break;
      case DioExceptionType.badResponse:
        errorMessage = _handleBadResponse(dioError.response);
        break;
      case DioExceptionType.unknown:
        if (dioError.error is SocketException) {
          errorMessage = 'No Internet.';
        } else {
          errorMessage = 'Unexpected error occurred.';
        }
        break;
      default:
        errorMessage = 'Something went wrong';
        break;
    }
  }

  /// Handles different HTTP status codes
  String _handleBadResponse(Response<dynamic>? response) {
    if (response == null) return 'Bad Response with no details.';

    switch (response.statusCode) {
      case 400:
        return 'Bad Request';
      case 401:
        return 'Unauthorized request';
      case 403:
        return 'Forbidden request';
      case 404:
        return 'Not Found';
      case 500:
        return 'Internal Server Error';
      default:
      
        return 'Received invalid status code: ${response.statusCode}';
    }
  }

  @override
  String toString() => errorMessage;
}
