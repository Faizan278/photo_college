import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:photo_college/screen/import.dart';

class Collage extends StatefulWidget {
  const Collage({super.key});

  @override
  State<Collage> createState() => _CollageState();
}

class _CollageState extends State<Collage> {
  double horizontalSplitRatio = 0.5; // Initial 50/50 horizontal split
  double verticalSplitRatio = 0.5;
  double horizontalSplitRatio1 = 0.5; // Initial 50/50 horizontal split
  double verticalSplitRatio1 = 0.5;
  double horizontalSplitRatio2 = 0.5; // Initial 50/50 horizontal split
  double verticalSplitRatio2 = 0.5; // Initial 50/50 vertical split
  int? selectedindex;
  final double minRatio = 0.1; // Min size ratio for a cell
  final double maxRatio = 0.9;
  final double minRatio1 = 0.1; // Min size ratio for a cell
  final double maxRatio1 = 0.9;
  final double minRatio2 = 0.1; // Min size ratio for a cell
  final double maxRatio2 = 0.9;
  final double dividerThickness = 10.0; // Thickness of the line dividers
  final double cornerHandleSize = 24.0;
  final double dividerThickness1 = 10.0; // Thickness of the line dividers
  final double cornerHandleSize1 = 24.0;
  final double dividerThickness2 = 10.0; // Thickness of the line dividers
  final double cornerHandleSize2 = 24.0;
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: Text(
          "Collage",
          style: TextStyle(
              fontSize: 23, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 14),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.purple,
              child: IconButton(
                  onPressed: () {
                    var bytes;
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => Import(
                                  capturedBytes: bytes,
                                )));
                  },
                  icon: Icon(
                    Icons.check,
                    size: 22,
                    color: Colors.white,
                  )),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: 20,
            ),
            Padding(
              padding: EdgeInsets.all(12.0),
              child: Container(
                height: 300,
                width: 350, // Use fixed width from request
                decoration: BoxDecoration(
                    color:  Colors.grey,

                    border: Border.all(color: Colors.black54) // Outer border
                    ),
                // Use LayoutBuilder to get the actual available space if needed,
                // but here we primarily use the fixed targetWidth/targetHeight
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Use constraints if you want it to adapt, otherwise use targetWidth/Height
                    double availableWidth =
                        constraints.maxWidth; // Should be == targetWidth
                    double availableHeight =
                        constraints.maxHeight; // Should be == targetHeight

                    // Calculate absolute position for the vertical divider
                    double verticalDividerX =
                        availableWidth * horizontalSplitRatio1;

                    // Calculate flex factors (ensure minimum flex of 1)
                    int horizontalFlex2 =
                        math.max(1, (horizontalSplitRatio1 * 100).round());
                    int horizontalFlex3 = math.max(
                        1, ((1.0 - horizontalSplitRatio1) * 100).round());

                    return Stack(
                      clipBehavior: Clip
                          .none, // Allow handles to overflow slightly if needed
                      children: [
                        // --- The Custom Layout Row ---
                        Row(
                          // Align children to the top because red container is shorter
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                Container(
                                  height: 150,
                                  width: 160,
                                  decoration:
                                      BoxDecoration(color: Colors.green),
                                  child: Column(
                                    children: [
                                      Expanded(
                                        flex: horizontalFlex2,
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              selectedindex = 2;
                                            });
                                          },
                                          child: Container(
                                              // Height is fixed relative to the parent in this specific layout
                                              height: 300,
                                              width: 180,
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                    color: selectedindex == 2
                                                        ? Colors.green
                                                        : Colors.transparent,
                                                    width:
                                                        1.5), // Or the fixed 150
                                                color: Colors.red,
                                              ),
                                              child: Image.asset(
                                                "assets/images/option.jpg",
                                                fit: BoxFit.cover,
                                              )),
                                        ),
                                      ),
                                      // Right Container (Blue) - Takes full height
                                      Expanded(
                                        flex: horizontalFlex3,
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              selectedindex = 3;
                                            });
                                          },
                                          child: Container(
                                            // Takes full available height within the Row
                                            height: 300,
                                            width: 180,
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                  color: selectedindex == 3
                                                      ? Colors.green
                                                      : Colors.transparent,
                                                  width: 2.0),
                                              color: Colors.blue,
                                            ),
                                            // Optional: Add child content
                                            child: Image.asset(
                                              "assets/images/tiger.png",
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                            Row(
                              children: [
                                Container(
                                  height: 150,
                                  width: 186,
                                  decoration:
                                      BoxDecoration(color: Colors.purple),
                                  child: Column(
                                    children: [
                                      Expanded(
                                        flex: horizontalFlex2,
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              selectedindex = 4;
                                            });
                                          },
                                          child: Container(
                                              // Height is fixed relative to the parent in this specific layout
                                              height: 300,
                                              width: 180,
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                    color: selectedindex == 4
                                                        ? Colors.green
                                                        : Colors.transparent,
                                                    width:
                                                        1.5), // Or the fixed 150
                                                color: Colors.red,
                                              ),
                                              child: Image.asset(
                                                "assets/images/option.jpg",
                                                fit: BoxFit.cover,
                                              )),
                                        ),
                                      ),
                                      // Right Container (Blue) - Takes full height
                                      Expanded(
                                        flex: horizontalFlex3,
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              selectedindex = 3;
                                            });
                                          },
                                          child: Container(
                                            // Takes full available height within the Row
                                            height: 300,
                                            width: 180,
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                  color: selectedindex == 3
                                                      ? Colors.green
                                                      : Colors.transparent,
                                                  width: 2.0),
                                              color: Colors.blue,
                                            ),
                                            // Optional: Add child content
                                            child: Image.asset(
                                              "assets/images/tiger.png",
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: 150),
                          child: Container(
                            height: 150,
                            width: double.infinity, // Allow full width
                            decoration: BoxDecoration(color: Colors.red),
                            child: Stack(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: (horizontalSplitRatio * 100)
                                          .toInt(), // Dynamically adjust width
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            selectedindex = 8;
                                          });
                                        },
                                        child: Container(
                                          height: 150,
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: selectedindex == 8
                                                  ? Colors.green
                                                  : Colors.transparent,
                                              width: 1.0,
                                            ),
                                            color: Colors.yellowAccent,
                                          ),
                                          child: Image.asset(
                                              "assets/images/cat.png",
                                              fit: BoxFit.cover),
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      behavior: HitTestBehavior.translucent,
                                      onHorizontalDragUpdate: (details) {
                                        setState(() {
                                          final RenderBox box = context
                                              .findRenderObject() as RenderBox;
                                          final Offset localOffset =
                                              box.globalToLocal(
                                                  details.globalPosition);
                                          double newRatio =
                                              localOffset.dx / box.size.width;
                                          horizontalSplitRatio = newRatio.clamp(
                                              0.2,
                                              0.8); // Prevents extreme sizes
                                        });
                                      },
                                      child: MouseRegion(
                                        cursor:
                                            SystemMouseCursors.resizeLeftRight,
                                        child: Container(
                                          width: 5, // Make it draggable
                                          color: Colors.black.withOpacity(0.3),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: ((1 - horizontalSplitRatio) * 100)
                                          .toInt(), // Adjust second container width
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            selectedindex = 9;
                                          });
                                        },
                                        child: Container(
                                          height: 150,
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: selectedindex == 9
                                                  ? Colors.green
                                                  : Colors.transparent,
                                              width: 1.0,
                                            ),
                                            color: Colors.purple,
                                          ),
                                          child: Image.asset(
                                              "assets/images/texture_40.png",
                                              fit: BoxFit.cover),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        // --- Draggable Vertical Divider ---
                        Positioned(
                          left: verticalDividerX - (dividerThickness / 2),
                          top: 0,
                          bottom: 0, // Span full height
                          width: dividerThickness,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onHorizontalDragUpdate: (details) {
                              setState(() {
                                // Calculate new ratio based on the drag position relative to container width
                                final RenderBox box =
                                    context.findRenderObject() as RenderBox;
                                final Offset localOffset =
                                    box.globalToLocal(details.globalPosition);
                                double newRatio =
                                    localOffset.dx / availableWidth;

                                horizontalSplitRatio2 =
                                    newRatio.clamp(minRatio1, maxRatio1);
                              });
                            },
                            child: MouseRegion(
                              // ✅ Fixed: Use horizontal cursor for horizontal drag
                              cursor: SystemMouseCursors.resizeLeftRight,
                              child: Container(
                                color: Colors.black
                                    .withOpacity(0.1), // Subtle color
                                // Add a visual line inside
                                alignment: Alignment.center,
                                child: Container(
                                  width: 1.5,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            SizedBox(
              height: 10,
            ),
            Padding(
              padding: EdgeInsets.all(15.0),
              child: Container(
                height: 250,
                width: 350,
                color: Colors.pink,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Use constraints if you want it to adapt, otherwise use targetWidth/Height
                    double availableWidth =
                        constraints.maxWidth; // Should be == targetWidth
                    double availableHeight =
                        constraints.maxHeight; // Should be == targetHeight

                    // Calculate absolute position for the vertical divider
                    double verticalDividerX =
                        availableWidth * horizontalSplitRatio2;

                    // Calculate flex factors (ensure minimum flex of 1)
                    int horizontalFlex2 =
                        math.max(1, (horizontalSplitRatio2 * 100).round());
                    int horizontalFlex3 = math.max(
                        1, ((1.0 - horizontalSplitRatio2) * 100).round());

                    return Stack(
                      clipBehavior: Clip
                          .none, // Allow handles to overflow slightly if needed
                      children: [
                        // --- The Custom Layout Row ---
                        Row(
                          // Align children to the top because red container is shorter
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left Container (Red) - Takes part of the height
                            Expanded(
                              flex: horizontalFlex2,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedindex = 2;
                                  });
                                },
                                child: Container(
                                    // Height is fixed relative to the parent in this specific layout
                                    height: 300,
                                    width: 160,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: selectedindex == 2
                                              ? Colors.green
                                              : Colors.transparent,
                                          width: 1.5), // Or the fixed 150
                                      color: Colors.red,
                                    ),
                                    child: Image.asset(
                                      "assets/images/option.jpg",
                                      fit: BoxFit.fill,
                                    )),
                              ),
                            ),
                            // Right Container (Blue) - Takes full height
                            Expanded(
                              flex: horizontalFlex3,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedindex = 3;
                                  });
                                },
                                child: Container(
                                  // Takes full available height within the Row
                                  height: 300,
                                  width: 150,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: selectedindex == 3
                                            ? Colors.green
                                            : Colors.transparent,
                                        width: 2.0),
                                    color: Colors.blue,
                                  ),
                                  // Optional: Add child content
                                  child: Image.asset(
                                    "assets/images/tiger.png",
                                    fit: BoxFit.fill,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        // --- Draggable Vertical Divider ---
                        Positioned(
                          left: verticalDividerX - (dividerThickness2 / 2),
                          top: 0,
                          bottom: 0, // Span full height
                          width: dividerThickness2,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onHorizontalDragUpdate: (details) {
                              setState(() {
                                // Calculate new ratio based on the drag position relative to container width
                                final RenderBox box =
                                    context.findRenderObject() as RenderBox;
                                final Offset localOffset =
                                    box.globalToLocal(details.globalPosition);
                                double newRatio =
                                    localOffset.dx / availableWidth;

                                horizontalSplitRatio2 =
                                    newRatio.clamp(minRatio2, maxRatio2);
                              });
                            },
                            child: MouseRegion(
                              // Change cursor on hover (web/desktop)
                              cursor: SystemMouseCursors.resizeLeftRight,
                              child: Container(
                                color: Colors.green
                                    .withOpacity(0.1), // Subtle color
                                // Add a visual line inside
                                alignment: Alignment.center,
                                child: Container(
                                    width: 1.5, color: Colors.black54),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            SizedBox(
              height: 20,
            ),
            Padding(
              padding: EdgeInsets.all(15.0),
              child: Container(
                height: 250,
                width: 350,
                color: Colors.pink,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    double availableWidth = constraints.maxWidth;
                    double availableHeight = constraints.maxHeight;

                    double verticalDividerX =
                        availableWidth * verticalSplitRatio;

                    int horizontalFlex2 =
                        math.max(1, (verticalSplitRatio * 100).round());
                    int horizontalFlex3 = math.max(
                        1, ((1.0 - verticalSplitRatio2) * 100).round());

                    // Ensure a valid value for horizontalDividerY
                    double horizontalDividerY =
                        availableHeight * verticalSplitRatio;

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: horizontalFlex2,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedindex = 4;
                                  });
                                },
                                child: Container(
                                  height: 300,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: selectedindex == 4
                                          ? Colors.green
                                          : Colors.transparent,
                                      width: 1.5,
                                    ),
                                    color: Colors.red,
                                  ),
                                  child: Image.asset(
                                    "assets/images/option.jpg",
                                    fit: BoxFit.fill,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: horizontalFlex3,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedindex = 5;
                                  });
                                },
                                child: Container(
                                  height: 300,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: selectedindex == 5
                                          ? Colors.green
                                          : Colors.transparent,
                                      width: 2.0,
                                    ),
                                    color: Colors.blue,
                                  ),
                                  child: Image.asset(
                                    "assets/images/tiger.png",
                                    fit: BoxFit.fill,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          top: horizontalDividerY -
                              (dividerThickness / 2), // No null error now
                          height: dividerThickness,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onVerticalDragUpdate: (details) {
                              setState(() {
                                final RenderBox box =
                                    context.findRenderObject() as RenderBox;
                                final Offset localOffset =
                                    box.globalToLocal(details.globalPosition);
                                double newRatio =
                                    localOffset.dy / availableHeight;
                                verticalSplitRatio =
                                    newRatio.clamp(minRatio, maxRatio);
                              });
                            },
                            child: MouseRegion(
                              cursor: SystemMouseCursors.resizeUpDown,
                              child: Container(
                                color: Colors.black.withOpacity(0.1),
                                alignment: Alignment.center,
                                child: Container(
                                    height: 1.5, color: Colors.black54),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
