import 'package:flutter/material.dart';
import 'package:photo_college/provider/imageprovider%20model.dart';
import 'package:photo_college/screen/collage_screen.dart';
import 'package:provider/provider.dart';
import 'package:resizable_widget/resizable_widget.dart';

class Screen extends StatefulWidget {
  const Screen({super.key});

  @override
  State<Screen> createState() => _ScreenState();
}

class _ScreenState extends State<Screen> {
  late ImageProviderModel imageprovider;
  bool isSelected = false;
  bool hasImage = true;
  double topLeftWidth = 100, topLeftHeight = 100;
  double bottomLeftWidth = 100, bottomLeftHeight = 100;
  String selectedContainer = '';
  @override
  void initState() {
    super.initState();
    imageprovider = Provider.of<ImageProviderModel>(context, listen: false);
  }

  Widget _buildResizableContainer({
    required String imageType,
    required int index,
    required Color defaultColor,
    required Widget child,
  }) {
    return GestureDetector(
      onTap: () {
        imageprovider.pickImage(imageType);
        setState(() {});
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.black,
            width: 2.0,
          ),
          color: defaultColor,
        ),
        child: child,
      ),
    );
  }

  Widget _buildImageContainer(String imageType, int index) {
    return _buildResizableContainer(
      imageType: imageType,
      index: index,
      defaultColor: Colors.blue,
      child: InteractiveViewer(
        child: Consumer<ImageProviderModel>(
          builder: (context, imageProvider, child) {
            ImageProviderModel provider =
                Provider.of<ImageProviderModel>(context);
            dynamic image;

            switch (imageType) {
              case "square":
                image = provider.squareImage;
                break;
              case "image":
                image = provider.image;
                break;
              case "hexagon":
                image = provider.hexagonImage;
                break;
              case "circle":
                image = provider.circleImage;
                break;
              case "rectangle":
                image = provider.rectangleImage;
                break;
              case "triangle":
                image = provider.triangleImage;
                break;
              case "currentimage":
                image = provider.currentImage;
                break;
            }

            return image != null
                ? Image.file(image, fit: BoxFit.cover)
                : const Center(child: Text(""));
          },
        ),
      ),
    );
  }

  Widget buildSeparatorWidget(bool isHorizontal) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Container(
          width: isHorizontal ? 40 : 6,
          height: isHorizontal ? 6 : 40,
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.7),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey,
      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: const Text(
          "Resizable Widget",
          style: TextStyle(fontSize: 23, color: Colors.white),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close, size: 23, color: Colors.white),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 15),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.red,
              child: IconButton(
                  onPressed: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => CollageScreen()));
                  },
                  icon: Icon(
                    Icons.add,
                    size: 23,
                    color: Colors.white,
                  )),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(23.0),
              child: Container(
                height: 300,
                width: 350,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  border: Border.all(color: Colors.black12, width: 1),
                ),
                child: ResizableWidget(
                  isHorizontalSeparator: false,
                  isDisabledSmartHide: true,
                  percentages: [0.5, 0.5],
                  separatorSize: hasImage ? 6 : 0,
                  onSeparatorTap: () {},
                  children: [
                    // Left Column
                    ResizableWidget(
                      isHorizontalSeparator: false,
                      isDisabledSmartHide: true,
                      percentages: [0.5, 0.5],
                      separatorSize: hasImage ? 6 : 0,
                      onSeparatorTap: () {},
                      children: [
                        // Top-left square
                        ResizableWidget(
                          isHorizontalSeparator: true,
                          isDisabledSmartHide: true,
                          percentages: [0.5, 0.5],
                          separatorSize: hasImage ? 6 : 0,
                          onSeparatorTap: () {},
                          children: [
                            _buildImageContainer("square", 0),
                            // Bottom-left (purple container)
                            ResizableWidget(
                              isHorizontalSeparator: true,
                              isDisabledSmartHide: true,
                              percentages: [0.5, 0.5],
                              separatorSize: 10,
                              onSeparatorTap: () {},
                              children: [
                                _buildImageContainer("image", 1),
                                _buildImageContainer("hexagon", 2),
                              ],
                            ),
                          ],
                        ),
                        // Right-bottom green square
                        _buildImageContainer("circle", 3),
                      ],
                    ),
                    // Right Column
                    ResizableWidget(
                      isHorizontalSeparator: true,
                      isDisabledSmartHide: true,
                      percentages: [0.5, 0.5],
                      separatorSize: hasImage ? 6 : 0,
                      onSeparatorTap: () {},
                      children: [
                        _buildImageContainer("rectangle", 4),
                        // Bottom-right orange container
                        ResizableWidget(
                          isHorizontalSeparator: false,
                          isDisabledSmartHide: true,
                          percentages: [0.5, 0.5],
                          separatorSize: hasImage ? 6 : 0,
                          onSeparatorTap: () {},
                          children: [
                            _buildImageContainer("triangle", 5),
                            _buildImageContainer("currentimage", 6),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 20,
            ),
            Padding(
              padding: EdgeInsets.all(12.0),
              child: Container(
                height: 400,
                width: MediaQuery.of(context).size.width * 0.9,
                decoration: BoxDecoration(color: Colors.green),
                child: Column(
                  children: [
                    Row(
                      children: [
                        buildResizableContainer(
                          Colors.white,
                          topLeftWidth,
                          topLeftHeight,
                          (dx, dy) {
                            setState(() {
                              topLeftWidth += dx;
                              topLeftHeight += dy;
                            });
                          },
                          selectedContainer == 'topLeft',
                          () => setState(() => selectedContainer = 'topLeft'),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        buildResizableContainer(
                          Colors.yellow,
                          bottomLeftWidth,
                          bottomLeftHeight,
                          (dx, dy) {
                            setState(() {
                              bottomLeftWidth += dx;
                              bottomLeftHeight += dy;
                            });
                          },
                          selectedContainer == 'bottomLeft',
                          () =>
                              setState(() => selectedContainer = 'bottomLeft'),
                        ),
                      ],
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

  Widget buildResizableContainer(
    Color color,
    double width,
    double height,
    Function(double, double) onResize,
    bool isSelected,
    VoidCallback onSelect,
  ) {
    return GestureDetector(
      onTap: onSelect, // Select the container when tapped
      onPanUpdate: (details) {
        if (isSelected) {
          onResize(details.delta.dx, details.delta.dy);
        }
        setState(() {});
      },
      child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(
                color: isSelected ? Colors.blue : Colors.black, width: 2),
          ),
          child: Image.asset("assets/images/tiger.png")),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:photo_college/provider/imageprovider%20model.dart';
// import 'package:provider/provider.dart';
// import 'package:resizable_widget/resizable_widget.dart';
//
// class Screen extends StatefulWidget {
//   const Screen({super.key});
//
//   @override
//   State<Screen> createState() => _ScreenState();
// }
//
// class _ScreenState extends State<Screen> {
//   late ImageProviderModel imageprovider;
//   int? selectedindex;
//   @override
//   void initState() {
//     imageprovider = Provider.of<ImageProviderModel>(context, listen: false);
//     super.initState();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         backgroundColor: Colors.orange,
//         title: Text(
//           "Resizable Widget",
//           style: TextStyle(fontSize: 23, color: Colors.white),
//         ),
//         centerTitle: true,
//         leading: IconButton(
//             onPressed: () {
//               Navigator.pop(context);
//             },
//             icon: Icon(
//               Icons.close,
//               size: 23,
//               color: Colors.white,
//             )),
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             SizedBox(
//               height: 20,
//             ),
//             Padding(
//               padding: EdgeInsets.all(23.0),
//               child: Container(
//                 height: 300,
//                 width: 350,
//                 color: Colors.blue,
//                 child: Column(
//                   children: [
//                     Expanded(
//                         child: ResizableWidget(
//                             isHorizontalSeparator: false,
//                             isDisabledSmartHide: true,
//                             percentages: [0.5, 0.5],
//                             separatorSize: 5,
//                             separatorColor: Colors.white,
//                             onResized: (infoList) => print(infoList
//                                 .map((x) =>
//                                     '(${x.size * 0.1}, ${x.percentage}%)')
//                                 .join(", ")),
//                             children: [
//                               Container(
//                                 height: 50,
//                                 color: Colors.grey,
//                                 child: ResizableWidget(
//                                   isHorizontalSeparator: false,
//                                   isDisabledSmartHide: true,
//                                   percentages: [0.5, 0.5],
//                                   separatorSize: 5,
//                                   separatorColor: Colors.white,
//                                   onResized: (infoList) => print(infoList
//                                       .map((x) =>
//                                           '(${x.size * 0.1}, ${x.percentage}%)')
//                                       .join(", ")),
//                                   children: [
//                                     Container(
//                                       height: 100,
//                                       color: Colors.green,
//                                       child: ResizableWidget(
//                                         isHorizontalSeparator: true,
//                                         isDisabledSmartHide: true,
//                                         percentages: [0.5, 0.5],
//                                         separatorSize: 5,
//                                         separatorColor: Colors.white,
//                                         onResized: (infoList) => print(infoList
//                                             .map((x) =>
//                                                 '(${x.size * 0.1}, ${x.percentage}%)')
//                                             .join(", ")),
//                                         children: [
//                                           GestureDetector(
//                                             onTap: () {
//                                               imageprovider.pickImage("square");
//                                               setState(() {
//                                                 selectedindex = 0;
//                                               });
//                                             },
//                                             child: Container(
//                                               height: 100,
//                                               decoration: BoxDecoration(
//                                                 border: Border.all(
//                                                     color: selectedindex == 0
//                                                         ? Colors.green
//                                                         : Colors.transparent,
//                                                     width: 1.0),
//                                                 color: Colors.blue,
//                                               ),
//                                               child: InteractiveViewer(
//                                                 child: Consumer<
//                                                     ImageProviderModel>(
//                                                   builder: (context,
//                                                       imageProvider, child) {
//                                                     return imageProvider
//                                                                 .squareImage !=
//                                                             null
//                                                         ? Image.file(
//                                                             imageProvider
//                                                                 .squareImage!,
//                                                             fit: BoxFit.contain,
//                                                           )
//                                                         : const Center(
//                                                             child: Text(""));
//                                                   },
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                           Container(
//                                               height: 130,
//                                               width: double.infinity,
//                                               color: Colors.purple,
//                                               child: ResizableWidget(
//                                                 isHorizontalSeparator: true,
//                                                 isDisabledSmartHide: true,
//                                                 percentages: [0.5, 0.5],
//                                                 separatorSize: 5,
//                                                 separatorColor: Colors.white,
//                                                 onResized: (infoList) => print(
//                                                     infoList
//                                                         .map((x) =>
//                                                             '(${x.size * 0.1}, ${x.percentage}%)')
//                                                         .join(", ")),
//                                                 children: [
//                                                   GestureDetector(
//                                                     onTap: () {
//                                                       imageprovider
//                                                           .pickImage("image");
//                                                       setState(() {
//                                                         selectedindex = 1;
//                                                       });
//                                                     },
//                                                     child: Container(
//                                                       height: 100,
//                                                       width: double.infinity,
//                                                       decoration: BoxDecoration(
//                                                         color: Colors.grey,
//                                                         border: Border.all(
//                                                             color: selectedindex ==
//                                                                     1
//                                                                 ? Colors.green
//                                                                 : Colors
//                                                                     .transparent,
//                                                             width: 1.0),
//                                                       ),
//                                                       child: InteractiveViewer(
//                                                         child: Consumer<
//                                                             ImageProviderModel>(
//                                                           builder: (context,
//                                                               imageProvider,
//                                                               child) {
//                                                             return imageProvider
//                                                                         .image !=
//                                                                     null
//                                                                 ? Image.file(
//                                                                     imageProvider
//                                                                         .image!,
//                                                                     fit: BoxFit
//                                                                         .cover,
//                                                                   )
//                                                                 : const Center(
//                                                                     child: Text(
//                                                                         ""));
//                                                           },
//                                                         ),
//                                                       ),
//                                                     ),
//                                                   ),
//                                                   GestureDetector(
//                                                     onTap: () {
//                                                       imageprovider
//                                                           .pickImage("hexagon");
//                                                       setState(() {
//                                                         selectedindex = 2;
//                                                       });
//                                                     },
//                                                     child: Container(
//                                                       height: 100,
//                                                       decoration: BoxDecoration(
//                                                         border: Border.all(
//                                                             color: selectedindex ==
//                                                                     2
//                                                                 ? Colors.green
//                                                                 : Colors
//                                                                     .transparent,
//                                                             width: 1.0),
//                                                         color: Colors
//                                                             .lightBlueAccent,
//                                                       ),
//                                                       child: InteractiveViewer(
//                                                         child: Consumer<
//                                                             ImageProviderModel>(
//                                                           builder: (context,
//                                                               imageProvider,
//                                                               child) {
//                                                             return imageProvider
//                                                                         .hexagonImage !=
//                                                                     null
//                                                                 ? Image.file(
//                                                                     imageProvider
//                                                                         .hexagonImage!,
//                                                                     fit: BoxFit
//                                                                         .cover,
//                                                                   )
//                                                                 : const Center(
//                                                                     child: Text(
//                                                                         ""));
//                                                           },
//                                                         ),
//                                                       ),
//                                                     ),
//                                                   ),
//                                                 ],
//                                               )),
//                                         ],
//                                       ),
//                                     ),
//                                     GestureDetector(
//                                       onTap: () {
//                                         imageprovider.pickImage("circle");
//                                         setState(() {
//                                           selectedindex = 3;
//                                         });
//                                       },
//                                       child: Container(
//                                         height: 120,
//                                         width: 150,
//                                         decoration: BoxDecoration(
//                                           border: Border.all(
//                                               color: selectedindex == 3
//                                                   ? Colors.green
//                                                   : Colors.transparent,
//                                               width: 1.0),
//                                           color: Colors.green,
//                                         ),
//                                         child: InteractiveViewer(
//                                           child: Consumer<ImageProviderModel>(
//                                             builder: (context, imageProvider,
//                                                 child) {
//                                               return imageProvider
//                                                           .circleImage !=
//                                                       null
//                                                   ? Image.file(
//                                                       imageProvider
//                                                           .circleImage!,
//                                                       fit: BoxFit.cover,
//                                                     )
//                                                   : const Center(
//                                                       child: Text(""));
//                                             },
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               Container(
//                                 height: 50,
//                                 color: Colors.pink,
//                                 child: ResizableWidget(
//                                   isHorizontalSeparator: true,
//                                   isDisabledSmartHide: true,
//                                   percentages: [0.5, 0.5],
//                                   separatorSize: 5,
//                                   separatorColor: Colors.white,
//                                   onResized: (infoList) => print(infoList
//                                       .map((x) =>
//                                           '(${x.size * 0.1}, ${x.percentage}%)')
//                                       .join(", ")),
//                                   children: [
//                                     GestureDetector(
//                                       onTap: () {
//                                         imageprovider.pickImage("rectangle");
//                                         setState(() {
//                                           selectedindex = 4;
//                                         });
//                                       },
//                                       child: Container(
//                                         height: 200,
//                                         decoration: BoxDecoration(
//                                           color: Colors.greenAccent,
//                                           border: Border.all(
//                                               color: selectedindex == 4
//                                                   ? Colors.green
//                                                   : Colors.transparent,
//                                               width: 1.0),
//                                         ),
//                                         child: InteractiveViewer(
//                                           child: Consumer<ImageProviderModel>(
//                                             builder: (context, imageProvider,
//                                                 child) {
//                                               return imageProvider
//                                                           .rectangleImage !=
//                                                       null
//                                                   ? Image.file(
//                                                       imageProvider
//                                                           .rectangleImage!,
//                                                       fit: BoxFit.cover,
//                                                     )
//                                                   : const Center(
//                                                       child: Text(""));
//                                             },
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                     Container(
//                                       height: 100,
//                                       color: Colors.deepOrange,
//                                       child: ResizableWidget(
//                                         isHorizontalSeparator: false,
//                                         isDisabledSmartHide: true,
//                                         percentages: [0.5, 0.5],
//                                         separatorSize: 5,
//                                         separatorColor: Colors.blue,
//                                         onResized: (infoList) => print(infoList
//                                             .map((x) =>
//                                                 '(${x.size * 0.1}, ${x.percentage}%)')
//                                             .join(", ")),
//                                         children: [
//                                           GestureDetector(
//                                             onTap: () {
//                                               imageprovider
//                                                   .pickImage("triangle");
//                                               setState(() {
//                                                 selectedindex = 5;
//                                               });
//                                             },
//                                             child: Container(
//                                               height: 40,
//                                               decoration: BoxDecoration(
//                                                 color: Colors.orange,
//                                                 border: Border.all(
//                                                     color: selectedindex == 5
//                                                         ? Colors.green
//                                                         : Colors.transparent,
//                                                     width: 1.0),
//                                               ),
//                                               child: InteractiveViewer(
//                                                 child: Consumer<
//                                                     ImageProviderModel>(
//                                                   builder: (context,
//                                                       imageProvider, child) {
//                                                     return imageProvider
//                                                                 .triangleImage !=
//                                                             null
//                                                         ? Image.file(
//                                                             imageProvider
//                                                                 .triangleImage!,
//                                                             fit: BoxFit.cover,
//                                                           )
//                                                         : const Center(
//                                                             child: Text(""));
//                                                   },
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                           GestureDetector(
//                                             onTap: () {
//                                               imageprovider
//                                                   .pickImage("currentimage");
//
//                                               setState(() {
//                                                 selectedindex = 6;
//                                               });
//                                             },
//                                             child: Container(
//                                               height: 40,
//                                               decoration: BoxDecoration(
//                                                 color: Colors.purpleAccent,
//                                                 border: Border.all(
//                                                     color: selectedindex == 6
//                                                         ? Colors.green
//                                                         : Colors.transparent,
//                                                     width: 1.0),
//                                               ),
//                                               child: InteractiveViewer(
//                                                 child: Consumer<
//                                                     ImageProviderModel>(
//                                                   builder: (context,
//                                                       imageProvider, child) {
//                                                     return imageProvider
//                                                                 .currentImage !=
//                                                             null
//                                                         ? Image.file(
//                                                             imageProvider
//                                                                 .currentImage!,
//                                                             fit: BoxFit.cover,
//                                                           )
//                                                         : const Center(
//                                                             child: Text(""));
//                                                   },
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ])),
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
