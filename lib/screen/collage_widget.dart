import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:photo_college/provider/imageprovider%20model.dart';
import 'package:photo_college/screen/pic_collage.dart';
import 'package:photo_college/screen/thumbnail.dart';
import 'package:provider/provider.dart';

class CollageWidget extends StatefulWidget {
  const CollageWidget({Key? key}) : super(key: key);

  @override
  _CollageWidgetState createState() => _CollageWidgetState();
}

class _CollageWidgetState extends State<CollageWidget> {
  late ImageProviderModel imageProvider;
  double horizontalSplitRatio = 0.5;
  double verticalSplitRatio = 0.5;
  double horizontalSplitRatio1 = 0.5;
  double verticalSplitRatio1 = 0.5;
  double horizontalSplitRatio2 = 0.5;
  double verticalSplitRatio2 = 0.5;
  int? selectedIndex;
  List<double> containerHeights = [
    0.25,
    0.25,
    0.25,
    0.25
  ]; // Initial heights (sum to 1.0)
  bool isDragging = false;
  int? activeDividerIndex;

  final double minRatio1 = 0.1;
  final double maxRatio1 = 0.9;
  final double minRatio2 = 0.1;
  final double maxRatio2 = 0.9;

  // New variables for drag positions
  Offset topLeftPosition = Offset(0, 0);
  Offset topRightPosition = Offset(0, 0);
  Offset bottomLeftPosition = Offset(0, 0);
  Offset bottomRightPosition = Offset(0, 0);
  Offset leftPosition = Offset(0, 0);
  Offset rightPosition = Offset(0, 0);

  final double minRatio = 0.1;
  final double maxRatio = 0.9;
  final double dividerThickness = 10.0;
  final Color dividerColor = Colors.grey;
  final double dividerLineThickness = 1.5;
  final Color selectedBorderColor = Colors.blue;
  final double selectedBorderWidth = 3.0;

  Widget buildVerticalDivider1(BuildContext context, int dividerIndex) {
    return GestureDetector(
      onVerticalDragStart: (details) {
        setState(() {
          isDragging = true;
          activeDividerIndex = dividerIndex;
        });
      },
      onVerticalDragUpdate: (details) {
        setState(() {
          // Calculate new heights
          double delta = details.primaryDelta! / 300; // 300 is container height

          // Ensure we don't go below minimum height (10% each)
          if (containerHeights[dividerIndex] + delta > 0.1 &&
              containerHeights[dividerIndex + 1] - delta > 0.1) {
            containerHeights[dividerIndex] += delta;
            containerHeights[dividerIndex + 1] -= delta;
          }
        });
      },
      onVerticalDragEnd: (details) {
        setState(() {
          isDragging = false;
          activeDividerIndex = null;
        });
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeUpDown,
        child: Container(
          height: 5,
          width: double.infinity,
          color: isDragging && activeDividerIndex == dividerIndex
              ? Colors.green
              : Colors.transparent,
        ),
      ),
    );
  }

