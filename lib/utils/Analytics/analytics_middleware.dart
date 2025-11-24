// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:meerolink/utils/Analytics/analytics.dart';

// class AnalyticsMiddleware extends GetMiddleware {
//   final Set<String> _trackedRoutes = <String>{};

//   @override
//   RouteSettings? redirect(String? route) {
//     // Track route when redirecting
//     if (route != null && route.isNotEmpty && !_trackedRoutes.contains(route)) {
//       _trackedRoutes.add(route);
//       // Use post frame callback to ensure proper timing
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         AnalyticsService().trackScreen(route);
//       });
//     }
//     return null;
//   }

//   @override
//   GetPage? onPageCalled(GetPage? page) {
//     // Track when page is called
//     if (page != null &&
//         page.name.isNotEmpty &&
//         !_trackedRoutes.contains(page.name)) {
//       _trackedRoutes.add(page.name);
//       // Use post frame callback to ensure page is built
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         AnalyticsService().trackScreen(page.name);
//       });
//     }
//     return page;
//   }

//   @override
//   Widget Function()? onPageBuildStart(Widget Function()? page) {
//     // Additional tracking when page build starts
//     final route = Get.routing.current;
//     if (route != null && route.isNotEmpty && !_trackedRoutes.contains(route)) {
//       _trackedRoutes.add(route);
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         AnalyticsService().trackScreen(route);
//       });
//     }
//     return page;
//   }

//   @override
//   void onPageDispose() {
//     // Optional: Clean up tracked routes if needed for long sessions
//     // _trackedRoutes.clear();
//   }
// }

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meerolink/utils/Analytics/analytics.dart';

class AnalyticsMiddleware extends GetMiddleware {
  final Set<String> _trackedRoutes = <String>{};

  @override
  RouteSettings? redirect(String? route) {
    if (route != null && route.isNotEmpty) {
      _logNavigation('🔄 REDIRECT', route);
      if (!_trackedRoutes.contains(route)) {
        _trackedRoutes.add(route);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          AnalyticsService().trackScreen(route);
          _logNavigation('📊 Analytics Tracked', route);
        });
      }
    }
    return null;
  }

  @override
  GetPage? onPageCalled(GetPage? page) {
    if (page != null && page.name.isNotEmpty) {
      _logNavigation('📄 PAGE CALLED', page.name);
      if (!_trackedRoutes.contains(page.name)) {
        _trackedRoutes.add(page.name);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          AnalyticsService().trackScreen(page.name);
          _logNavigation('📊 Analytics Tracked', page.name);
        });
      }
    }
    return page;
  }

  @override
  Widget Function()? onPageBuildStart(Widget Function()? page) {
    final currentRoute = Get.routing.current;
    if (currentRoute != null && currentRoute.isNotEmpty) {
      _logNavigation('🏗️ PAGE BUILD START', currentRoute);
    }
    return page;
  }

  @override
  void onPageDispose() {
    final previousRoute = Get.routing.previous;
    if (previousRoute != null && previousRoute.isNotEmpty) {
      _logNavigation('🗑️ PAGE DISPOSED', previousRoute);
    }
  }

  void _logNavigation(String action, String route) {
    log('$action: $route');
  }
}
