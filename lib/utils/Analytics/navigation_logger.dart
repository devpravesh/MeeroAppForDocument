// navigation_logger.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NavigationLogger extends GetMiddleware {
  @override
  GetPage? onPageCalled(GetPage? page) {
    if (page != null) {
      _logNavigation('🚀 NAVIGATING TO', page.name);
    }
    return page;
  }

  @override
  void onPageDispose() {
    _logNavigation('↩️  NAVIGATING FROM', Get.routing.previous ?? 'unknown');
  }

  void _logNavigation(String action, String route) {
    final timestamp = DateTime.now().toString().split(' ')[1].split('.')[0];
    debugPrint('$timestamp $action: $route');
  }
}


// // lib/utils/navigation_logger.dart
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class NavigationLogger extends GetMiddleware {
//   static final NavigationLogger _instance = NavigationLogger._internal();
//   factory NavigationLogger() => _instance;
//   NavigationLogger._internal();

//   final List<NavigationEvent> _navigationHistory = [];
//   static const int maxHistoryLength = 50;

//   @override
//   RouteSettings? redirect(String? route) {
//     if (route != null && route.isNotEmpty) {
//       _logEvent('🔄 REDIRECT', route, 'redirect');
//     }
//     return null;
//   }

//   @override
//   GetPage? onPageCalled(GetPage? page) {
//     if (page != null && page.name.isNotEmpty) {
//       _logEvent('🚀 PAGE CALLED', page.name, 'page_called');
//       _addToHistory(NavigationEvent(
//         route: page.name,
//         action: 'page_called',
//         timestamp: DateTime.now(),
//       ));
//     }
//     return page;
//   }

//   @override
//   Widget Function()? onPageBuildStart(Widget Function()? page) {
//     final currentRoute = Get.routing.current;
//     if (currentRoute != null && currentRoute.isNotEmpty) {
//       _logEvent('🏗️ BUILD START', currentRoute, 'build_start');
//     }
//     return page;
//   }

//   @override
//   void onPageDispose() {
//     final previousRoute = Get.routing.previous;
//     if (previousRoute != null && previousRoute.isNotEmpty) {
//       _logEvent('🗑️ PAGE DISPOSED', previousRoute, 'page_disposed');
//       _addToHistory(NavigationEvent(
//         route: previousRoute,
//         action: 'page_disposed',
//         timestamp: DateTime.now(),
//       ));
//     }
//   }

//   @override
//   GetPage? onPageBuilt(GetPage? page) {
//     if (page != null && page.name.isNotEmpty) {
//       _logEvent('✅ PAGE BUILT', page.name, 'page_built');
//     }
//     return page;
//   }

//   void _logEvent(String emoji, String route, String action) {
//     final timestamp = DateTime.now().toString().split(' ')[1].split('.')[0];
//     debugPrint('$timestamp $emoji: $route');
    
//     // Also log to navigation history
//     if (kDebugMode) {
//       print('📋 NavigationLogger: $action - $route');
//     }
//   }

//   void _addToHistory(NavigationEvent event) {
//     _navigationHistory.add(event);
    
//     // Limit history size
//     if (_navigationHistory.length > maxHistoryLength) {
//       _navigationHistory.removeAt(0);
//     }
//   }

//   // Public methods to access navigation history
//   List<NavigationEvent> get navigationHistory => List.unmodifiable(_navigationHistory);
  
//   void clearHistory() {
//     _navigationHistory.clear();
//   }
  
//   void printNavigationHistory() {
//     if (_navigationHistory.isEmpty) {
//       debugPrint('📋 Navigation History: Empty');
//       return;
//     }
    
//     debugPrint('📋 === NAVIGATION HISTORY (${_navigationHistory.length} events) ===');
//     for (var i = 0; i < _navigationHistory.length; i++) {
//       final event = _navigationHistory[i];
//       final time = event.timestamp.toString().split(' ')[1].split('.')[0];
//       debugPrint('${i + 1}. $time [${event.action}] ${event.route}');
//     }
//     debugPrint('📋 === END HISTORY ===');
//   }

//   // Get current navigation stack info
//   void printCurrentStack() {
//     debugPrint('📊 === CURRENT NAVIGATION STACK ===');
//     debugPrint('• Current: ${Get.routing.current}');
//     debugPrint('• Previous: ${Get.routing.previous}');
//     debugPrint('• Backstack: ${Get.routing.route?.tree}');
//     debugPrint('📊 === END STACK INFO ===');
//   }
// }

// class NavigationEvent {
//   final String route;
//   final String action;
//   final DateTime timestamp;

//   NavigationEvent({
//     required this.route,
//     required this.action,
//     required this.timestamp,
//   });

//   @override
//   String toString() {
//     return 'NavigationEvent{route: $route, action: $action, timestamp: $timestamp}';
//   }
// }