  @override
  void initState() {
    imageProvider = Provider.of<ImageProviderModel>(context, listen: false);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        title: const Text(
          'Selectable & Draggable Collage',
          style: TextStyle(fontSize: 23, color: Colors.white),
        ),
        centerTitle: true,
        leading: Padding(
          padding: EdgeInsets.only(left: 15),
          child: CircleAvatar(
            backgroundColor: Colors.green,
            radius: 20,
            child: CloseButton(
              color: Colors.white,
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 14),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.green,
              child: IconButton(
                  onPressed: () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (context) => MyApp2()));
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
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Container(
                  height: 360,
                  width: 380,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black54),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final availableWidth = constraints.maxWidth;
                      final availableHeight = constraints.maxHeight;

                      double verticalDividerX =
                          availableWidth * horizontalSplitRatio;
                      double horizontalDividerY =
                          availableHeight * verticalSplitRatio;
                      return Stack(
                        children: [
                          Column(
                            children: [
                              // Top Container (Yellow)
                              Expanded(
                                flex: (verticalSplitRatio * 100).toInt(),
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedIndex = 0;
                                    });
                                    imageProvider.pickImage("employee");
                                  },
                                  onPanUpdate: (details) {
                                    setState(() {
                                      topLeftPosition += details.delta;
                                      topRightPosition += details.delta;
                                      // Update split ratios based on new position
                                      verticalSplitRatio = (horizontalDividerY +
                                              details.delta.dy) /
                                          availableHeight;
                                      verticalSplitRatio = verticalSplitRatio
                                          .clamp(minRatio, maxRatio);
                                    });
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: selectedIndex == 0
                                            ? Colors.green
                                            : Colors.transparent,
                                        width: 2.3,
                                      ),
                                      color: Colors.yellow,
                                    ),
                                    child: Consumer<ImageProviderModel>(
                                      builder: (context, imageProvider, child) {
                                        return imageProvider.employee != null
                                            ? Image.file(
                                                imageProvider.employee!,
                                                fit: BoxFit.cover,
                                              )
                                            : const Center(child: Text(""));
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              _buildVerticalDivider(
                                  context, availableWidth, availableHeight),

                              // Middle Row
                              Expanded(
                                flex: (verticalSplitRatio * 100).toInt(),
                                child: Row(
                                  children: [
                                    // Top-Left Cell (Red)
                                    Expanded(
                                      flex:
                                          (horizontalSplitRatio * 100).toInt(),
                                      child: GestureDetector(
                                        onTap: () {
                                          imageProvider.pickImage("employee");
                                          setState(() {
                                            selectedIndex = 1;
                                          });
                                        },
                                        onPanUpdate: (details) {
                                          setState(() {
                                            topLeftPosition += details.delta;
                                            bottomLeftPosition += details.delta;
                                            // Update both horizontal and vertical ratios
                                            horizontalSplitRatio =
                                                (verticalDividerX +
                                                        details.delta.dx) /
                                                    availableWidth;
                                            verticalSplitRatio =
                                                (horizontalDividerY +
                                                        details.delta.dy) /
                                                    availableHeight;
                                            horizontalSplitRatio =
                                                horizontalSplitRatio.clamp(
                                                    minRatio, maxRatio);
                                            verticalSplitRatio =
                                                verticalSplitRatio.clamp(
                                                    minRatio, maxRatio);
                                          });
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: selectedIndex == 1
                                                  ? Colors.green
                                                  : Colors.transparent,
                                              width: 2.3,
                                            ),
                                            color: Colors.red,
                                          ),
                                          child: Consumer<ImageProviderModel>(
                                            builder: (context, imageProvider,
                                                child) {
                                              return imageProvider.employee !=
                                                      null
                                                  ? Image.file(
                                                      imageProvider.employee!,
                                                      fit: BoxFit.cover,
                                                    )
                                                  : const Center(
                                                      child: Text(""));
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                    _buildHorizontalDivider(context,
                                        availableWidth, availableHeight),
                                    // Top-Right Cell (Yellow)
                                    Expanded(
                                      flex: ((1.0 - horizontalSplitRatio) * 100)
                                          .toInt(),
                                      child: GestureDetector(
                                        onTap: () {
                                          imageProvider.pickImage("id2");
                                          setState(() {
                                            selectedIndex = 2;
                                          });
                                        },
                                        onPanUpdate: (details) {
                                          setState(() {
                                            topRightPosition += details.delta;
                                            bottomRightPosition +=
                                                details.delta;
                                            // Update both horizontal and vertical ratios
                                            horizontalSplitRatio =
                                                (verticalDividerX +
                                                        details.delta.dx) /
                                                    availableWidth;
                                            verticalSplitRatio =
                                                (horizontalDividerY +
                                                        details.delta.dy) /
                                                    availableHeight;
                                            horizontalSplitRatio =
                                                horizontalSplitRatio.clamp(
                                                    minRatio, maxRatio);
                                            verticalSplitRatio =
                                                verticalSplitRatio.clamp(
                                                    minRatio, maxRatio);
                                          });
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: selectedIndex == 2
                                                  ? Colors.green
                                                  : Colors.transparent,
                                              width: 2.3,
                                            ),
                                            color: Colors.yellow,
                                          ),
                                          child: Consumer<ImageProviderModel>(
                                            builder: (context, imageProvider,
                                                child) {
                                              return imageProvider.id2 != null
                                                  ? Image.file(
                                                      imageProvider.id2!,
                                                      fit: BoxFit.cover,
                                                    )
                                                  : const Center(
                                                      child: Text(""));
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _buildVerticalDivider(
                                  context, availableWidth, availableHeight),
                              // Bottom Row
                              Expanded(
                                flex:
                                    ((1.0 - verticalSplitRatio) * 100).toInt(),
                                child: Row(
                                  children: [
                                    // Bottom-Left Cell (Yellow)
                                    Expanded(
                                      flex:
                                          (horizontalSplitRatio * 100).toInt(),
                                      child: GestureDetector(
                                        onTap: () {
                                          imageProvider.pickImage("id3");
                                          setState(() {
                                            selectedIndex = 3;
                                          });
                                        },
                                        onPanUpdate: (details) {
                                          setState(() {
                                            bottomLeftPosition += details.delta;
                                            topLeftPosition += details.delta;
                                            // Update both horizontal and vertical ratios
                                            horizontalSplitRatio =
                                                (verticalDividerX +
                                                        details.delta.dx) /
                                                    availableWidth;
                                            verticalSplitRatio =
                                                (horizontalDividerY +
                                                        details.delta.dy) /
                                                    availableHeight;
                                            horizontalSplitRatio =
                                                horizontalSplitRatio.clamp(
                                                    minRatio, maxRatio);
                                            verticalSplitRatio =
                                                verticalSplitRatio.clamp(
                                                    minRatio, maxRatio);
                                          });
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: selectedIndex == 3
                                                  ? Colors.green
                                                  : Colors.transparent,
                                              width: 2.3,
                                            ),
                                            color: Colors.yellow,
                                          ),
                                          child: Consumer<ImageProviderModel>(
                                            builder: (context, imageProvider,
                                                child) {
                                              return imageProvider.id3 != null
                                                  ? Image.file(
                                                      imageProvider.id3!,
                                                      fit: BoxFit.cover,
                                                    )
                                                  : const Center(
                                                      child: Text(""));
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                    _buildHorizontalDivider(context,
                                        availableWidth, availableHeight),
                                    // Bottom-Right Cell (Orange)
                                    Expanded(
                                      flex: ((1.0 - horizontalSplitRatio) * 100)
                                          .toInt(),
                                      child: GestureDetector(
                                        onTap: () {
                                          imageProvider.pickImage("id4");
                                          setState(() {
                                            selectedIndex = 4;
                                          });
                                        },
                                        onPanUpdate: (details) {
                                          setState(() {
                                            bottomRightPosition +=
                                                details.delta;
                                            topRightPosition += details.delta;
                                            // Update both horizontal and vertical ratios
                                            horizontalSplitRatio =
                                                (verticalDividerX +
                                                        details.delta.dx) /
                                                    availableWidth;
                                            verticalSplitRatio =
                                                (horizontalDividerY +
                                                        details.delta.dy) /
                                                    availableHeight;
                                            horizontalSplitRatio =
                                                horizontalSplitRatio.clamp(
                                                    minRatio, maxRatio);
                                            verticalSplitRatio =
                                                verticalSplitRatio.clamp(
                                                    minRatio, maxRatio);
                                          });
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: selectedIndex == 4
                                                  ? Colors.green
                                                  : Colors.transparent,
                                              width: 2.3,
                                            ),
                                            color: Colors.orange,
                                          ),
                                          child: Consumer<ImageProviderModel>(
                                            builder: (context, imageProvider,
                                                child) {
                                              return imageProvider.id4 != null
                                                  ? Image.file(
                                                      imageProvider.id4!,
                                                      width: 400,
                                                      fit: BoxFit.contain,
                                                    )
                                                  : const Center(
                                                      child: Text(""));
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                height: 300,
                width: 350,
                decoration: BoxDecoration(
                  color: Colors.teal,
                  border: Border.all(color: Colors.black54),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    double availableWidth = constraints.maxWidth;
                    double availableHeight = constraints.maxHeight;
                    double verticalDividerX =
                        availableWidth * horizontalSplitRatio1;
                    double horizontalDividerY =
                        availableHeight * verticalSplitRatio1;
                    double horizontalDivider2Y =
                        availableHeight * verticalSplitRatio1;
                    double horizontalDivider3Y =
                        availableHeight * verticalSplitRatio1;
                    double horizontalDivider4Y =
                        availableHeight * verticalSplitRatio1;

                    int horizontalFlex2 =
                        math.max(1, (horizontalSplitRatio1 * 100).round());
                    int horizontalFlex3 = math.max(
                        1, ((1.0 - horizontalSplitRatio1) * 100).round());

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left Container (Red)
                            Expanded(
                              flex: horizontalFlex2,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedIndex = 8;
                                  });
                                },
                                onPanUpdate: (details) {
                                  setState(() {
                                    leftPosition += details.delta;
                                    // Update horizontal ratio
                                    horizontalSplitRatio1 =
                                        (verticalDividerX + details.delta.dx) /
                                            availableWidth;
                                    horizontalSplitRatio1 =
                                        horizontalSplitRatio1.clamp(
                                            minRatio1, maxRatio1);
                                  });
                                },
                                child: Container(
                                  height: 160,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: selectedIndex == 8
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
                            // Right Container (Blue)
                            Expanded(
                              flex: horizontalFlex3,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedIndex = 10;
                                  });
                                },
                                onPanUpdate: (details) {
                                  setState(() {
                                    rightPosition += details.delta;
                                    // Update horizontal ratio
                                    horizontalSplitRatio1 =
                                        (verticalDividerX + details.delta.dx) /
                                            availableWidth;
                                    horizontalSplitRatio1 =
                                        horizontalSplitRatio1.clamp(
                                            minRatio1, maxRatio1);
                                  });
                                },
                                child: Container(
                                  height: 300,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: selectedIndex == 10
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
                        // Draggable Vertical Divider
                        Positioned(
                          left: verticalDividerX - (dividerThickness / 2),
                          top: 0,
                          bottom: 0,
                          width: dividerThickness,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onHorizontalDragUpdate: (details) {
                              setState(() {
                                final RenderBox box =
                                    context.findRenderObject() as RenderBox;
                                final Offset localOffset =
                                    box.globalToLocal(details.globalPosition);
                                double newRatio =
                                    localOffset.dx / availableWidth;
                                horizontalSplitRatio1 =
                                    newRatio.clamp(minRatio1, maxRatio1);
                              });
                            },
                            child: MouseRegion(
                              cursor: SystemMouseCursors.resizeLeftRight,
                              child: Container(
                                color: Colors.black.withOpacity(0.1),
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
              SizedBox(
                height: 20,
              ),
              Padding(
                padding: EdgeInsets.all(12.0),
                child: Container(
                  height: 300,
                  width: 350,
                  decoration: BoxDecoration(color: Colors.purple),
                  child: LayoutBuilder(builder: (context, constraints) {
                    return Consumer<ImageProviderModel>(
                      builder: (context, imageProvider, child) {
                        return Stack(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // First container
                                Expanded(
                                  flex: (containerHeights[0] * 100).toInt(),
                                  child: GestureDetector(
                                    onTap: () {
                                      imageProvider.pickImage("employee1");
                                      setState(() {
                                        selectedIndex = 13;
                                      });
                                    },
                                    child: Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: Colors.grey,
                                        border: Border.all(
                                          color: selectedIndex == 13
                                              ? Colors.green
                                              : Colors.transparent,
                                          width: 3.0,
                                        ),
                                      ),
                                      child: Consumer<ImageProviderModel>(
                                        builder:
                                            (context, imageProvider, child) {
                                          return imageProvider.employee1 != null
                                              ? Image.file(
                                                  imageProvider.employee1!,
                                                  fit: BoxFit.cover,
                                                )
                                              : const Center(child: Text(""));
                                        },
                                      ),
                                    ),
                                  ),
                                ),

                                // First divider
                                buildVerticalDivider1(context, 0),

                                // Second container
                                Expanded(
                                  flex: (containerHeights[1] * 100).toInt(),
                                  child: GestureDetector(
                                    onTap: () {
                                      imageProvider.pickImage("employee2");
                                      setState(() {
                                        selectedIndex = 14;
                                      });
                                    },
                                    child: Container(
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: Colors.yellowAccent,
                                          border: Border.all(
                                            color: selectedIndex == 14
                                                ? Colors.green
                                                : Colors.transparent,
                                            width: 3.0,
                                          ),
                                        ),
                                        child: imageProvider.employee2 != null
                                            ? Image.file(
                                                imageProvider.employee2!,
                                                fit: BoxFit.cover,
                                              )
                                            : const Center(child: Text(""))),
                                  ),
                                ),

                                // Second divider
                                buildVerticalDivider1(context, 1),

                                // Third container
                                Expanded(
                                  flex: (containerHeights[2] * 100).toInt(),
                                  child: GestureDetector(
                                    onTap: () async {
                                      await imageProvider
                                          .pickImage("employee3");
                                      setState(() {
                                        selectedIndex = 15;
                                      });
                                    },
                                    child: Container(
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: Colors.redAccent,
                                          border: Border.all(
                                            color: selectedIndex == 15
                                                ? Colors.green
                                                : Colors.transparent,
                                            width: 3.0,
                                          ),
                                        ),
                                        child: imageProvider.employee3 != null
                                            ? Image.file(
                                                imageProvider.employee3!,
                                                fit: BoxFit.cover,
                                              )
                                            : const Center(child: Text(""))),
                                  ),
                                ),

                                // Third divider
                                buildVerticalDivider1(context, 2),

                                // Fourth container
                                Expanded(
                                  flex: (containerHeights[3] * 100).toInt(),
                                  child: GestureDetector(
                                    onTap: () async {
                                      await imageProvider
                                          .pickImage("employee4");

                                      setState(() {
                                        selectedIndex = 16;
                                      });
                                    },
                                    child: Container(
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: Colors.purpleAccent,
                                          border: Border.all(
                                            color: selectedIndex == 16
                                                ? Colors.green
                                                : Colors.transparent,
                                            width: 3.0,
                                          ),
                                        ),
                                        child: imageProvider.employee4 != null
                                            ? Image.file(
                                                imageProvider.employee4!,
                                                fit: BoxFit.cover,
                                              )
                                            : const Center(child: Text(""))),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    );
                  }),
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Padding(
                padding: EdgeInsets.only(left: 15),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    "Collage",
                    style: TextStyle(fontSize: 22),
                  ),
                ),
              ),
              SizedBox(
                height: 5,
              ),
              Padding(
                padding: EdgeInsets.all(12.0),
                child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      Thumbnail1(assets: "")));
                          setState(() {
                            selectedIndex = 1;
                          });
                        },
                        child: Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                                color: selectedIndex == 1
                                    ? Colors.green
                                    : Colors.transparent),
                          ),
                          child: Image.asset("assets/images/1.png"),
                        ),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      Thumbnail1(assets: "")));
                          setState(() {
                            selectedIndex = 2;
                          });
                        },
                        child: Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                                color: selectedIndex == 2
                                    ? Colors.green
                                    : Colors.transparent),
                          ),
                          child: Image.asset("assets/images/2.png"),
                        ),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      Thumbnail1(assets: "")));
                          setState(() {
                            selectedIndex = 5;
                          });
                        },
                        child: Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                                color: selectedIndex == 5
                                    ? Colors.green
                                    : Colors.transparent),
                          ),
                          child: Image.asset("assets/images/5.png"),
                        ),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      Thumbnail1(assets: "")));
                          setState(() {
                            selectedIndex = 6;
                          });
                        },
                        child: Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                                color: selectedIndex == 6
                                    ? Colors.green
                                    : Colors.transparent),
                          ),
                          child: Image.asset("assets/images/6.png"),
                        ),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      Thumbnail1(assets: "")));
                          setState(() {
                            selectedIndex = 8;
                          });
                        },
                        child: Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                                color: selectedIndex == 8
                                    ? Colors.green
                                    : Colors.transparent),
                          ),
                          child: Image.asset("assets/images/8.png"),
                        ),
                      ),
                    ])),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVerticalDivider(
      BuildContext context, double availableWidth, double availableHeight) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragUpdate: (details) {
        final RenderBox box = context.findRenderObject() as RenderBox;
        final Offset localOffset = box.globalToLocal(details.globalPosition);
        double newRatio =
            (localOffset.dy / availableHeight).clamp(minRatio, maxRatio);
        if ((newRatio - verticalSplitRatio).abs() > 0.01) {
          setState(() {
            verticalSplitRatio = newRatio;
          });
        }
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeUpDown,
        child: Container(
          color: Colors.transparent,
          alignment: Alignment.center,
          child: Container(
            height: dividerLineThickness,
            color: dividerColor,
          ),
        ),
      ),
    );
  }

  Widget _buildHorizontalDivider(
      BuildContext context, double availableWidth, double availableHeight) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragUpdate: (details) {
        final RenderBox box = context.findRenderObject() as RenderBox;
        final Offset localOffset = box.globalToLocal(details.globalPosition);
        double newRatio =
            (localOffset.dx / availableWidth).clamp(minRatio, maxRatio);
        if ((newRatio - horizontalSplitRatio).abs() > 0.01) {
          setState(() {
            horizontalSplitRatio = newRatio;
          });
        }
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeLeftRight,
        child: Container(
          color: Colors.transparent,
          alignment: Alignment.center,
          child: Container(
            width: dividerLineThickness,
            color: dividerColor,
          ),
        ),
      ),
    );
  }
}

