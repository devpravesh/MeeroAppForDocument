import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Analytics Service Class
class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;

  late final FirebaseAnalytics _firebaseAnalytics;
  late final FirebaseAnalyticsObserver _firebaseAnalyticsObserver;

  AnalyticsService._internal();

  /// Initialize Analytics
  Future<void> init() async {
    _firebaseAnalytics = FirebaseAnalytics.instance;
    await _firebaseAnalytics.setAnalyticsCollectionEnabled(!kDebugMode);
    // await _firebaseAnalytics.setAnalyticsCollectionEnabled(!kDebugMode);
    _firebaseAnalyticsObserver =
        FirebaseAnalyticsObserver(analytics: _firebaseAnalytics);

    debugPrint('Analytics initialized');
  }

  /// Log Custom Event
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    await _firebaseAnalytics.logEvent(name: name, parameters: parameters);
    debugPrint('Event Logged: $name, Params: $parameters');
  }

  /// Set User ID for Tracking
  Future<void> setUserId(String userId) async {
    await _firebaseAnalytics.setUserId(id: userId);
    debugPrint('User ID set: $userId');
  }

  /// Set User Properties
  Future<void> setUserProperty(String key, String value) async {
    await _firebaseAnalytics.setUserProperty(name: key, value: value);
    debugPrint('User Property Set: $key - $value');
  }

  /// Track App Open Event
  Future<void> trackAppOpen() async {
    await logEvent('app_open');
  }

  /// Track App Close Event
  Future<void> trackAppClose() async {
    await logEvent('app_close');
  }

  /// Track Screen View
  Future<void> trackScreen(String screenName) async {
    await _firebaseAnalytics.logScreenView(screenName: screenName);
    debugPrint('Screen View: $screenName');
  }

  /// Track User Login
  Future<void> trackLogin(String method) async {
    await logEvent('login', parameters: {'method': method});
  }

  /// Track User Logout
  Future<void> trackLogout() async {
    await logEvent('logout');
  }

  /// Track User Interaction (e.g., Button Click)
  Future<void> trackUserInteraction(String action,
      {Map<String, dynamic>? params}) async {
    await logEvent('user_interaction',
        parameters: {'action': action, ...?params});
  }

  /// Track Purchase Event
  Future<void> trackPurchase(String productId, double amount) async {
    await logEvent('purchase', parameters: {
      'product_id': productId,
      'amount': amount,
    });
  }

  /// Track Error or Crash
  Future<void> trackError(String error, {String? stackTrace}) async {
    await logEvent('error', parameters: {
      'error_message': error,
      'stack_trace': stackTrace ?? 'No stack trace',
    });
  }

  /// Track User Session (Time Spent)
  Future<void> startSession() async {
    await logEvent('session_start');
  }

  Future<void> endSession() async {
    await logEvent('session_end');
  }

  /// Firebase Analytics Observer for Navigation
  FirebaseAnalyticsObserver getAnalyticsObserver() =>
      _firebaseAnalyticsObserver;
}
