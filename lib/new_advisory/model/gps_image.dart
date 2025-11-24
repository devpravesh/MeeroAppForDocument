import 'dart:io';

class GPSImage {
  double latitude;
  double longitude;
  File imageFile;
  String fileName;
  GPSImage(this.latitude, this.longitude, this.imageFile, this.fileName);
}