// import 'dart:math' as math;
//
// import 'package:flutter/material.dart';
// import 'package:photo_college/provider/imageprovider%20model.dart';
// import 'package:provider/provider.dart'; // Required for MouseRegion cursors
//
// class CollageWidget extends StatefulWidget {
//   const CollageWidget({Key? key}) : super(key: key);
//
//   @override
//   _CollageWidgetState createState() => _CollageWidgetState();
// }
//
// class _CollageWidgetState extends State<CollageWidget> {
//   late ImageProviderModel imageProvider;
//   // --- State Variables ---
//   double horizontalSplitRatio = 0.5; // Ratio for horizontal split (left/right)
//   double verticalSplitRatio = 0.5;
//   double horizontalSplitRatio1 = 0.5; // Initial 50/50 horizontal split
//   double verticalSplitRatio1 = 0.5;
//   double horizontalSplitRatio2 = 0.5; // Initial 50/50 horizontal split
//   double verticalSplitRatio2 = 0.5; // Ratio for vertical split (top/bottom)
//   int? selectedIndex;
//
//   final double minRatio1 = 0.1; // Min size ratio for a cell
//   final double maxRatio1 = 0.9;
//   final double minRatio2 = 0.1; // Min size ratio for a cell
//   final double maxRatio2 = 0.9;
//
//   // Index of the currently selected cell (0-3)
//
//   // --- Configuration ---
//   double top = 100;
//   double left = 100;
//   final double minRatio = 0.1; // Minimum size ratio for any cell dimension
//   final double maxRatio = 0.9; // Maximum size ratio for any cell dimension
//   final double dividerThickness =
//       10.0; // Thickness of the interactive divider area
//   final Color dividerColor = Colors.grey; // Visual color of the divider line
//   final double dividerLineThickness =
//       1.5; // Thickness of the visible divider line
//   final Color selectedBorderColor =
//       Colors.blue; // Border color for selected cell
//   final double selectedBorderWidth = 3.0; // Border width for selected cell
//
//   // Helper method to build a single cell
//   Widget _buildCell(
//       int index, Color color, double availableWidth, double availableHeight) {
//     bool isSelected = selectedIndex == index;
//
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           selectedIndex = index;
//         });
//         print('Selected cell index: $index'); // For debugging
//       },
//       child: Container(
//         // Add border if selected
//         decoration: BoxDecoration(
//           color: color,
//           border: isSelected
//               ? Border.all(
//                   color: selectedBorderColor,
//                   width: selectedBorderWidth,
//                 )
//               : null, // No border if not selected
//         ),
//         // Optional: Add content inside the cell
//         // child: Center(child: Text('Cell $index')),
//       ),
//     );
//   }
//
//   @override
//   void initState() {
//     imageProvider = Provider.of<ImageProviderModel>(context, listen: false);
//     super.initState();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Selectable & Draggable Collage'),
//       ),
//       body: Column(
//         children: [
//           SizedBox(
//             height: 20,
//           ),
//           Padding(
//             padding: const EdgeInsets.all(12.0),
//             child: Container(
//               height: 360,
//               width: 380,
//               decoration: BoxDecoration(
//                 border: Border.all(color: Colors.black54), // Outer border
//                 // Optional: Background for the container itself
//                 // color: Colors.grey[200],
//               ),
//               child: LayoutBuilder(
//                 builder: (context, constraints) {
//                   final availableWidth = constraints.maxWidth;
//                   final availableHeight = constraints.maxHeight;
//
//                   // Calculate flex factors (ensure minimum flex of 1)
//                   // Use ratios directly for flex, avoiding potential rounding issues with *100
//                   // int topFlex = math.max(1, (verticalSplitRatio * 100).round());
//                   // int bottomFlex = math.max(1, ((1.0 - verticalSplitRatio) * 100).round());
//                   // int leftFlex = math.max(1, (horizontalSplitRatio * 100).round());
//                   // int rightFlex = math.max(1, ((1.0 - horizontalSplitRatio) * 100).round());
//
//                   // Calculate absolute positions for dividers (needed for drag calculations)
//                   double verticalDividerX =
//                       availableWidth * horizontalSplitRatio;
//                   double horizontalDividerY =
//                       availableHeight * verticalSplitRatio;
//
//                   return Stack(
//                     children: [
//                       Column(
//                         children: [
//                           Expanded(
//                             flex: (verticalSplitRatio * 100).toInt(),
//                             child: GestureDetector(
//                               onTap: () {
//                                 setState(() {
//                                   selectedIndex = 0;
//                                 });
//                                 imageProvider.pickImage("employee");
//                               },
//                               child: Container(
//                                 width: double.infinity,
//                                 decoration: BoxDecoration(
//                                   border: Border.all(
//                                       color: selectedIndex == 0
//                                           ? Colors.green
//                                           : Colors.transparent,
//                                       width: 2.3),
//                                   color: Colors.yellow,
//                                 ),
//                                 child: Consumer<ImageProviderModel>(
//                                   builder: (context, imageProvider, child) {
//                                     return imageProvider.employee != null
//                                         ? Image.file(
//                                             imageProvider.employee!,
//                                             fit: BoxFit.cover,
//                                           )
//                                         : const Center(child: Text(""));
//                                   },
//                                 ),
//                               ),
//                             ),
//                           ),
//                           _buildVerticalDivider(
//                               context, availableWidth, availableHeight),
//
//                           // --- Top Row ---
//                           Expanded(
//                             // flex: topFlex,
//                             flex: (verticalSplitRatio * 100)
//                                 .toInt(), // Use ratio for flex
//                             child: Row(
//                               children: [
//                                 // Top-Left Cell (Index 0)
//                                 Expanded(
//                                   // flex: leftFlex,
//                                   flex: (horizontalSplitRatio * 100).toInt(),
//                                   child: GestureDetector(
//                                     onTap: () {
//                                       imageProvider.pickImage("employee");
//                                       setState(() {
//                                         selectedIndex = 1;
//                                       });
//                                     },
//                                     child: Container(
//                                       height: 150,
//                                       width: 100,
//                                       decoration: BoxDecoration(
//                                           border: Border.all(
//                                               color: selectedIndex == 1
//                                                   ? Colors.green
//                                                   : Colors.transparent,
//                                               width: 2.3),
//                                           color: Colors.red),
//                                       child: Consumer<ImageProviderModel>(
//                                         builder:
//                                             (context, imageProvider, child) {
//                                           return imageProvider.employee != null
//                                               ? Image.file(
//                                                   imageProvider.employee!,
//                                                   fit: BoxFit.cover,
//                                                 )
//                                               : const Center(child: Text(""));
//                                         },
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 // Horizontal Divider (between 0 and 1)
//                                 _buildHorizontalDivider(
//                                     context, availableWidth, availableHeight),
//                                 // Top-Right Cell (Index 1)
//                                 Expanded(
//                                   // flex: rightFlex,
//                                   flex: ((1.0 - horizontalSplitRatio) * 100)
//                                       .toInt(),
//                                   child: GestureDetector(
//                                     onTap: () {
//                                       imageProvider.pickImage("id2");
//                                       setState(() {
//                                         selectedIndex = 2;
//                                       });
//                                     },
//                                     child: Container(
//                                       height: 150,
//                                       width: 150,
//                                       decoration: BoxDecoration(
//                                           border: Border.all(
//                                               color: selectedIndex == 2
//                                                   ? Colors.green
//                                                   : Colors.transparent,
//                                               width: 2.3),
//                                           color: Colors.yellow),
//                                       child: Consumer<ImageProviderModel>(
//                                         builder:
//                                             (context, imageProvider, child) {
//                                           return imageProvider.id2 != null
//                                               ? Image.file(
//                                                   imageProvider.id2!,
//                                                   fit: BoxFit.cover,
//                                                 )
//                                               : const Center(child: Text(""));
//                                         },
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           // --- Vertical Divider (between top and bottom rows) ---
//                           _buildVerticalDivider(
//                               context, availableWidth, availableHeight),
//                           // --- Bottom Row ---
//                           Expanded(
//                             // flex: bottomFlex,
//                             flex: ((1.0 - verticalSplitRatio) * 100).toInt(),
//                             child: Row(
//                               children: [
//                                 // Bottom-Left Cell (Index 2)
//                                 Expanded(
//                                   // flex: leftFlex,
//                                   flex: (horizontalSplitRatio * 100).toInt(),
//                                   child: GestureDetector(
//                                     onTap: () {
//                                       imageProvider.pickImage("id3");
//                                       setState(() {
//                                         selectedIndex = 3;
//                                       });
//                                     },
//                                     child: Container(
//                                       height: 150,
//                                       width: 150,
//                                       decoration: BoxDecoration(
//                                           border: Border.all(
//                                               color: selectedIndex == 3
//                                                   ? Colors.green
//                                                   : Colors.transparent,
//                                               width: 2.3),
//                                           color: Colors.yellow),
//                                       child: Consumer<ImageProviderModel>(
//                                         builder:
//                                             (context, imageProvider, child) {
//                                           return imageProvider.id3 != null
//                                               ? Image.file(
//                                                   imageProvider.id3!,
//                                                   fit: BoxFit.cover,
//                                                 )
//                                               : const Center(child: Text(""));
//                                         },
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 // Horizontal Divider (between 2 and 3)
//                                 _buildHorizontalDivider(
//                                     context, availableWidth, availableHeight),
//                                 // Bottom-Right Cell (Index 3)
//                                 Expanded(
//                                   // flex: rightFlex,
//                                   flex: ((1.0 - horizontalSplitRatio) * 100)
//                                       .toInt(),
//                                   child: GestureDetector(
//                                     onTap: () {
//                                       imageProvider.pickImage("id4");
//                                       setState(() {
//                                         selectedIndex = 4;
//                                       });
//                                     },
//                                     child: Container(
//                                       height: 150,
//                                       width: 150,
//                                       decoration: BoxDecoration(
//                                           border: Border.all(
//                                               color: selectedIndex == 4
//                                                   ? Colors.green
//                                                   : Colors.transparent,
//                                               width: 2.3),
//                                           color: Colors.orange),
//                                       child: Consumer<ImageProviderModel>(
//                                         builder:
//                                             (context, imageProvider, child) {
//                                           return imageProvider.id4 != null
//                                               ? Image.file(
//                                                   imageProvider.id4!,
//                                                   fit: BoxFit.cover,
//                                                 )
//                                               : const Center(child: Text(""));
//                                         },
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   );
//                 },
//               ),
//             ),
//           ),
//           SizedBox(
//             height: 20,
//           ),
//           Container(
//             height: 300,
//             width: 350, // Use fixed width from request
//             decoration: BoxDecoration(
//                 color: Colors.teal,
//                 border: Border.all(color: Colors.black54) // Outer border
//                 ),
//             // Use LayoutBuilder to get the actual available space if needed,
//             // but here we primarily use the fixed targetWidth/targetHeight
//             child: LayoutBuilder(
//               builder: (context, constraints) {
//                 // Use constraints if you want it to adapt, otherwise use targetWidth/Height
//                 double availableWidth =
//                     constraints.maxWidth; // Should be == targetWidth
//                 double availableHeight =
//                     constraints.maxHeight; // Should be == targetHeight
//
//                 // Calculate absolute position for the vertical divider
//                 double verticalDividerX =
//                     availableWidth * horizontalSplitRatio1;
//
//                 // Calculate flex factors (ensure minimum flex of 1)
//                 int horizontalFlex2 =
//                     math.max(1, (horizontalSplitRatio1 * 100).round());
//                 int horizontalFlex3 =
//                     math.max(1, ((1.0 - horizontalSplitRatio1) * 100).round());
//
//                 return Stack(
//                   clipBehavior:
//                       Clip.none, // Allow handles to overflow slightly if needed
//                   children: [
//                     // --- The Custom Layout Row ---
//                     Row(
//                       // Align children to the top because red container is shorter
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Left Container (Red) - Takes part of the height
//                         Expanded(
//                           flex: horizontalFlex2,
//                           child: GestureDetector(
//                             onTap: () {
//                               setState(() {
//                                 selectedIndex = 8;
//                               });
//                             },
//                             child: Container(
//                                 // Height is fixed relative to the parent in this specific layout
//                                 height: 160,
//                                 width: 160,
//                                 decoration: BoxDecoration(
//                                   border: Border.all(
//                                       color: selectedIndex == 8
//                                           ? Colors.green
//                                           : Colors.transparent,
//                                       width: 1.5), // Or the fixed 150
//                                   color: Colors.red,
//                                 ),
//                                 child: Image.asset(
//                                   "assets/images/option.jpg",
//                                   fit: BoxFit.cover,
//                                 )),
//                           ),
//                         ),
//                         // Right Container (Blue) - Takes full height
//                         Expanded(
//                           flex: horizontalFlex3,
//                           child: GestureDetector(
//                             onTap: () {
//                               setState(() {
//                                 selectedIndex = 10;
//                               });
//                             },
//                             child: Container(
//                               // Takes full available height within the Row
//                               height: 300,
//                               width: 150,
//                               decoration: BoxDecoration(
//                                 border: Border.all(
//                                     color: selectedIndex == 10
//                                         ? Colors.green
//                                         : Colors.transparent,
//                                     width: 2.0),
//                                 color: Colors.blue,
//                               ),
//                               // Optional: Add child content
//                               child: Image.asset(
//                                 "assets/images/tiger.png",
//                                 fit: BoxFit.cover,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//
//                     // --- Draggable Vertical Divider ---
//                     Positioned(
//                       left: verticalDividerX - (dividerThickness / 2),
//                       top: 0,
//                       bottom: 0, // Span full height
//                       width: dividerThickness,
//                       child: GestureDetector(
//                         behavior: HitTestBehavior.translucent,
//                         onHorizontalDragUpdate: (details) {
//                           setState(() {
//                             // Calculate new ratio based on the drag position relative to container width
//                             final RenderBox box =
//                                 context.findRenderObject() as RenderBox;
//                             final Offset localOffset =
//                                 box.globalToLocal(details.globalPosition);
//                             double newRatio = localOffset.dx / availableWidth;
//
//                             horizontalSplitRatio1 =
//                                 newRatio.clamp(minRatio1, maxRatio1);
//                           });
//                         },
//                         child: MouseRegion(
//                           // Change cursor on hover (web/desktop)
//                           cursor: SystemMouseCursors.resizeLeftRight,
//                           child: Container(
//                             color:
//                                 Colors.black.withOpacity(0.1), // Subtle color
//                             // Add a visual line inside
//                             alignment: Alignment.center,
//                             child: Container(width: 1.5, color: Colors.black54),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // --- Helper Widgets for Dividers ---
//
//   Widget _buildVerticalDivider(
//       BuildContext context, double availableWidth, double availableHeight) {
//     return GestureDetector(
//       behavior:
//           HitTestBehavior.translucent, // Capture taps in transparent areas
//       onVerticalDragUpdate: (details) {
//         final RenderBox box = context.findRenderObject() as RenderBox;
//         final Offset localOffset = box.globalToLocal(details.globalPosition);
//         double newRatio =
//             (localOffset.dy / availableHeight).clamp(minRatio, maxRatio);
//         if ((newRatio - verticalSplitRatio).abs() > 0.01) {
//           // Add threshold to avoid excessive rebuilds
//           setState(() {
//             verticalSplitRatio = newRatio;
//           });
//         }
//       },
//       child: MouseRegion(
//         cursor: SystemMouseCursors.resizeUpDown,
//         child: Container(
//           color: Colors.transparent, // Make interaction area transparent
//           alignment: Alignment.center,
//           child: Container(
//             // Visible line
//             height: dividerLineThickness,
//             color: dividerColor,
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildHorizontalDivider(
//       BuildContext context, double availableWidth, double availableHeight) {
//     return GestureDetector(
//       behavior: HitTestBehavior.translucent,
//       onHorizontalDragUpdate: (details) {
//         final RenderBox box = context.findRenderObject() as RenderBox;
//         final Offset localOffset = box.globalToLocal(details.globalPosition);
//         // Note: If you have multiple horizontal dividers and want them
//         // to move independently, you'd need separate ratio variables.
//         // Here, dragging any horizontal divider adjusts the global horizontalSplitRatio.
//         double newRatio =
//             (localOffset.dx / availableWidth).clamp(minRatio, maxRatio);
//         if ((newRatio - horizontalSplitRatio).abs() > 0.01) {
//           // Add threshold
//           setState(() {
//             horizontalSplitRatio = newRatio;
//           });
//         }
//       },
//       child: MouseRegion(
//         cursor: SystemMouseCursors.resizeLeftRight,
//         child: Container(
//           // Take full height within its row
//           color: Colors.transparent, // Interaction area transparent
//           alignment: Alignment.center,
//           child: Container(
//             // Visible line
//             width: dividerLineThickness,
//             color: dividerColor,
//           ),
//         ),
//       ),
//     );
//   }
// }
