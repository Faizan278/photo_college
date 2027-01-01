import 'dart:convert';

import 'package:flutter/foundation.dart';

class AppImageProvider extends ChangeNotifier {
  Uint8List? currentImage;

  int index = -1;

  void changeImage(Uint8List image) {
    currentImage = image;
    // Ensure width & height are updated
    notifyListeners();
  }

  void changeImageFromBase64(String base64Image) {
    currentImage = base64Decode(base64Image);
    notifyListeners();
  }
}
