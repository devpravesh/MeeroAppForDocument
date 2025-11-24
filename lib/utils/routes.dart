import 'package:get/get.dart';
import 'package:meerolink/Advisory/view/advisory_details.dart';
import 'package:meerolink/Bindings/advisory_binding.dart';
import 'package:meerolink/Bindings/fertilizerbinding.dart';
import 'package:meerolink/Bindings/notification_binding.dart';
import 'package:meerolink/Dashboard/dashboard.dart';
import 'package:meerolink/Dashboard/moisture_sensor_index.dart';
import 'package:meerolink/FPO/ProductionModule/fpo_production.dart';
import 'package:meerolink/FPO/WebSiteMapping/index.dart';
import 'package:meerolink/Farmer/FarmerProduction/index.dart';
import 'package:meerolink/Farmer/add_farm_block.dart';
import 'package:meerolink/FarmerSignUp/adharlogin.dart';
import 'package:meerolink/FarmerSignUp/getmobilenumber.dart';
import 'package:meerolink/Irrigation/add_irrigation.dart';
import 'package:meerolink/Irrigation/irrigation.dart';
import 'package:meerolink/NFT/index.dart';
import 'package:meerolink/Stickering/feedbacklist.dart';
import 'package:meerolink/Stickering/heatmap.dart';
import 'package:meerolink/Views/langselection.dart';
import 'package:meerolink/mandiRate/view/watchList.dart';
import 'package:meerolink/notifications/list_of_notification.dart';
import 'package:meerolink/notifications/list_of_send_notifications.dart';
import 'package:meerolink/notifications/notification_detail.dart';
import 'package:meerolink/notifications/send_notification.dart';
import 'package:meerolink/onboarding/views/loading_screen.dart';
import 'package:meerolink/utils/Analytics/analytics_middleware.dart';
import 'package:meerolink/utils/noInternet.dart';
import 'package:meerolink/utils/pageNotFound.dart';

import '../../lib copy/Advisory/view/all_advisory.dart';
import '../../lib copy/Advisory/view/list_of_pending_advisory.dart';
import '../../lib/Bindings/authBinding.dart';
import '../../lib/Bindings/dashboardbinding.dart';
import '../../lib/Bindings/farmerBinding.dart';
import '../../lib/Bindings/fpoBinding.dart';
import '../../lib/Bindings/irrigationbinding.dart';
import '../../lib/Bindings/loginbinding.dart';
import '../../lib/Bindings/registerBinding.dart';
import '../../lib/FPO/Farmer/farmer_requests.dart';
import '../../lib/FPO/Farmer/fpo_request_for_farmer.dart';
import '../../lib/FPO/Farmer/index.dart';
import '../../lib/Farmer/Farm/index.dart';
import '../../lib/Farmer/FertilizerAndPesticide/Views/index.dart';
import '../../lib/Farmer/Soil Sample/fpo_soil_farmer_mapping.dart';
import '../../lib/Farmer/Soil Sample/soil_sample_list.dart';
import '../../lib/Farmer/packaging/view/preview.dart';
import '../../lib/FarmerSignUp/registration_options.dart';
import '../../lib/SendLink/sendlink_page_for_fpo.dart';
import '../../lib/Stickering/packaging.dart';
import '../../lib/Stickering/stickering.dart';
import '../../lib/Views/contactus.dart';
import '../../lib/Views/profile.dart';
import '../../lib/cpp/pages/cpp_farmer_list.dart';
import '../../lib/cpp/pages/cpp_page.dart';
import '../../lib/login/Views/login.dart';
import '../../lib/new_advisory/view/advisory_details.dart' as farmer;
import '../../lib/new_advisory/view/farmerlist_for_aggronomist.dart';
import 'Widget/BottomNavBar.dart';
import 'Widget/selectFarmOnMap.dart';
import 'splashscreen.dart';

class Routes {
  static String onBoarding = '/onBoarding';
  static String login = '/login';
  static String dashboard = '/dashboard';
  static String contactus = '/contactus';
  static String selectLang = '/selectlang';
  static String map = '/map';
  static String navigationbar = '/mynavigationBar';
  static String splashscreen = '/splashScreen';
  static String irrigationlist = '/irrigationList';
  static String addirrigation = '/addIrrigation';
  static String feedbackdetail = '/feedbackDetail';
  static String profile = '/profile';
  static String noInternet = '/noInternet';
  static String addfarmer = '/addFarmer';
  static String farm = '/farm';
  static String farmerdetail = '/farmerDetail';
  static String addfarmblock = '/addFarmblock';

