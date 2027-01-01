import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:photo_college/provider/imageprovider%20model.dart';
import 'package:photo_college/screen/collage_widget.dart';
import 'package:photo_college/widget/gesture_detector_widget.dart';
import 'package:photo_college/widget/layout_screen.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';

class Import extends StatefulWidget {
  final Uint8List? capturedBytes;

  Import({super.key, required this.capturedBytes});

  @override
  State<Import> createState() => _ImportState();
}

class _ImportState extends State<Import> {
  final GlobalKey _scaffoldKey = GlobalKey();
  late ImageProviderModel imageprovider;
  int? selectedIndex;
  List<double> containerHeights = [
    0.25,
    0.25,
    0.25,
    0.25
  ]; // Initial heights (sum to 1.0)
  bool isDragging = false;
  int? activeDividerIndex;
  final double dividerThickness2 = 10.0; // Thickness of the line dividers
  final double cornerHandleSize2 = 24.0;
  double horizontalSplitRatio2 = 0.5;
  final double minRatio2 = 0.1; // Min size ratio for a cell
  final double maxRatio2 = 0.9;
  double verticalSplitRatio =
      0.4; // Initial ratio for the horizontal divider (Top vs Bottom in first column)
  double horizontalSplitRatio =
      0.3; // Initial ratio for the vertical divider (Left column vs Right columns)

  // Define how the space *after* the first vertical split is divided (Yellow vs Brown)
  double secondVerticalSplitRatio = 0.5; // Yellow gets 50% of remaining height

  // Define how the space *after* the horizontal split is divided (Teal vs Green)
  double secondHorizontalSplitRatio = 0.4; // Teal gets 40% of remaining width
  final ScreenshotController _screenshotController = ScreenshotController();
  // To track which container is selected

  final double dividerThickness = 10.0; // Make dividers easier to grab
  final double minRatio = 0.1; // Minimum size ratio for any section
  final double maxRatio = 0.9; // Maximum size ratio for any section
  Uint8List? capturedBytes;
  @override
  void initState() {
    super.initState();
    imageprovider = Provider.of<ImageProviderModel>(context, listen: false);
    capturedBytes = widget.capturedBytes;
  }

  Future<void> _saveImage() async {
    try {
      // Capture the entire scaffold
      final RenderRepaintBoundary boundary = _scaffoldKey.currentContext!
          .findRenderObject() as RenderRepaintBoundary;
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List pngBytes = byteData!.buffer.asUint8List();

      // Save to gallery
      final result = await ImageGallerySaverPlus.saveImage(
        pngBytes,
        quality: 100,
        name: 'collage_${DateTime.now().millisecondsSinceEpoch}',
      );

      if (result['isSuccess']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image saved to gallery')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save image')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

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

  Widget buildContentContainer({
    required Color color,
    required int index,
    required VoidCallback onTap,
    required Rect position, // Use Rect for positioning
  }) {
    return Positioned.fromRect(
      rect: position,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: EdgeInsets.all(
              dividerThickness / 2), // Prevent overlap with dividers
          decoration: BoxDecoration(
            color: color,
            border: Border.all(
              color: selectedIndex == index
                  ? Colors.blueAccent
                  : Colors.transparent,
              width: 3.0, // Make selection border thicker
            ),
          ),
          // Add child content here if needed
          // child: Center(child: Text('Box $index')),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: _scaffoldKey,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.grey,
          leading: Padding(
            padding: EdgeInsets.only(left: 15),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.green,
              child: IconButton(
                  onPressed: () {},
                  icon: Icon(
                    Icons.close,
                    size: 18,
                    color: Colors.white,
                  )),
            ),
          ),
          title: Text(
            "Home Screen ",
            style: TextStyle(
                fontSize: 20,
                // fontWeight: FontWeight.w400,
                color: Colors.white70,
                fontFamily: "Poppins",
                fontWeight: FontWeight.w700),
          ),
          actions: [
            Padding(
              padding: EdgeInsets.only(right: 5),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.042,
                width: MediaQuery.of(context).size.height * 0.09,
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: TextButton(
                    onPressed: () async {
                      await _saveImage();
                    },
                    child: Text(
                      "Save",
                      style: TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(right: 14),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: Colors.green,
                child: IconButton(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => CollageWidget()));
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
          child: Consumer<ImageProviderModel1>(
              builder: (context, imageProvider, child) {
            return Stack(
              children: [
                Screenshot(
                  controller: _screenshotController,
                  child: Padding(
                    padding: EdgeInsets.only(left: 30, right: 30),
                    child: Center(
                      child: GestureDetectorWidget(
                        child: capturedBytes != null
                            ? Image.memory(capturedBytes!)
                            : Text(""), // Or a fallback widget
                      ),
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
        bottomNavigationBar: Container(
          padding: EdgeInsets.all(5),
          width: double.infinity,
          height: MediaQuery.of(context).size.height * 0.15,
          color: Colors.black,
          child: SafeArea(
            child: Column(
              children: [
                SizedBox(
                  height: 9,
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _bottombarItem(Icons.local_play_outlined, "Layout",
                          onPress: () {
                        Navigator.of(context).pushNamed('/layout');
                      }),
                      _bottombarItem(Icons.grid_on_sharp, "Background",
                          onPress: () {
                        Navigator.of(context).pushNamed('/bg');
                      }),
                      _bottombarItem(Icons.text_fields_rounded, "Text",
                          onPress: () {
                        Navigator.of(context).pushNamed('/text');
                      }),
                      _bottombarItem(Icons.sticky_note_2, "Sticker",
                          onPress: () {
                        Navigator.of(context).pushNamed('/sticker');
                      }),
                      _bottombarItem(Icons.add, "Doodle", onPress: () {
                        Navigator.of(context).pushNamed('/doodle');
                      }),
                      _bottombarItem(Icons.texture, "Texture", onPress: () {
                        Navigator.of(context).pushNamed('/texture');
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bottombarItem(IconData icon, String title,
      {required Function() onPress}) {
    return InkWell(
      onTap: onPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: Colors.white,
            ),
            const SizedBox(height: 3),
            Text(
              title,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Colors.white),
            )
          ],
        ),
      ),
    );
  }
}
