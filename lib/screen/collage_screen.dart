import 'dart:math' as math; // Import math for clamping

import 'package:flutter/material.dart';
import 'package:photo_college/screen/import.dart';

// Assuming ImageProviderModel exists, though not used in this resizing logic directly
// import 'package:photo_college/provider/imageprovider%20model.dart';
// import 'package:provider/provider.dart';

// Removed dependency on CollageContainer for this example
// import 'package:photo_college/screen/container.dart';

class CollageScreen extends StatefulWidget {
  const CollageScreen({super.key});

  @override
  State<CollageScreen> createState() => _CollageScreenState();
}

class _CollageScreenState extends State<CollageScreen> {
  // late ImageProviderModel imageprovider; // Keep if needed elsewhere

  // --- State for Resizing and Selection --
  int? selectedindex;
  // Null means no cell is selected
  int? _selectedCellIndex;
  Map<int, Offset> cellOffsets = {};
  double _horizontalSplitRatio = 0.5; // Initial 50/50 horizontal split
  double _verticalSplitRatio = 0.5;
  double horizontalSplitRatio1 = 0.5; // Initial 50/50 horizontal split
  double verticalSplitRatio1 = 0.5; // Initial 50/50 vertical split

  final double _minRatio = 0.1; // Min size ratio for a cell
  final double _maxRatio = 0.9;
  final double minRatio1 = 0.1; // Min size ratio for a cell
  final double maxRatio1 = 0.9; // Max size ratio for a cell

  final double _dividerThickness = 10.0; // Thickness of the line dividers
  final double _cornerHandleSize = 24.0;
  final double dividerThickness1 = 10.0; // Thickness of the line dividers
  final double cornerHandleSize1 = 24.0; // Size of the corner drag handle
  final double dividerThickness2 = 10.0; // Thickness of the line dividers
  final double cornerHandleSize2 = 24.0;
  // ---

  @override
  void initState() {
    // imageprovider = Provider.of<ImageProviderModel>(context, listen: false); // Keep if needed
    super.initState();
  }

