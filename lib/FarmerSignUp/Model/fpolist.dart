class Fpo {
  int? id;
  String? title;

  Fpo({
    this.id,
    this.title,
  });

  factory Fpo.fromJson(Map<String, dynamic> json) => Fpo(
        id: json["id"],
        title: json["title"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
      };
}
