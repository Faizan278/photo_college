import 'package:flutter/material.dart';
import 'package:photo_college/model/tint.dart';

class Tints {
  List<Tint> list() {
    return [
      Tint(
        color: Colors.red,
        opacity: 0.2,
      ),
      Tint(color: Colors.green, opacity: 0.2),
      Tint(color: Colors.blue, opacity: 0.3),
      Tint(color: Colors.yellow, opacity: 0.4),
      Tint(color: Colors.purple, opacity: 0.5),
      Tint(color: Colors.brown, opacity: 0.6),
      Tint(color: Colors.pink, opacity: 0.7),
      Tint(color: Colors.cyan, opacity: 0.8),
      Tint(color: Colors.grey, opacity: 0.9),
      Tint(color: Colors.orange, opacity: 0.10),
      Tint(color: Colors.blueGrey, opacity: 0.3),
      Tint(color: Colors.white, opacity: 0.2),
      Tint(color: Colors.purple, opacity: 0.10),
    ];
  }
}
