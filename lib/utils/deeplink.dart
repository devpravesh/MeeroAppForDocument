// import 'package:meerolink/utils/constants.dart';
// import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class DeepLinkTest extends StatelessWidget {
//   const DeepLinkTest({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: customAppBar("DeepLink".tr),
//       body: Center(
//           child: OutlinedButton(
//               onPressed: () {
//                 check();
//               },
//               child: Text("Create".tr))),
//     );
//   }

//   check() async {
//     final parameters = DynamicLinkParameters(
//       uriPrefix: 'https://meerolink.page.link',
//       link: Uri.parse(
//           'https://meerolink.com/register?ref=ML0018&mobile=9898989898'),
//       androidParameters: const AndroidParameters(
//         packageName: 'com.meerolink.app',
//       ),
//       iosParameters: const IOSParameters(
//         bundleId: 'com.meerolink.app',
//         appStoreId: '6449595550',
//       ),
//     );

//     final dynamicUrl =
//         await FirebaseDynamicLinks.instance.buildShortLink(parameters);
//     logger.d(dynamicUrl.shortUrl);
//   }
// }
