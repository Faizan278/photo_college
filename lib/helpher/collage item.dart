import 'dart:ui';

class CollageItem {
  final int id; // Unique identifier
  Offset position;
  final Size size;
  final Color color;
  bool isSelected;

  CollageItem({
    required this.id,
    required this.position,
    required this.size,
    required this.color,
    this.isSelected = false,
  });
}
