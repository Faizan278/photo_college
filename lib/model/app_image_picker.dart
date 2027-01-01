import 'dart:io';

import 'package:image_picker/image_picker.dart';

class AppImagePicker {
  ImageSource source;

  AppImagePicker({required this.source});

  pick({onPick}) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: source);
    if (image != null) {
      onPick(File(image.path));
    } else {
      onPick(null);
    }
  }

  void changeImageFile(File file) {}
}

extension on ImagePicker {
  getImage({required ImageSource source}) {}
}