  // Helper to build individual collage cells
  Widget _buildCollageCell(
      {required int index, required String imagePath, required BoxFit fit}) {
    bool isSelected = _selectedCellIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCellIndex = isSelected ? null : index;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          border: isSelected
              ? Border.all(color: Colors.green, width: 4.0)
              : Border.all(color: Colors.black26, width: 0.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          imagePath,
          fit: fit,
          width: double.infinity,
          height: double.infinity,
          // Optional: Add error builder for images
          errorBuilder: (context, error, stackTrace) => const Center(
              child: Icon(Icons.broken_image, size: 40, color: Colors.grey)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<String> images = [
      "assets/images/cat.png",
      "assets/images/tiger.png",
      "assets/images/option.jpg",
      "assets/images/texture_40.png",
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text(
          "Resizable Collage",
          style: TextStyle(fontSize: 23, color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          IconButton(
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
                size: 19,
                color: Colors.red,
              ))
        ],
      ),
      body: SingleChildScrollView(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: AspectRatio(
              aspectRatio: 1.0,
              child: Container(
                decoration: BoxDecoration(
                    color: Colors.grey[200], // Lighter background
                    border: Border.all(color: Colors.black54) // Outer border
                    ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    double width = constraints.maxWidth;
                    double height = constraints.maxHeight;

                    // Calculate absolute positions for dividers/handles
                    double verticalDividerX = width * _horizontalSplitRatio;
                    double horizontalDividerY = height * _verticalSplitRatio;

                    // Calculate flex factors (ensure minimum flex of 1)
                    int horizontalFlex1 =
                        math.max(1, (_horizontalSplitRatio * 100).round());
                    int horizontalFlex2 = math.max(
                        1, ((1.0 - _horizontalSplitRatio) * 100).round());
                    int verticalFlex1 =
                        math.max(1, (_verticalSplitRatio * 100).round());
                    int verticalFlex2 = math.max(
                        1, ((1.0 - _verticalSplitRatio) * 100).round());

                    return Stack(
                      clipBehavior: Clip
                          .none, // Allow handles to overflow slightly if needed
                      children: [
                        // --- The Grid Layout ---

                        Column(
                          children: [
                            Expanded(
                              flex: verticalFlex1,
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: horizontalFlex1,
                                    child: _buildCollageCell(
                                        index: 0,
                                        imagePath: images[0],
                                        fit: BoxFit.cover),
                                  ),
                                  Expanded(
                                    flex: horizontalFlex2,
                                    child: _buildCollageCell(
                                        index: 1,
                                        imagePath: images[1],
                                        fit: BoxFit.cover),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              flex: verticalFlex2,
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: horizontalFlex1,
                                    child: _buildCollageCell(
                                        index: 2,
                                        imagePath: images[2],
                                        fit: BoxFit.cover),
                                  ),
                                  Expanded(
                                    flex: horizontalFlex2,
                                    child: _buildCollageCell(
                                        index: 3,
                                        imagePath: images[3],
                                        fit: BoxFit.cover),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        // --- Draggable Vertical Divider ---
                        Positioned(
                          left: verticalDividerX - (_dividerThickness / 2),
                          top: 0,
                          bottom: 0,
                          width: _dividerThickness,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onHorizontalDragUpdate: (details) {
                              setState(() {
                                // Calculate new ratio based on the drag position relative to container width
                                // Use the global position for more consistent behavior
                                final RenderBox box =
                                    context.findRenderObject() as RenderBox;
                                final Offset localOffset =
                                    box.globalToLocal(details.globalPosition);
                                double newRatio = localOffset.dx / width;

                                _horizontalSplitRatio =
                                    newRatio.clamp(_minRatio, _maxRatio);
                              });
                            },
                            child: MouseRegion(
                              // Change cursor on hover (web/desktop)
                              cursor: SystemMouseCursors.resizeLeftRight,
                              child: Container(
                                color: Colors.black
                                    .withOpacity(0.1), // Subtle color
                                // Add a visual line inside
                                alignment: Alignment.center,
                                child: Container(
                                    width: 1.5, color: Colors.black54),
                              ),
                            ),
                          ),
                        ),

                        // --- Draggable Horizontal Divider ---
                        Positioned(
                          left: 0,
                          right: 0,
                          top: horizontalDividerY - (_dividerThickness / 2),
                          height: _dividerThickness,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onVerticalDragUpdate: (details) {
                              setState(() {
                                // Calculate new ratio based on drag position relative to container height
                                final RenderBox box =
                                    context.findRenderObject() as RenderBox;
                                final Offset localOffset =
                                    box.globalToLocal(details.globalPosition);
                                double newRatio = localOffset.dy / height;

                                _verticalSplitRatio =
                                    newRatio.clamp(_minRatio, _maxRatio);
                              });
                            },
                            child: MouseRegion(
                              // Change cursor on hover (web/desktop)
                              cursor: SystemMouseCursors.resizeUpDown,
                              child: Container(
                                color: Colors.black
                                    .withOpacity(0.1), // Subtle color
                                // Add a visual line inside
                                alignment: Alignment.center,
                                child: Container(
                                    height: 1.5, color: Colors.black54),
                              ),
                            ),
                          ),
                        ),

                        // --- Draggable Corner Handle (Vertex) ---
                        Positioned(
                          left: verticalDividerX -
                              (_cornerHandleSize / 2), // Center the handle
                          top: horizontalDividerY -
                              (_cornerHandleSize / 2), // Center the handle
                          width: _cornerHandleSize,
                          height: _cornerHandleSize,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onPanUpdate: (details) {
                              // Use onPanUpdate for simultaneous X/Y drag
                              setState(() {
                                // Calculate the change in ratio based on the drag delta
                                double dxRatioChange = details.delta.dx / width;
                                double dyRatioChange =
                                    details.delta.dy / height;

                                // Update both ratios and clamp them
                                _horizontalSplitRatio =
                                    (_horizontalSplitRatio + dxRatioChange)
                                        .clamp(_minRatio, _maxRatio);
                                _verticalSplitRatio =
                                    (_verticalSplitRatio + dyRatioChange)
                                        .clamp(_minRatio, _maxRatio);
                              });
                            },
                            child: MouseRegion(
                              cursor: SystemMouseCursors
                                  .resizeLeftRight, // Or resizeUpDown, or allScroll
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle, // Make it a circle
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
          ),
          SizedBox(
            height: 20,
          ),
          Container(
            height: 300,
            width: 350, // Use fixed width from request
            decoration: BoxDecoration(
                color: Colors.yellow,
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
                int horizontalFlex3 =
                    math.max(1, ((1.0 - horizontalSplitRatio1) * 100).round());

                return Stack(
                  clipBehavior:
                      Clip.none, // Allow handles to overflow slightly if needed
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
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // --- Draggable Vertical Divider ---
                    Positioned(
                      left: verticalDividerX - (dividerThickness1 / 2),
                      top: 0,
                      bottom: 0, // Span full height
                      width: dividerThickness1,
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onHorizontalDragUpdate: (details) {
                          setState(() {
                            // Calculate new ratio based on the drag position relative to container width
                            final RenderBox box =
                                context.findRenderObject() as RenderBox;
                            final Offset localOffset =
                                box.globalToLocal(details.globalPosition);
                            double newRatio = localOffset.dx / availableWidth;

                            horizontalSplitRatio1 =
                                newRatio.clamp(minRatio1, maxRatio1);
                          });
                        },
                        child: MouseRegion(
                          // Change cursor on hover (web/desktop)
                          cursor: SystemMouseCursors.resizeLeftRight,
                          child: Container(
                            color:
                                Colors.black.withOpacity(0.1), // Subtle color
                            // Add a visual line inside
                            alignment: Alignment.center,
                            child: Container(width: 1.5, color: Colors.black54),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          SizedBox(
            height: 5,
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
                      availableWidth * verticalSplitRatio1;

                  int horizontalFlex2 =
                      math.max(1, (verticalSplitRatio1 * 100).round());
                  int horizontalFlex3 =
                      math.max(1, ((1.0 - verticalSplitRatio1) * 100).round());

                  // Ensure a valid value for horizontalDividerY
                  double horizontalDividerY =
                      availableHeight * verticalSplitRatio1;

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
                                  fit: BoxFit.cover,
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
                                  fit: BoxFit.cover,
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
                            (dividerThickness1 / 2), // No null error now
                        height: dividerThickness1,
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
                              verticalSplitRatio1 =
                                  newRatio.clamp(minRatio1, maxRatio1);
                            });
                          },
                          child: MouseRegion(
                            cursor: SystemMouseCursors.resizeUpDown,
                            child: Container(
                              color: Colors.black.withOpacity(0.1),
                              alignment: Alignment.center,
                              child:
                                  Container(height: 1.5, color: Colors.black54),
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
        ]),
      ),
    );
  }
}
