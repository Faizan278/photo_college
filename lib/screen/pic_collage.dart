import 'package:flutter/material.dart';
import 'package:photo_college/provider/imageprovider%20model.dart';
import 'package:photo_college/widget/gesture_detector_widget.dart';
import 'package:provider/provider.dart';

class MyApp2 extends StatefulWidget {
  const MyApp2({super.key});

  @override
  State<MyApp2> createState() => _MyApp2State();
}

class _MyApp2State extends State<MyApp2> {
  // For first row containers (purple and red)
  late ImageProviderModel imageprovider;
  int? selectedindex;
  double firstRowLeftWidth = 0.4;
  double firstRowRightWidth = 0.6;

  // For center grey container
  double centerHeight = 0.3;

  // For bottom row containers (cyan and teal)
  double bottomRowLeftWidth = 0.5;
  double bottomRowRightWidth = 0.5;

  bool isDragging = false;
  int? activeDividerIndex;

  Widget buildHorizontalDivider(BuildContext context, int dividerIndex) {
    return GestureDetector(
      onHorizontalDragStart: (details) {
        setState(() {
          isDragging = true;
          activeDividerIndex = dividerIndex;
        });
      },
      onHorizontalDragUpdate: (details) {
        setState(() {
          double delta =
              details.primaryDelta! / MediaQuery.of(context).size.width;

          if (dividerIndex == 0) {
            // First row divider
            if (firstRowLeftWidth + delta > 0.1 &&
                firstRowRightWidth - delta > 0.1) {
              firstRowLeftWidth += delta;
              firstRowRightWidth -= delta;
            }
          } else if (dividerIndex == 1) {
            // Bottom row divider
            if (bottomRowLeftWidth + delta > 0.1 &&
                bottomRowRightWidth - delta > 0.1) {
              bottomRowLeftWidth += delta;
              bottomRowRightWidth -= delta;
            }
          }
        });
      },
      onHorizontalDragEnd: (details) {
        setState(() {
          isDragging = false;
          activeDividerIndex = null;
        });
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeLeftRight,
        child: Container(
          width: 2,
          height: double.infinity,
          color: isDragging && activeDividerIndex == dividerIndex
              ? Colors.green
              : Colors.transparent,
        ),
      ),
    );
  }

