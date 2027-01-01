import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_college/screen/import.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';

class ImageProviderModel1 with ChangeNotifier {
  File? employee1;
  File? employee2;
  File? employee3;
  File? employee4;
  Uint8List? capturedImage;
  double? employee1AspectRatio;
  double? employee2AspectRatio;
  double? employee3AspectRatio;
  double? employee4AspectRatio;

  Future<void> pickImage(String key) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final file = File(pickedFile.path);
      try {
        final decodedImage = await decodeImageFromList(file.readAsBytesSync());
        final aspectRatio = decodedImage.width / decodedImage.height;

        switch (key) {
          case "employee1":
            employee1 = file;
            employee1AspectRatio = aspectRatio;
            break;
          case "employee2":
            employee2 = file;
            employee2AspectRatio = aspectRatio;
            break;
          case "employee3":
            employee3 = file;
            employee3AspectRatio = aspectRatio;
            break;
          case "employee4":
            employee4 = file;
            employee4AspectRatio = aspectRatio;
            break;
        }
        notifyListeners();
      } catch (e) {
        print("Error decoding image: $e");
      }
    }
  }

  void changeImage(Uint8List uint8list) {
    capturedImage = uint8list;
    notifyListeners();
  }
}

class LayoutScreen extends StatefulWidget {
  const LayoutScreen({super.key});

  @override
  State<LayoutScreen> createState() => _LayoutScreenState();
}

enum OptionType {
  size,
  border,
}

class _LayoutScreenState extends State<LayoutScreen> {
  int? selectedIndex;
  ScreenshotController screenshotController = ScreenshotController();

  double borderWidth = 0.0;
  double cornerRadius = 1.0;
  double scale = 1.0;
  OptionType? openOption;
  double previousScale = 1.0;
  final double maxBorderWidth = 20.0;
  final double maxCornerRadius = 50.0;
  int x = 1;
  int y = 1;
  List<double> containerHeights = [0.25, 0.25, 0.25, 0.25];
  bool isDragging = false;
  int? activeDividerIndex;

  bool _showRatioSelector = false;
  bool showSlider = false;

