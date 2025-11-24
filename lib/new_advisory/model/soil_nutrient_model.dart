class SoilNutrientModel {
  final int id;
  final String title;

  SoilNutrientModel({
    required this.id,
    required this.title,
  });

  factory SoilNutrientModel.fromJson(Map<String, dynamic> json) {
    return SoilNutrientModel(
      id: json['id'] as int,
      title: json['title'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is SoilNutrientModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