  static String stickeringPage = '/stickeringPage';
  static String heatmap = '/heatmap';

  static String pageNotFount = '/404';

  static String sendReferLink = '/sendreferlink';

  // static String register = '/register';
  // static String aadharsignupPage = '/aadharsignup';

  /// List of farmer for FPO login
  static String listoffarmer = '/listOfFarmer';
  static String listoffarmersRequestforfpo = '/farmersRequestforfpo';
  static String listofFPORequestforFarmer = '/listofFPORequestforFarmer';

  ///
  ///
  ///
  static String sendNotification = '/sendNotification';
  static String listOfNotification = '/listOfNotification';

  ///
  ///
  ///
  ///
  static String fertilizerandPesticide = '/fertilizerAndPesticide';
  static String production = '/production';
  static String watchList = '/watchList';
  static String farmerProduction = '/farmerProduction';
  static String fpoProduction = '/fpoProduction';
  static String nft = '/nft';
  static String feedBackList = '/feedBackList';

  static String viewNotifications = '/viewNotifications';
  static String packagingIndex = '/viewpackagingIndex';
  static String webSiteEnquiry = '/webSiteEnquiry';
  static String viewMoistureSensorData = '/viewMoistureSensorData';
  //Routes.viewNotifications
  static String farmermeeTagPreview = '/farmermeeTagPreview';
  static String allAdvisory = '/allAdvisory';
  static String pendingAdvisoryList = '/pendingAdvisoryList';

  static String addFarmerPage = '/addFarmerPage';
  static String addAdvisoryByAggronomist = '/addAdvisoryByAggronomist';
  static const String fPOSoilFarmerMapping = '/fPOSoilFarmerMapping';
  static const String soilSampleSummaryScreenForFarmer =
      '/soilSampleSummaryScreenForFarmer';
  static const String notificationDetailPage = '/notificationDetailPage';
  static const String advisoryDetails = '/advisoryDetails';
  static const String advisoryResponseDetails = '/advisoryResponseDetails';
  static const String mobileRegister = '/mobileRegister';

  ///*****************CPP******************///
  static const String cppFarmerList = '/cppFarmerList';
  static const String cppPage = '/cppPage';
}

