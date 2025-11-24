class PhysiologicalDisorder {
  final int id;
  final String title;

  PhysiologicalDisorder({
    required this.id,
    required this.title,
  });

  factory PhysiologicalDisorder.fromJson(Map<String, dynamic> json) {
    return PhysiologicalDisorder(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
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
      identical(this, other) ||
      other is PhysiologicalDisorder && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
