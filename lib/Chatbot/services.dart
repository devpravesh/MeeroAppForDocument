import 'package:meerolink/Chatbot/chat_controller.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'Widgets/msg.dart';

class ApiService {
  final dio = Dio();
  Future<void> queryChat($question) async {
    try {
      Get.find<ChatController>().chatResponseLoading(true);
      final headers = {'Content-Type': 'application/json'};
      final body = {'userQuery': $question.toString()};

      final response = await dio.post(MLconst.chaturl, data: body);
      logger.d(response.data);
      if (response.statusCode == 200) {
        final responseBody = ChatBotResponseModel.fromJson(response.data);
        Get.find<ChatController>().listofChatMessages.add(
              ChatMessage(
                text: responseBody.data!.message!.content!,
                messageType: ChatMessageType.text,
                messageStatus: MessageStatus.viewed,
                isSender: false,
              ),
            );
        print('Response: $responseBody');
      } else {
        DialogUtils.getwarningsnack(response);
      }
    } finally {
      Get.find<ChatController>().chatResponseLoading(false);
    }
  }
}

// To parse this JSON data, do
//
//     final chatBotResponseModel = chatBotResponseModelFromJson(jsonString);

ChatBotResponseModel chatBotResponseModelFromJson(String str) =>
    ChatBotResponseModel.fromJson(json.decode(str));

String chatBotResponseModelToJson(ChatBotResponseModel data) =>
    json.encode(data.toJson());

class ChatBotResponseModel {
  int? status;
  String? message;
  Data? data;
  bool? error;

  ChatBotResponseModel({
    this.status,
    this.message,
    this.data,
    this.error,
  });

  factory ChatBotResponseModel.fromJson(Map<String, dynamic> json) =>
      ChatBotResponseModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
        error: json["error"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
        "error": error,
      };
}

class Data {
  int? index;
  Message? message;
  String? finishReason;

  Data({
    this.index,
    this.message,
    this.finishReason,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        index: json["index"],
        message:
            json["message"] == null ? null : Message.fromJson(json["message"]),
        finishReason: json["finish_reason"],
      );

  Map<String, dynamic> toJson() => {
        "index": index,
        "message": message?.toJson(),
        "finish_reason": finishReason,
      };
}

class Message {
  String? role;
  String? content;

  Message({
    this.role,
    this.content,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        role: json["role"],
        content: json["content"],
      );

  Map<String, dynamic> toJson() => {
        "role": role,
        "content": content,
      };
}
