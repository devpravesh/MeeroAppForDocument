// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:meerolink_partner_app/Utils/noDataFound.dart';
// import '../../Utils/Widget/loading.dart';
// import '../../Utils/colors.dart';
// import '../controller/global_controller.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../widgets/city_header.dart';
// import '../widgets/current_weather.dart';
// import '../widgets/daily_forecast_widget.dart';
// import '../widgets/hourly_widget.dart';

// class Weather extends StatefulWidget {
//   Weather({Key? key, required this.farmblockId, this.bmcId}) : super(key: key);
//   final farmblockId;
//   String? bmcId;
//   @override
//   State<Weather> createState() => _WeatherState();
// }

// class _WeatherState extends State<Weather> {
//   final GlobalController globalController = Get.find<GlobalController>();
//   @override
//   void initState() {
//     globalController.weatherIbmResp.clear();
//     super.initState();
//   }

//   var appbar = AppBar(
//     backgroundColor: const Color(0xff4789bf),
//     elevation: 0,
//     title: const Text(
//       "Weather",
//       style: TextStyle(),
//     ),

//     centerTitle: true,
//     // iconTheme: const IconThemeData(color: Colors.white),
//     // backgroundColor: MLColors.blue,
//   );
//   var ar = Get.arguments;
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         backgroundColor: Colors.white,
//         // extendBodyBehindAppBar: true,
//         appBar: AppBar(
//           iconTheme: const IconThemeData(color: Colors.white),
//           backgroundColor: const Color(0xff4789bf),
//           elevation: 0,
//         ),
//         body: FutureBuilder(
//           future: globalController.getweatherIBM(
//               widget.farmblockId.toString(), widget.bmcId),
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.done) {
//               return Obx(() => globalController.weatherIbmResp.isEmpty
//                   ? Center(
//                       child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Image.asset('assets/images/noweatherdata.png',
//                             scale: 6),
//                         const Column(
//                           children: [
//                             // Text(
//                             //   "Ooops!!!",
//                             //   style: TextStyle(fontWeight: FontWeight.bold),
//                             // ),
//                             Text("Weather data not found."),
//                           ],
//                         ),
//                       ],
//                     ))
//                   : globalController.weatherIbmResp[0].data != null
//                       ? ListView(
//                           children: [
//                             Stack(
//                               children: [
//                                 Column(
//                                   children: [
//                                     Image.asset("assets/weather/weatherbg.png"),
//                                     Container(
//                                       height: 50,
//                                     ),
//                                   ],
//                                 ),
//                                 Positioned(
//                                   top: 115,
//                                   child: Opacity(
//                                     opacity: 0.1,
//                                     child: Image.asset(
//                                       "assets/weather/weatherbgdesign.png",
//                                       width: Get.width,
//                                     ),
//                                   ),
//                                 ),
//                                 Positioned(
//                                   top: 50,
//                                   left: 10,
//                                   right: 10,
//                                   child: ColorFiltered(
//                                     colorFilter: ColorFilter.mode(
//                                       Colors.white.withOpacity(0.3),
//                                       BlendMode.dstIn,
//                                     ),
//                                     child: Image.asset(
//                                       "assets/weather/c.png",
//                                       width: Get.width * .9,
//                                     ),
//                                   ),
//                                 ),
//                                 Positioned(
//                                   top: 60,
//                                   child: SizedBox(
//                                     width: Get.width,
//                                     child: cityHeader(
//                                       ar[0] ??
//                                           globalController.weatherIbmResp[0]
//                                               .data!.current!.cityName!,
//                                       "${globalController.weatherIbmResp[0].data!.current!.temperature!}",
//                                       "${globalController.weatherIbmResp[0].data!.current!.iconCode!}",
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(
//                                   height: 20,
//                                 ),
//                                 Positioned(
//                                   bottom: 0,
//                                   child: SizedBox(
//                                     width: Get.width,
//                                     child: currentWeatherDetails(
//                                         "${globalController.weatherIbmResp[0].data!.current!.windSpeed!}",
//                                         globalController.weatherIbmResp[0].data!
//                                             .current!.qpf!,
//                                         globalController.weatherIbmResp[0].data!
//                                             .current!.relativeHumidity
//                                             .toString()),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(
//                               height: 20,
//                             ),
//                             // Container(
//                             //     padding: const EdgeInsets.symmetric(
//                             //         vertical: 2.0, horizontal: 16.0),
//                             //     child: Text(
//                             //       "Today",
//                             //       style: daytimeStyle,
//                             //     )),
//                             SizedBox(
//                               height: 180,
//                               width: MediaQuery.of(context).size.width - 125,
//                               child: ListView.builder(
//                                   scrollDirection: Axis.horizontal,
//                                   itemCount: globalController
//                                       .weatherIbmResp[0].data!.hourly!.length,
//                                   itemBuilder: (BuildContext context, index) {
//                                     // log(data!.hourlyicon![index]);
//                                     return HourlyWidget(
//                                       "${globalController.weatherIbmResp[0].data!.hourly![index].temperature}",
//                                       "${globalController.weatherIbmResp[0].data!.hourly![index].iconCode}",
//                                       globalController.weatherIbmResp[0].data!
//                                           .hourly![index].recordTime!,
//                                       index,
//                                     );
//                                   }),
//                             ),
//                             const SizedBox(
//                               height: 30,
//                             ),
//                             Container(
//                               margin: const EdgeInsets.all(12),
//                               height: 350,
//                               padding: const EdgeInsets.all(10),
//                               decoration: BoxDecoration(
//                                 color: knewBackgroundColor,
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                               child: Column(
//                                 children: [
//                                   const Text(
//                                     "Forecast for 15 days",
//                                     style: TextStyle(
//                                       fontSize: 20.0,
//                                       fontWeight: FontWeight.w700,
//                                       color: knewTextColor,
//                                     ),
//                                   ),
//                                   const SizedBox(
//                                     height: 30,
//                                   ),
//                                   SizedBox(
//                                     height: 250,
//                                     width: 480,
//                                     child: ListView.builder(
//                                         itemCount: globalController
//                                             .weatherIbmResp[0]
//                                             .data!
//                                             .daily!
//                                             .length,
//                                         itemBuilder:
//                                             (BuildContext context, index) {
//                                           // log(data!.dailyicon![index].toString());
//                                           return DailyForcast(
//                                             globalController.weatherIbmResp[0]
//                                                 .data!.daily![index].day!,
//                                             "10d",
//                                             "${globalController.weatherIbmResp[0].data!.daily![index].maxTemperature!}",
//                                             "${globalController.weatherIbmResp[0].data!.daily![index].minTemperature!}",
//                                             globalController.weatherIbmResp[0]
//                                                 .data!.daily![index].qpf!,
//                                             globalController
//                                                 .weatherIbmResp[0]
//                                                 .data!
//                                                 .daily![index]
//                                                 .recordDate!,
//                                           );
//                                         }),
//                                   )
//                                 ],
//                               ),
//                             ),
//                           ],
//                         )
//                       : const NoDataFound(
//                           errormsg: "Data Not Found!!!",
//                         ));
//             } else if (snapshot.connectionState == ConnectionState.waiting) {
//               return const LoadingBox();
//             }
//             return Container();
//           },
//         ));
//   }
// }