  Widget buildVerticalDivider1(BuildContext context, int dividerIndex) {
    return GestureDetector(
      onVerticalDragStart: (details) {
        setState(() {
          isDragging = true;
          activeDividerIndex = dividerIndex;
        });
      },
      onVerticalDragUpdate: (details) {
        final totalHeight = MediaQuery.of(context).size.height -
            (AppBar().preferredSize.height +
                130 +
                MediaQuery.of(context).padding.top +
                MediaQuery.of(context).padding.bottom);
        final double safeTotalHeight = totalHeight > 100 ? totalHeight : 300;

        setState(() {
          double deltaRatio = details.primaryDelta! / safeTotalHeight;
          double newHeight1 = containerHeights[dividerIndex] + deltaRatio;
          double newHeight2 = containerHeights[dividerIndex + 1] - deltaRatio;
          const minHeightRatio = 0.05;

          if (newHeight1 >= minHeightRatio && newHeight2 >= minHeightRatio) {
            double currentSum =
                containerHeights.asMap().entries.fold(0.0, (sum, entry) {
              if (entry.key == dividerIndex) return sum + newHeight1;
              if (entry.key == dividerIndex + 1) return sum + newHeight2;
              return sum + entry.value;
            });

            if ((currentSum - 1.0).abs() < 0.01) {
              containerHeights[dividerIndex] = newHeight1;
              containerHeights[dividerIndex + 1] = newHeight2;
            }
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
              ? Colors.green.withOpacity(0.5)
              : Colors.transparent,
        ),
      ),
    );
  }

  void _updateAspectRatio(int newX, int newY) {
    if (x == newX && y == newY) return; // avoid unnecessary rebuild
    setState(() {
      x = newX;
      y = newY;
      _showRatioSelector = true;
    });
  }

  @override
  void initState() {
    borderWidth = 0.0;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final imageProvider = Provider.of<ImageProviderModel1>(context);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey,
        title: const Text("Layout Screen",
            style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w500,
                color: Colors.white)),
        centerTitle: true,
        leading: Padding(
          padding: EdgeInsets.only(left: 15),
          child: CircleAvatar(
            radius: 20,
            backgroundColor: Colors.green,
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
            padding: EdgeInsets.only(right: 10),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.green,
              child: IconButton(
                  onPressed: () async {
                    Uint8List? bytes = await screenshotController.capture();
                    if (bytes != null && mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Import(capturedBytes: bytes),
                        ),
                      );
                    }
                  },
                  icon: Icon(
                    Icons.check,
                    size: 17,
                    color: Colors.white,
                  )),
            ),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: AspectRatio(
            aspectRatio: x / y,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(cornerRadius),
                color: Colors.purple,
              ),
              clipBehavior: Clip.antiAlias,
              child: Screenshot(
                controller: screenshotController,
                child: GestureDetector(
                  onScaleStart: (details) {
                    previousScale = scale;
                  },
                  onScaleUpdate: (details) {
                    setState(() {
                      scale = (previousScale * details.scale).clamp(1.0, 4.0);
                    });
                  },
                  child: Transform.scale(
                    scale: scale,
                    alignment: Alignment.center,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            buildImageContainer(
                                context, imageProvider, 0, 13, Colors.grey),
                            buildVerticalDivider1(context, 0),
                            buildImageContainer(context, imageProvider, 1, 14,
                                Colors.yellowAccent),
                            buildVerticalDivider1(context, 1),
                            buildImageContainer(context, imageProvider, 2, 15,
                                Colors.redAccent),
                            buildVerticalDivider1(context, 2),
                            buildImageContainer(context, imageProvider, 3, 16,
                                Colors.purpleAccent),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.grey,
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  height: 50,
                  color: Colors.green,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                  ),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 67),
                        child: TextButton.icon(
                          icon: const Icon(Icons.aspect_ratio,
                              color: Colors.white),
                          label: const Text("Size",
                              style: TextStyle(color: Colors.white)),
                          style: TextButton.styleFrom(
                            backgroundColor: openOption == OptionType.size
                                ? Colors.blueAccent
                                : Colors.grey[700],
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () {
                            setState(() {
                              if (openOption == OptionType.size) {
                                openOption = null; // Close if already open
                              } else {
                                openOption =
                                    OptionType.size; // Open size options
                              }
                            });
                          },
                        ),
                      ),
                      SizedBox(
                        width: 40,
                      ),
                      Container(
                        height: double.infinity,
                        width: 1.3,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 5),
                      Padding(
                        padding: const EdgeInsets.only(left: 30),
                        child: TextButton.icon(
                          icon:
                              const Icon(Icons.border_all, color: Colors.white),
                          label: const Text("Border",
                              style: TextStyle(color: Colors.white)),
                          style: TextButton.styleFrom(
                            backgroundColor: openOption == OptionType.border
                                ? Colors.blueAccent
                                : Colors.grey[700],
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () {
                            setState(() {
                              if (openOption == OptionType.border) {
                                openOption = null; // Close if already open
                              } else {
                                openOption =
                                    OptionType.border; // Open border options
                              }
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                if (openOption == OptionType.size)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Row(
                        children: [
                          _buildRatioButton("1:1", 1, 1),
                          _buildRatioButton("4:5", 4, 5),
                          _buildRatioButton("9:16", 9, 16),
                          _buildRatioButton("4:3", 4, 3),
                          _buildRatioButton("16:9", 16, 9),
                          _buildRatioButton("2:1", 2, 1),
                          _buildRatioButton("2:3", 2, 3),
                          _buildRatioButton("3:4", 3, 4),
                        ],
                      ),
                    ),
                  ),
                if (openOption == OptionType.border) buildborder(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRatioButton(String label, int ratioX, int ratioY) {
    bool isActive = x == ratioX && y == ratioY;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: isActive ? Colors.blueAccent : Colors.grey[700],
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () => _updateAspectRatio(ratioX, ratioY),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.white,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget buildborder() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Text("Border",
                style: TextStyle(fontSize: 22, color: Colors.white)),
          ),
          Slider(
            value: borderWidth,
            min: 0.0,
            max: 10.0,
            label: borderWidth.toStringAsFixed(1),
            onChanged: (value) {
              setState(() {
                borderWidth = value;
              });
            },
          ),
          const SizedBox(height: 20),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text("Corners",
                style: TextStyle(fontSize: 22, color: Colors.white)),
          ),
          Slider(
            value: cornerRadius,
            min: 1.0,
            max: 50.0,
            label: cornerRadius.toStringAsFixed(1),
            onChanged: (value) {
              setState(() {
                cornerRadius = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget buildImageContainer(BuildContext context,
      ImageProviderModel1 imageProvider, int index, int tapIndex, Color color) {
    final imageFile = [
      imageProvider.employee1,
      imageProvider.employee2,
      imageProvider.employee3,
      imageProvider.employee4,
    ][index];

    final imageKey = [
      "employee1",
      "employee2",
      "employee3",
      "employee4",
    ][index];

    return Expanded(
      flex: (containerHeights[index] * 100).round(),
      child: GestureDetector(
        onTap: () async {
          await Provider.of<ImageProviderModel1>(context, listen: false)
              .pickImage(imageKey);
          setState(() {
            selectedIndex = tapIndex;
          });
        },
        child: Container(
          width: 500,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(cornerRadius),
            border: Border.all(
              color: selectedIndex == tapIndex
                  ? Colors.greenAccent
                  : Colors.transparent,
              width: borderWidth,
            ),
          ),
          clipBehavior: Clip.hardEdge,
          child: InteractiveViewer(
            boundaryMargin: EdgeInsets.all(double.infinity),
            minScale: 0.5,
            maxScale: 4.0,
            child: imageFile != null
                ? Image.file(
                    imageFile,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Icon(Icons.error_outline,
                          color: Colors.redAccent, size: 30),
                    ),
                  )
                : const Center(
                    child: Text(""),
                  ),
          ),
        ),
      ),
    );
  }
}
