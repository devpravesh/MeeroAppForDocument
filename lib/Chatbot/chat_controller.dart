import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:get/get.dart';

import 'Widgets/msg.dart';

class ChatController extends GetxController {
  RxBool chatResponseLoading = false.obs;

  RxList<ChatMessage> listofChatMessages = [
    ChatMessage(
      text: "${'Hi'.tr} ${Get.find<DashboardController>().firstname},",
      messageType: ChatMessageType.text,
      messageStatus: MessageStatus.viewed,
      isSender: false,
    ),
  ].obs;
}
