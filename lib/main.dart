import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:meerolink/utils/Analytics/analytics.dart';
import 'package:meerolink/utils/Notification/notification_services.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/language/translation.dart';
import 'package:meerolink/utils/routes.dart';
import 'package:meerolink/utils/sharedPrefrences/sharedPrefrences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:upgrader/upgrader.dart';

import 'firebase_options.dart';
import 'utils/pageNotFound.dart';

RemoteMessage? initialMessage;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure GetX for better logging
  Get.config(
    enableLog: true,
    logWriterCallback: (String text, {bool isError = false}) {
      // Show all routing logs but filter out instance creation and null redirects
      if (text.contains('GOING TO ROUTE') ||
          text.contains('ROUTE SENT') ||
          text.contains('REMOVING ROUTE') ||
          isError) {
        log('🗺️  $text');
      }
      // Optional: Show other important GetX logs without the [GETX] prefix
      else if (text.contains('Instance') && text.contains('initialized')) {
        log('🔄 ${text.replaceAll('[GETX]', '').trim()}');
      }
    },
  );

  final appDocumentDir = await getApplicationDocumentsDirectory();
  Hive.init(appDocumentDir.path);
  await Upgrader.clearSavedSettings();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  NotificationService notificationService = NotificationService();
  await notificationService.init();
  await AnalyticsService().init();

  if (kDebugMode) {
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
  } else {
    FlutterError.onError = (errorDetails) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  var lang = await SessionManager().getString(SessionManager.language);
  runApp(MyApp(lang: lang));
}

class MyApp extends StatefulWidget {
  MyApp({super.key, this.link, this.lang});

  final link;
  String? lang;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);

    return GestureDetector(
      onTap: () {
        FocusScopeNode currentFocus = FocusScope.of(context);
        if (!currentFocus.hasPrimaryFocus) {
          currentFocus.unfocus();
        }
      },
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'MeeroLink',
        navigatorObservers: [AnalyticsService().getAnalyticsObserver()],
        theme: ThemeData(
          textTheme: GoogleFonts.manropeTextTheme(),
          tooltipTheme: const TooltipThemeData(),
          dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
          fontFamily: "Quicksand",
          appBarTheme: const AppBarTheme(backgroundColor: kAppBarBGColor),
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: CupertinoPageTransitionsBuilder(),
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            },
          ),
          inputDecorationTheme: const InputDecorationTheme(
            floatingLabelStyle: TextStyle(color: Colors.grey, fontSize: 18),
          ),
          scaffoldBackgroundColor: Colors.white,
          drawerTheme: const DrawerThemeData(backgroundColor: kbodyBGColor),
          useMaterial3: true,
          primarySwatch: Colors.blue,
        ),
        getPages: getPages,
        locale: Locale(widget.lang ?? "en"),
        fallbackLocale: const Locale('en'),
        translations: Translation(),
        initialRoute: Routes.splashscreen,
        // Add unknown route handler to prevent null redirects
        unknownRoute: GetPage(
          name: '/notfound',
          page: () => const NotFoundPage(),
        ),
        // Enable routing console for navigation logging
        routingCallback: (routing) {
          if (routing?.current != null) {
            log('📍 Navigation: ${routing?.current}');
          }
        },
        // You can keep your preferred transition
        defaultTransition: Transition.fade,
      ),
    );
  }
}
