import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lindi_sticker_widget/lindi_controller.dart';
import 'package:lindi_sticker_widget/lindi_sticker_icon.dart';
import 'package:lindi_sticker_widget/lindi_sticker_widget.dart';
import 'package:photo_college/helpher/fonts.dart';
import 'package:photo_college/main.dart';
import 'package:photo_college/screen/import.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:text_editor/text_editor.dart';

import '../provider/imageprovider model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await checkFonts();
  runApp(MyApp());
}

checkFonts() {}

class TextScreen extends StatefulWidget {
  const TextScreen({super.key});

  @override
  State<TextScreen> createState() => _TextScreenState();
}

class _TextScreenState extends State<TextScreen> {
  int? selectedindex;
  late ImageProviderModel imageProvider;
  late LindiController controller;
  ScreenshotController screenshotController = ScreenshotController();
  bool showEditor = false;
  double horizontalSplitRatio = 0.5;
  double verticalSplitRatio = 0.5;
  double horizontalSplitRatio1 = 0.5;
  double verticalSplitRatio1 = 0.5;

  final double _minRatio = 0.1;
  final double _maxRatio = 0.9;
  final double minRatio1 = 0.1;
  final double maxRatio1 = 0.9;

  final double dividerThickness = 10.0;
  final double cornerHandleSize = 24.0;
  final double dividerThickness1 = 10.0;
  final double cornerHandleSize1 = 24.0;
  final double dividerThickness2 = 10.0;
  final double cornerHandleSize2 = 24.0;

  @override
  void initState() {
    super.initState();
    imageProvider = Provider.of<ImageProviderModel>(context, listen: false);
    controller = LindiController(borderColor: Colors.white, icons: [
      LindiStickerIcon(
          icon: Icons.done,
          alignment: Alignment.topRight,
          iconColor: Colors.green,
          onTap: () {
            controller.selectedWidget?.done();
          }),
      LindiStickerIcon(
          icon: Icons.lock_open,
          lockedIcon: Icons.lock,
          alignment: Alignment.topCenter,
          iconColor: Colors.green,
          type: IconType.lock,
          onTap: () {
            controller.selectedWidget?.lock();
          }),
      LindiStickerIcon(
          icon: Icons.close,
          alignment: Alignment.topLeft,
          iconColor: Colors.green,
          onTap: () {
            controller.selectedWidget?.delete();
          }),
      LindiStickerIcon(
          icon: Icons.flip,
          alignment: Alignment.bottomLeft,
          onTap: () {
            controller.selectedWidget?.flip();
          }),
      LindiStickerIcon(
          icon: Icons.crop_free,
          alignment: Alignment.bottomRight,
          iconColor: Colors.green,
          type: IconType.resize),
    ]);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _captureAndNavigate() async {
    try {
      await Future.delayed(const Duration(milliseconds: 100));
      Uint8List? bytes = await screenshotController.capture(
        pixelRatio: 2.0,
        delay: const Duration(milliseconds: 200),
      );

      if (bytes != null && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => Import(capturedBytes: bytes),
          ),
        );
      }
    } catch (e) {
      debugPrint("Error capturing screenshot: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to capture screenshot")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SafeArea(
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.cyan,
              leading: Padding(
                padding: EdgeInsets.all(8.0),
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.09,
                  width: MediaQuery.of(context).size.width * 0.035,
                  decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(25)),
                  child: CloseButton(
                    color: Colors.white,
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ),
              ),
              title: const Text(
                "Text Screen",
                style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w500,
                    color: Colors.white),
              ),
              centerTitle: true,
              actions: [
                Padding(
                  padding: EdgeInsets.only(right: 10),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.green,
                    child: IconButton(
                      onPressed: _captureAndNavigate,
                      icon: const Icon(
                        Icons.check,
                        size: 19,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            body: GestureDetector(
              onTap: () {
                setState(() {
                  showEditor = true;
                });
              },
              child: Center(
                child: Padding(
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
                        int horizontalFlex3 = math.max(
                            1, ((1.0 - verticalSplitRatio1) * 100).round());

                        double horizontalDividerY =
                            availableHeight * verticalSplitRatio1;

                        return Screenshot(
                          controller: screenshotController,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              LindiStickerWidget(
                                controller: controller,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: horizontalFlex2,
                                      child: GestureDetector(
                                        onTap: () {
                                          imageProvider.pickImage("square");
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
                                          child: InteractiveViewer(
                                            boundaryMargin:
                                                EdgeInsets.all(double.infinity),
                                            minScale: 0.5,
                                            maxScale: 4.0,
                                            child: Consumer<ImageProviderModel>(
                                              builder: (context, imageProvider,
                                                  child) {
                                                return imageProvider
                                                            .squareImage !=
                                                        null
                                                    ? Image.file(
                                                        imageProvider
                                                            .squareImage!,
                                                        fit: BoxFit.cover,
                                                      )
                                                    : const Center(
                                                        child: Text(""));
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: horizontalFlex3,
                                      child: GestureDetector(
                                        onTap: () {
                                          imageProvider.pickImage("heart");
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
                                          child: InteractiveViewer(
                                            boundaryMargin:
                                                EdgeInsets.all(double.infinity),
                                            minScale: 0.5,
                                            maxScale: 4.0,
                                            child: Consumer<ImageProviderModel>(
                                              builder: (context, imageProvider,
                                                  child) {
                                                return imageProvider
                                                            .heartImage !=
                                                        null
                                                    ? Image.file(
                                                        imageProvider
                                                            .heartImage!,
                                                        fit: BoxFit.cover,
                                                      )
                                                    : const Center(
                                                        child: Text(""));
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                left: 0,
                                right: 0,
                                top: horizontalDividerY -
                                    (dividerThickness1 / 2),
                                height: dividerThickness1,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.translucent,
                                  onVerticalDragUpdate: (details) {
                                    setState(() {
                                      final RenderBox box = context
                                          .findRenderObject() as RenderBox;
                                      final Offset localOffset =
                                          box.globalToLocal(
                                              details.globalPosition);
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
                                      child: Container(
                                          height: 1.5, color: Colors.black54),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            bottomNavigationBar: Container(
              height: MediaQuery.of(context).size.height * 0.07,
              width: double.infinity,
              color: Colors.grey,
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      onPressed: () {
                        setState(() {
                          showEditor = true;
                          if (kDebugMode) {
                            print(Font().list1());
                          }
                        });
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.green,
                            child: Icon(
                              Icons.add,
                              size: 23,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 5),
                          Text(
                            "Add Text",
                            style: TextStyle(
                                fontSize: 19,
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (showEditor)
          Positioned.fill(
            child: Scaffold(
              backgroundColor: Colors.black87,
              body: SafeArea(
                child: Padding(
                    padding: const EdgeInsets.only(top: 10.0),
                    child: TextEditor(
                      fonts: Font().list1(),
                      maxFontSize: 70,
                      minFontSize: 20,
                      textStyle: const TextStyle(color: Colors.white),
                      paletteColors: [
                        Colors.black,
                        Colors.white,
                        Colors.red,
                        Colors.green,
                        Colors.blue,
                        Colors.yellow,
                        Colors.purple,
                      ],
                      onEditCompleted: (style, align, text) {
                        setState(() {
                          showEditor = false;
                          if (text.isNotEmpty) {
                            controller.add(
                              Text(
                                text,
                                style: style,
                                textAlign: align,
                              ),
                            );
                          }
                        });
                      },
                    )),
              ),
            ),
          ),
      ],
    );
  }
}
