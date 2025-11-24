import 'dart:convert';

GenerateTicketResponse generateTicketResponseFromJson(String str) =>
    GenerateTicketResponse.fromJson(json.decode(str));

String generateTicketResponseToJson(GenerateTicketResponse data) =>
    json.encode(data.toJson());

class GenerateTicketResponse {
  String? status;
  int? id;
  int? month;
  int? year;

  GenerateTicketResponse({this.status, this.id, this.month, this.year});

  GenerateTicketResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    id = json['id'];
    month = json['month'];
    year = json['year'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['id'] = this.id;
    data['month'] = this.month;
    data['year'] = this.year;
    return data;
  }
}
