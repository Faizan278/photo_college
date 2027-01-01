import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImageProviderModel with ChangeNotifier {
  File? _heartImage;
  File? _hexagonImage;
  File? _squareImage;
  File? _circleImage;
  File? _triangleImage;
  File? _rectangleImage;
  File? _image;
  File? _currentImage;
  File? _id;
  File? _shape;
  File? _curve;
  File? _file;
  File? _app;
  File? _employee;
  File? _employee1;
  File? _employee2;
  File? _employee3;
  File? _employee4;
  File? _id2;
  File? _id3;
  File? _id4;
  File? _app1;
  File? _app2;
  File? _app3;
  File? _app4;
  File? _app5;
  File? _app6;
  File? _app7;
  File? _app8;
  File? _app9;
  File? _app10;
  File? _app11;
  File? _app12;
  File? _app13;
  File? file1;
  File? file2;
  File? file3;
  File? file4;
  File? _file5;
  File? get image => _image;
  File? get file5 => _file5;
  File? get id => _id;
  File? get shape => _shape;
  File? get currentImage => _currentImage;
  File? get heartImage => _heartImage;
  File? get hexagonImage => _hexagonImage;
  File? get squareImage => _squareImage;
  File? get circleImage => _circleImage;
  File? get triangleImage => _triangleImage;
  File? get rectangleImage => _rectangleImage;
  File? get curve => _curve;
  File? get file => _file;
  File? get app => _app;
  File? get employee => _employee;
  File? get id2 => _id2;
  File? get id3 => _id3;
  File? get id4 => _id4;
  File? get employee1 => _employee1;
  File? get employee2 => _employee2;
  File? get employee3 => _employee3;
  File? get employee4 => _employee4;
  File? get app1 => _app1;
  File? get app2 => _app2;
  File? get app3 => _app3;
  File? get app4 => _app4;
  File? get app5 => _app5;
  File? get app6 => _app6;
  File? get app7 => _app7;
  File? get app8 => _app8;
  File? get app9 => _app9;
  File? get app10 => _app10;
  File? get app11 => _app11;
  File? get app12 => _app12;
  File? get app13 => _app13;

  final ImagePicker _picker = ImagePicker();

  Future<void> pickImage(String shape) async {
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      switch (shape) {
        case 'heart':
          _heartImage = File(pickedFile.path);
        case 'image':
          _image = File(pickedFile.path);
          break;
        case 'hexagon':
          _hexagonImage = File(pickedFile.path);
          break;
        case 'square':
          _squareImage = File(pickedFile.path);
          break;
        case 'circle':
          _circleImage = File(pickedFile.path);
        case 'triangle':
          _triangleImage = File(pickedFile.path);
        case 'rectangle':
          _rectangleImage = File(pickedFile.path);
        case 'current':
          _currentImage = File(pickedFile.path);
        case 'id':
          _id = File(pickedFile.path);
        case 'shape':
          _shape = File(pickedFile.path);
        case 'curve':
          _curve = File(pickedFile.path);
        case 'file':
          _file = File(pickedFile.path);
        case 'app':
          _app = File(pickedFile.path);
        case 'employee':
          _employee = File(pickedFile.path);
        case 'id2':
          _id2 = File(pickedFile.path);
        case 'id3':
          _id3 = File(pickedFile.path);
        case 'id4':
          _id4 = File(pickedFile.path);
        case 'employee1':
          _employee1 = File(pickedFile.path);
        case 'employee2':
          _employee2 = File(pickedFile.path);
        case 'employee3':
          _employee3 = File(pickedFile.path);
        case 'employee4':
          _employee4 = File(pickedFile.path);
        case 'app1':
          _app1 = File(pickedFile.path);
        case 'app2':
          _app2 = File(pickedFile.path);
        case 'app3':
          _app3 = File(pickedFile.path);
        case 'app4':
          _app4 = File(pickedFile.path);
        case 'app5':
          _app5 = File(pickedFile.path);
        case 'app6':
          _app6 = File(pickedFile.path);
        case 'app7':
          _app7 = File(pickedFile.path);
        case 'app8':
          _app8 = File(pickedFile.path);
        case 'app9':
          _app9 = File(pickedFile.path);
        case 'app10':
          _app10 = File(pickedFile.path);
        case 'app11':
          _app11 = File(pickedFile.path);
        case 'app12':
          _app12 = File(pickedFile.path);
          break;
        case 'app13':
          _app13 = File(pickedFile.path);
        case 'file1':
          file1 = File(pickedFile.path);
        case 'file2':
          file2 = File(pickedFile.path);
        case 'file3':
          file3 = File(pickedFile.path);
        case 'file4':
          file4 = File(pickedFile.path);
        case 'file5':
          _file5 = File(pickedFile.path);
      }
      notifyListeners();
    }
  }
}
