import 'package:flutter/material.dart';

import 'separator_args_info.dart';
import 'separator_controller.dart';

class Separator extends StatefulWidget {
  final SeparatorArgsInfo info;

  const Separator(
    this.info, {
    Key? key,
  }) : super(key: key);

  @override
  _SeparatorState createState() => _SeparatorState();
}

class _SeparatorState extends State<Separator> {
  late SeparatorArgsInfo _info;
  late SeparatorController _controller;
  bool isSelected = false;
  bool isDragging = false;

  @override
  void initState() {
    super.initState();
    _info = widget.info;
    _controller =
        SeparatorController(widget.info.index, widget.info.parentController);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () {
          setState(() {
            isSelected = !isSelected;
          });
        },
        child: MouseRegion(
          cursor: _info.isHorizontalSeparator
              ? SystemMouseCursors.resizeRow
              : SystemMouseCursors.resizeColumn,
          child: Container(
            width: _info.isHorizontalSeparator ? double.infinity : _info.size,
            height: _info.isHorizontalSeparator ? _info.size : double.infinity,
            decoration: BoxDecoration(
                color: isSelected ? Colors.green : Colors.grey,
                border: Border.all(
                    color: isSelected ? Colors.white : Colors.transparent)),
            child: Stack(
              children: [
                Center(
                  child: MouseRegion(
                    cursor: _info.isHorizontalSeparator
                        ? SystemMouseCursors.resizeRow
                        : SystemMouseCursors.resizeColumn,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          isDragging = !isDragging;
                        });
                      },
                      child: Container(
                        height: 50,
                        width: 30,
                        decoration: BoxDecoration(
                            color: Colors.greenAccent,
                            border: Border.all(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.transparent),
                            shape: BoxShape.circle),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        onPanUpdate: (details) => _controller.onPanUpdate(details, context),
      );
}

// import 'package:flutter/material.dart';
// import 'separator_args_info.dart';
// import 'separator_controller.dart';
//
// class Separator extends StatefulWidget {
//   final SeparatorArgsInfo info;
//
//   const Separator(
//     this.info, {
//     Key? key,
//   }) : super(key: key);
//
//   @override
//   _SeparatorState createState() => _SeparatorState();
// }
//
// class _SeparatorState extends State<Separator> {
//   late SeparatorArgsInfo _info;
//   late SeparatorController _controller;
//   int? selectedindex = 1;
//   bool isDragging = true;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _info = widget.info;
//     _controller =
//         SeparatorController(widget.info.index, widget.info.parentController);
//   }
//
//   @override
//   Widget build(BuildContext context) => GestureDetector(
//         child: MouseRegion(
//           cursor: _info.isHorizontalSeparator
//               ? SystemMouseCursors.resizeRow
//               : SystemMouseCursors.resizeColumn,
//           child: GestureDetector(
//             onTap: () {
//               setState(() {
//                 selectedindex = 1;
//               });
//             },
//             child: Container(
//               width: _info.isHorizontalSeparator ? double.infinity : _info.size,
//               height:
//                   _info.isHorizontalSeparator ? _info.size : double.infinity,
//               decoration: BoxDecoration(
//                   color: _info.color,
//                   border: Border.all(color: Colors.white70)),
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: isDragging ? Colors.green : Colors.grey,
//                   borderRadius: BorderRadius.circular(5),
//                 ),
//                 child: Center(
//                   child: Container(
//                     width: 30,
//                     height: 30,
//                     decoration: BoxDecoration(
//                       color: isDragging ? Colors.green : Colors.grey,
//                       shape: BoxShape.circle,
//                     ),
//                     child: Icon(
//                       Icons.circle,
//                       color: Colors.lightGreenAccent,
//                       size: 20,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//         onPanUpdate: (details) => _controller.onPanUpdate(details, context),
//         onTap: () => _controller.onTap(),
//       );
// }
