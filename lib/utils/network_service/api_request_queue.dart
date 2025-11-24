import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class ApiRequestQueue {
  // Create a singleton instance
  static final ApiRequestQueue _instance = ApiRequestQueue._internal();
  factory ApiRequestQueue() => _instance;

  ApiRequestQueue._internal();

  // Queue to store the API request functions
  final List<Future<Response> Function()> _requestQueue = [];

  // Whether a request is currently being processed
  bool _isProcessing = false;

  // Add a new request to the queue
  Future<Response> addRequest(Future<Response> Function() request) async {
    final completer = Completer<Response>();
    _requestQueue.add(() async {
      try {
        final result = await request();
        completer.complete(result);
      } catch (error) {
        completer.completeError(error);
      }
      return completer.future;
    });

    if (!_isProcessing) {
      _processQueue();
    }

    return completer.future;
  }

  // Process the queue of requests
  Future<void> _processQueue() async {
    if (_isProcessing) return;

    _isProcessing = true;
    while (_requestQueue.isNotEmpty) {
      final request = _requestQueue.removeAt(0);
      try {
        await request();
      } catch (error) {
        debugPrint('Error processing request: $error');
      }
    }
    _isProcessing = false;
  }
}
