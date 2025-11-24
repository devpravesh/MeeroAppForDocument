class ImageModel {
  final String photoFileName;

  ImageModel({required this.photoFileName});

  factory ImageModel.fromJson(Map<String, dynamic> json) {
    return ImageModel(photoFileName: json['photoFileName']);
  }
}