final getPages = [
  GetPage(
      name: Routes.advisoryResponseDetails,
      page: () => farmer.AdvisoryDetailsScreen(
            id: int.tryParse(Get.arguments['advisoryId'] ?? '0') ?? 0,
          ),
      binding: AdvisoryBinding(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
      name: Routes.advisoryDetails,
      page: () => AdvisoryDetailsScreen(
            id: int.tryParse(Get.arguments['advisoryId'] ?? '0') ?? 0,
            updateStatus: false,
          ),
      binding: AdvisoryBinding(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
      name: Routes.notificationDetailPage,
      page: () => NotificationDetailPage(
          notificationId:
              int.tryParse(Get.arguments['notificationId'] ?? '0') ?? 0),
      binding: NotificationBinding(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
    name: Routes.addFarmerPage,
    page: () => const AddFarmerPage(),
    middlewares: [AnalyticsMiddleware()],
  ),
  GetPage(
    name: Routes.addAdvisoryByAggronomist,
    page: () => const FarmerListForAgronomist(),
    middlewares: [AnalyticsMiddleware()],
  ),
  GetPage(
    name: Routes.allAdvisory,
    page: () => const AllAdvisory(),
    middlewares: [AnalyticsMiddleware()],
  ),
  GetPage(
    name: Routes.pendingAdvisoryList,
    page: () => const PendingAdvisoryList(),
    middlewares: [AnalyticsMiddleware()],
  ),
  GetPage(
      name: Routes.viewMoistureSensorData,
      page: () => const MoistureSensorIndex(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
      name: Routes.farmermeeTagPreview,
      page: () => const FarmerMeeTagPreview(),
      binding: FarmerPackagingBinding(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
      name: Routes.webSiteEnquiry,
      page: () => const WebSiteEnquiry(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
      name: Routes.viewNotifications,
      page: () => const ViewNotificationsScreen(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
      name: Routes.packagingIndex,
      page: () => const PackagingIndex(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
      name: Routes.feedBackList,
      page: () => const FeedbacklistPage(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
      name: Routes.nft,
      page: () => const NFT(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
      name: Routes.fpoProduction,
      page: () => const Fpo_Production(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
      name: Routes.farmerProduction,
      page: () => const FarmerProduction(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
    name: Routes.watchList,
    page: () => const WishList(),
    middlewares: [AnalyticsMiddleware()],
  ),
  GetPage(
    name: Routes.onBoarding,
    page: () => LoadingScreen(),
    middlewares: [AnalyticsMiddleware()],
  ),
  GetPage(
      name: Routes.fertilizerandPesticide,
      page: () => const FertilizerAndPesticideIndexPage(),
      binding: FertilizerBinding(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
    name: Routes.listoffarmer,
    page: () => const FarmerList(),
    middlewares: [AnalyticsMiddleware()],
  ),
  GetPage(
      name: Routes.sendNotification,
      page: () => const SendNotificationScreen(),
      binding: FPOBinding(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
      name: Routes.listOfNotification,
      page: () => const ListOfNotification(),
      binding: NotificationBinding(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
      name: Routes.fPOSoilFarmerMapping,
      page: () => const FPOSoilFarmerMapping(),
      binding: FPOBinding(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
      name: Routes.soilSampleSummaryScreenForFarmer,
      page: () => const SoilSampleSummaryScreenForFarmer(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
    name: Routes.listofFPORequestforFarmer,
    page: () => const FPORequest(),
    middlewares: [AnalyticsMiddleware()],
  ),
  GetPage(
    name: Routes.listoffarmersRequestforfpo,
    page: () => const FarmersRequest(),
    middlewares: [AnalyticsMiddleware()],
  ),
  GetPage(
      name: Routes.farm,
      page: () => const Farm(),
      binding: FarmerBinding(),
      middlewares: [AnalyticsMiddleware()]),

  GetPage(
      name: Routes.mobileRegister,
      page: () => GetMobileNumberForRegistration(
            isEng: true,
          ),
      bindings: [RegisterBinding(), LoginBinding()],
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
      name: Routes.sendReferLink,
      page: () => const SendReferLink(),
      binding: FPOBinding(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
    name: Routes.pageNotFount,
    page: () => const NotFoundPage(),
    middlewares: [AnalyticsMiddleware()],
  ),
  GetPage(
    name: Routes.contactus,
    page: () => ContactUS(),
    middlewares: [AnalyticsMiddleware()],
  ),
  GetPage(
    name: Routes.heatmap,
    page: () => const HeatMap(),
    middlewares: [AnalyticsMiddleware()],
  ),
  GetPage(
    name: Routes.stickeringPage,
    page: () => const StickeringPage(),
    middlewares: [AnalyticsMiddleware()],
  ),
  GetPage(
    name: Routes.noInternet,
    page: () => NoInternet(),
    middlewares: [AnalyticsMiddleware()],
  ),
  GetPage(
    name: Routes.map,
    page: () => const SelectFarmOnMap(),
    middlewares: [AnalyticsMiddleware()],
  ),
  GetPage(
    name: Routes.profile,
    page: () => const Profile(),
    middlewares: [AnalyticsMiddleware()],
  ),
  GetPage(
    name: Routes.addfarmblock,
    page: () => const AddFarmBlock(),
    middlewares: [AnalyticsMiddleware()],
  ),

  ///*************CPP MODULE*****************///
  GetPage(
    name: Routes.cppFarmerList,
    page: () => const CppFarmerList(),
    middlewares: [AnalyticsMiddleware()],
  ),

  GetPage(
    name: Routes.cppPage,
    page: () => CppPage(),
    middlewares: [AnalyticsMiddleware()],
  ),

  ///*************END*****************///
  GetPage(
      name: Routes.dashboard,
      page: () => const Dashboard(),
      binding: DashboardBinding(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
      name: Routes.irrigationlist,
      page: () => const Irrigation(),
      binding: IrrigationBinding(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
    name: Routes.addirrigation,
    page: () => const AddIrrigation(),
    middlewares: [AnalyticsMiddleware()],
  ),
  GetPage(
    name: Routes.selectLang,
    page: () => SelectLang(
      isFromMLDrawer: false,
    ),
    middlewares: [AnalyticsMiddleware()],
  ),
  GetPage(
      name: Routes.navigationbar,
      page: () => const MyNavigationBar(),
      binding: DashboardBinding(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
      name: Routes.login,
      page: () => LoginPage(
            isEnglishFarmer: Get.arguments?['isEnglishFarmer'] ?? false,
          ),
      // page: () => LoginPage(
      //       isEnglishFarmer: false,
      //     ),
      binding: LoginBinding(),
      middlewares: [AnalyticsMiddleware()]),
  GetPage(
      name: Routes.splashscreen,
      page: () => const SplashScreen(),
      binding: AuthBinding(),
      middlewares: [AnalyticsMiddleware()]),
];