  Widget buildVerticalDivider(BuildContext context, int dividerIndex) {
    return GestureDetector(
      onVerticalDragStart: (details) {
        setState(() {
          isDragging = true;
          activeDividerIndex = dividerIndex;
        });
      },
      onVerticalDragUpdate: (details) {
        setState(() {
          double delta =
              details.primaryDelta! / MediaQuery.of(context).size.height;

          if (centerHeight + delta > 0.1 && centerHeight + delta < 0.7) {
            centerHeight += delta;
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
    imageprovider = Provider.of<ImageProviderModel>(context, listen: false);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: const Text(
          "Collage",
          style: TextStyle(fontSize: 23, color: Colors.black),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(22.0),
              child: Container(
                height: 301,
                width: 350,
                decoration: const BoxDecoration(color: Colors.yellow),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // First row with purple and red containers
                    SizedBox(
                      height: 120,
                      child: Row(
                        children: [
                          Expanded(
                            flex: (firstRowLeftWidth * 100).toInt(),
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedindex = 1;
                                  imageprovider.pickImage("app1");
                                });
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: selectedindex == 1
                                          ? Colors.green
                                          : Colors.transparent,
                                      width: 4.0),
                                  color: Colors.purple,
                                ),
                                child: Consumer<ImageProviderModel>(
                                  builder: (context, imageProvider, child) {
                                    return imageProvider.app1 != null
                                        ? Image.file(
                                            imageProvider.app1!,
                                            fit: BoxFit.cover,
                                          )
                                        : const Center(child: Text(""));
                                  },
                                ),
                              ),
                            ),
                          ),
                          buildHorizontalDivider(context, 0),
                          Expanded(
                            flex: (firstRowRightWidth * 100).toInt(),
                            child: GestureDetector(
                              onTap: () {
                                imageprovider.pickImage("app2");
                                setState(() {
                                  selectedindex = 2;
                                });
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: selectedindex == 2
                                          ? Colors.green
                                          : Colors.transparent,
                                      width: 4.0),
                                  color: Colors.red,
                                ),
                                child: Consumer<ImageProviderModel>(
                                  builder: (context, imageProvider, child) {
                                    return imageProvider.app2 != null
                                        ? Image.file(
                                            imageProvider.app2!,
                                            fit: BoxFit.cover,
                                          )
                                        : const Center(child: Text(""));
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    buildVerticalDivider(context, 0),
                    // Vertical divider between first row and center container

                    // Center grey container
                    Expanded(
                      flex: (centerHeight * 100).toInt(),
                      child: GestureDetector(
                        onTap: () {
                          imageprovider.pickImage("app3");
                          setState(() {
                            selectedindex = 3;
                          });
                        },
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                              color: Colors.grey,
                              border: Border.all(
                                  color: selectedindex == 3
                                      ? Colors.green
                                      : Colors.transparent,
                                  width: 4.0)),
                          child: Consumer<ImageProviderModel>(
                            builder: (context, imageProvider, child) {
                              return imageProvider.app3 != null
                                  ? Image.file(
                                      imageProvider.app3!,
                                      fit: BoxFit.cover,
                                    )
                                  : const Center(child: Text(""));
                            },
                          ),
                        ),
                      ),
                    ),
                    // Vertical divider between center container and bottom row
                    buildVerticalDivider(context, 1),

                    // Bottom row with cyan and teal containers
                    Expanded(
                      flex: ((1.0 - centerHeight) * 100).toInt() ~/ 2,
                      child: Row(
                        children: [
                          Expanded(
                            flex: (bottomRowLeftWidth * 100).toInt(),
                            child: GestureDetector(
                              onTap: () {
                                imageprovider.pickImage("app4");
                                setState(() {
                                  selectedindex = 4;
                                });
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                    color: Colors.cyan,
                                    border: Border.all(
                                        color: selectedindex == 4
                                            ? Colors.green
                                            : Colors.transparent,
                                        width: 4.0)),
                                child: Consumer<ImageProviderModel>(
                                  builder: (context, imageProvider, child) {
                                    return imageProvider.app4 != null
                                        ? Image.file(
                                            imageProvider.app4!,
                                            fit: BoxFit.cover,
                                          )
                                        : const Center(child: Text(""));
                                  },
                                ),
                              ),
                            ),
                          ),
                          buildHorizontalDivider(context, 1),
                          Expanded(
                            flex: (bottomRowRightWidth * 100).toInt(),
                            child: GestureDetector(
                              onTap: () {
                                imageprovider.pickImage("app5");
                                setState(() {
                                  selectedindex = 5;
                                });
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: selectedindex == 5
                                          ? Colors.green
                                          : Colors.transparent,
                                      width: 4.0),
                                  color: Colors.teal,
                                ),
                                child: Consumer<ImageProviderModel>(
                                  builder: (context, imageProvider, child) {
                                    return imageProvider.app5 != null
                                        ? Image.file(
                                            imageProvider.app5!,
                                            fit: BoxFit.cover,
                                          )
                                        : const Center(child: Text(""));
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
              ),
            ),
            SizedBox(
              height: 10,
            ),
            Container(
              height: 350,
              width: 300,
              decoration: BoxDecoration(color: Colors.white),
              child: Column(
                children: [
                  SizedBox(
                    height: 30,
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 15),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        "Love is..",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 43),
                    child: Row(
                      children: [
                        Container(
                          height: 180,
                          width: 100,
                          decoration: BoxDecoration(color: Colors.grey),
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  imageprovider.pickImage("app6");
                                },
                                child: Container(
                                  margin: EdgeInsets.all(6.0),
                                  height: 70,
                                  width: 120,
                                  decoration: BoxDecoration(
                                      color: Colors.grey.shade300),
                                  child: InteractiveViewer(
                                    child: Consumer<ImageProviderModel>(
                                      builder: (context, imageProvider, child) {
                                        return imageProvider.app6 != null
                                            ? Image.file(
                                                imageProvider.app6!,
                                                fit: BoxFit.cover,
                                              )
                                            : const Center(
                                                child: Icon(
                                                Icons.photo_album_outlined,
                                                size: 17,
                                                color: Colors.white,
                                              ));
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: 2,
                              ),
                              GestureDetector(
                                onTap: () {
                                  imageprovider.pickImage("app7");
                                },
                                child: Container(
                                  margin: EdgeInsets.all(6.0),
                                  height: 70,
                                  width: 120,
                                  decoration: BoxDecoration(
                                      color: Colors.grey.shade300),
                                  child: InteractiveViewer(
                                    child: Consumer<ImageProviderModel>(
                                      builder: (context, imageProvider, child) {
                                        return imageProvider.app7 != null
                                            ? Image.file(
                                                imageProvider.app7!,
                                                fit: BoxFit.cover,
                                              )
                                            : const Center(
                                                child: Icon(
                                                Icons.photo_album_outlined,
                                                size: 17,
                                                color: Colors.white,
                                              ));
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 20,
                        ),
                        Container(
                          height: 180,
                          width: 100,
                          decoration: BoxDecoration(color: Colors.grey),
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  imageprovider.pickImage("app8");
                                },
                                child: Container(
                                  margin: EdgeInsets.all(6.0),
                                  height: 70,
                                  width: 120,
                                  decoration: BoxDecoration(
                                      color: Colors.grey.shade300),
                                  child: InteractiveViewer(
                                    child: Consumer<ImageProviderModel>(
                                      builder: (context, imageProvider, child) {
                                        return imageProvider.app8 != null
                                            ? Image.file(
                                                imageProvider.app8!,
                                                fit: BoxFit.cover,
                                              )
                                            : const Center(
                                                child: Icon(
                                                Icons.photo_album_outlined,
                                                size: 17,
                                                color: Colors.white,
                                              ));
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: 2,
                              ),
                              GestureDetector(
                                onTap: () {
                                  imageprovider.pickImage("app9");
                                },
                                child: Container(
                                  margin: EdgeInsets.all(6.0),
                                  height: 70,
                                  width: 120,
                                  decoration: BoxDecoration(
                                      color: Colors.grey.shade300),
                                  child: InteractiveViewer(
                                    child: Consumer<ImageProviderModel>(
                                      builder: (context, imageProvider, child) {
                                        return imageProvider.app9 != null
                                            ? Image.file(
                                                imageProvider.app9!,
                                                fit: BoxFit.cover,
                                              )
                                            : const Center(
                                                child: Icon(
                                                Icons.photo_album_outlined,
                                                size: 17,
                                                color: Colors.white,
                                              ));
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
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: Text(
                      "...making pancakes",
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.black),
                    ),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: Text(
                      "in the morning together",
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 20,
            ),
            GestureDetector(
              onTap: () {
                imageprovider.pickImage("heart");
              },
              child: Container(
                height: 300,
                width: 300,
                decoration: BoxDecoration(color: Colors.grey),
                child: Stack(
                  children: [
                    GestureDetectorWidget(
                      child: Consumer<ImageProviderModel>(
                        builder: (context, imageProvider, child) {
                          return imageProvider.heartImage != null
                              ? Image.file(
                                  imageProvider.heartImage!,
                                  fit: BoxFit.cover,
                                )
                              : const Center(child: Text(""));
                        },
                      ),
                    ),
                    Image.asset(
                      "assets/images/heart.png",
                      fit: BoxFit.cover,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
//
// class MyApp2 extends StatefulWidget {
//   const MyApp2({super.key});
//
//   @override
//   State<MyApp2> createState() => _MyApp2State();
// }
//
// class _MyApp2State extends State<MyApp2> {
//   List<double> containerWidths = [0.25, 0.25, 0.25, 0.25];
//   List<double> containerHeights = [0.25, 0.25, 0.25, 0.25];
//   bool isDragging = false;
//   int? activeDividerIndex;
//   Widget buildHorizontalDivider(BuildContext context, int dividerIndex) {
//     return GestureDetector(
//       onHorizontalDragStart: (details) {
//         setState(() {
//           isDragging = true;
//           activeDividerIndex = dividerIndex;
//         });
//       },
//       onHorizontalDragUpdate: (details) {
//         setState(() {
//           // Calculate new widths
//           double delta = details.primaryDelta! / 350; // 350 is container width
//
//           // Ensure we don't go below minimum width (10% each)
//           if (containerWidths[dividerIndex] + delta > 0.1 &&
//               containerWidths[dividerIndex + 1] - delta > 0.1) {
//             containerWidths[dividerIndex] += delta;
//             containerWidths[dividerIndex + 1] -= delta;
//           }
//         });
//       },
//       onHorizontalDragEnd: (details) {
//         setState(() {
//           isDragging = false;
//           activeDividerIndex = null;
//         });
//       },
//       child: MouseRegion(
//         cursor: SystemMouseCursors.resizeLeftRight,
//         child: Container(
//           width: 5, // Changed from height to width
//           height: double.infinity, // Changed from width to height
//           color: isDragging && activeDividerIndex == dividerIndex
//               ? Colors.green
//               : Colors.transparent,
//         ),
//       ),
//     );
//   }
//
//   Widget buildVerticalDivider1(BuildContext context, int dividerIndex) {
//     return GestureDetector(
//       onVerticalDragStart: (details) {
//         setState(() {
//           isDragging = true;
//           activeDividerIndex = dividerIndex;
//         });
//       },
//       onVerticalDragUpdate: (details) {
//         setState(() {
//           // Calculate new heights
//           double delta = details.primaryDelta! / 300; // 300 is container height
//
//           // Ensure we don't go below minimum height (10% each)
//           if (containerHeights[dividerIndex] + delta > 0.1 &&
//               containerHeights[dividerIndex + 1] - delta > 0.1) {
//             containerHeights[dividerIndex] += delta;
//             containerHeights[dividerIndex + 1] -= delta;
//           }
//         });
//       },
//       onVerticalDragEnd: (details) {
//         setState(() {
//           isDragging = false;
//           activeDividerIndex = null;
//         });
//       },
//       child: MouseRegion(
//         cursor: SystemMouseCursors.resizeUpDown,
//         child: Container(
//           height: 5,
//           width: double.infinity,
//           color: isDragging && activeDividerIndex == dividerIndex
//               ? Colors.green
//               : Colors.transparent,
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         backgroundColor: Colors.green,
//         title: Text(
//           "Collage",
//           style: TextStyle(fontSize: 23, color: Colors.black),
//         ),
//         centerTitle: true,
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             SizedBox(
//               height: 20,
//             ),
//             Padding(
//               padding: EdgeInsets.all(22.0),
//               child: Container(
//                 height: 301,
//                 width: 350,
//                 decoration: BoxDecoration(color: Colors.yellow),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Expanded(
//                           flex: (containerWidths[0] * 100).toInt(),
//                           child: Container(
//                             height: 120,
//                             width: 80,
//                             color: Colors.purple,
//                           ),
//                         ),
//                         // buildHorizontalDivider(context, 0),
//                         Container(
//                           height: 120,
//                           width: 178,
//                           color: Colors.red,
//                         ),
//                       ],
//                     ),
//                     Container(
//                       height: 90,
//                       width: 350,
//                       decoration: BoxDecoration(color: Colors.grey),
//                     ),
//                     Row(
//                       children: [
//                         Container(
//                           height: 90,
//                           width: 170,
//                           color: Colors.cyan,
//                         ),
//                         Container(
//                           height: 90,
//                           width: 178,
//                           color: Colors.teal,
//                         ),
//                       ],
//                     )
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
