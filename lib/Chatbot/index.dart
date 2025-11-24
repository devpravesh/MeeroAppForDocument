import 'package:meerolink/Chatbot/services.dart' as service;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/colors.dart';
import 'Widgets/msg.dart';
import 'chat_controller.dart';

class ChatBot extends StatefulWidget {
  const ChatBot({super.key});

  @override
  State<ChatBot> createState() => _ChatBotState();
}

class _ChatBotState extends State<ChatBot> {
  void showPopupMenu(BuildContext context, RenderBox overlay) async {
    final result = await showMenu(
      context: context,
      position: RelativeRect.fromRect(
        overlay.localToGlobal(Offset.zero) & overlay.size,
        Offset.zero & overlay.size,
      ),
      items: [
        // PopupMenuItem 1
        PopupMenuItem(
          value: 1,
          child: Row(
            children: [
              const Icon(Icons.monetization_on_outlined),
              const SizedBox(width: 10),
              Text("English".tr),
            ],
          ),
        ),
        // PopupMenuItem 2
        PopupMenuItem(
          value: 2,
          child: Row(
            children: [
              const Icon(Icons.currency_rupee_outlined),
              const SizedBox(width: 10),
              Text("Hindi".tr),
            ],
          ),
        ),
        PopupMenuItem(
          value: 3,
          child: Row(
            children: [
              const Icon(Icons.currency_rupee_outlined),
              const SizedBox(width: 10),
              Text("Marathi".tr),
            ],
          ),
        ),
      ],
    );

    // Handle the selected value if needed
    if (result != null) {
      if (result == 1) {
        // Handle "Get The App" selection
      } else if (result == 2) {
        // Handle "Hindi" selection
      }
    }
  }

  final ChatController _controller = Get.put(ChatController());
  final TextEditingController _textEditingController = TextEditingController();
  final ScrollController _scrollcontroller = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: MLColors.blue,
        title: Text(
          "ChatBot".tr,
          style: const TextStyle(color: Colors.white),
        ),
        // actions: [
        //   IconButton(
        //     icon: const Icon(Icons.language_outlined),
        //     color: kPrimaryColor,
        //     onPressed: () {
        //       showPopupMenu(context, context.findRenderObject() as RenderBox);
        //     },
        //   )
        // ],
      ),
      body: SafeArea(
        child: Obx(() => Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    reverse: true,
                    controller: _scrollcontroller,
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        const SizedBox(
                          height: 10,
                        ),
                        Align(
                          alignment: Alignment.center,
                          child: Hero(
                            tag: "chatbot",
                            child: Image.asset(
                              "assets/images/chathero.gif",
                              height: Get.height * .2,
                              // scale: ,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ListView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: _controller.listofChatMessages.length,
                            itemBuilder: (context, index) => Message(
                                message: _controller.listofChatMessages[index]),
                          ),
                        ),
                        if (_controller.chatResponseLoading.value)
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Message(
                                message: ChatMessage(
                                    messageType: ChatMessageType.text,
                                    messageStatus: MessageStatus.not_view,
                                    text: "Typing...".tr,
                                    isSender: false)),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _textEditingController,
                    decoration: InputDecoration(
                        hintText: "Type message".tr,
                        border: InputBorder.none,
                        suffixIcon: InkWell(
                            onTap: () async {
                              if (_textEditingController.text != "") {
                                String qry = _textEditingController.text;
                                if (!_controller.chatResponseLoading.value) {
                                  _controller.listofChatMessages
                                      .add(ChatMessage(
                                    text: _textEditingController.text,
                                    messageType: ChatMessageType.text,
                                    messageStatus: MessageStatus.viewed,
                                    isSender: true,
                                  ));
                                  _textEditingController.clear();
                                  await service.ApiService().queryChat(qry);

                                  _controller.chatResponseLoading(false);
                                }
                              }
                            },
                            child: const Icon(Icons.send)),
                        suffixIconColor: kPrimaryColor),
                  ),
                ),
              ],
            )),
      ),
    );
  }
}
