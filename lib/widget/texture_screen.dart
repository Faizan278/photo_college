import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:photo_college/provider/imageprovider%20model.dart';
import 'package:photo_college/screen/import.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';

enum TextureListMode { state, animation }

class TextureScreen extends StatefulWidget {
  const TextureScreen({super.key});

  @override
  State<TextureScreen> createState() => _TextureScreenState();
}

class _TextureScreenState extends State<TextureScreen> {
  late ImageProviderModel imageProvider;
  ScreenshotController screenshotController = ScreenshotController();
  int? selectedindex;
  double horizontalSplitRatio = 0.5;
  double verticalSplitRatio = 0.5;
  TextureListMode _currentTextureMode = TextureListMode.state;
  String? _selectedTexturePath;
  double _opacity = 0.0;

  final double _minRatio = 0.1;
  final double _maxRatio = 0.9;
  final double _dividerThickness = 10.0;
  final double _cornerHandleSize = 24.0;

  final List<String> images = [
    "assets/images/t1.png",
    "assets/images/t2.png",
    "assets/images/t3.png",
    "assets/images/t4.png",
    "assets/images/t5.png",
    "assets/images/t11.png",
    "assets/images/t12.png",
    "assets/images/t13.png",
    "assets/images/t14.png",
    "assets/images/t15.png",
    "assets/images/t16.png",
    "assets/images/t17.png",
    "assets/images/t18.png",
    "assets/images/t19.png",
    "assets/images/t20.png",
  ];

  final List<String> images2 = [
    "assets/images/t6.png",
    "assets/images/t7.png",
    "assets/images/t8.png",
    "assets/images/t9.png",
    "assets/images/t10.png",
    "assets/images/t21.png",
    "assets/images/t22.png",
    "assets/images/t23.png",
    "assets/images/t24.png",
    "assets/images/t25.png",
    "assets/images/t26.png",
    "assets/images/t28.png",
    "assets/images/t29.png",
    "assets/images/t30.png",
  ];

  Future<void> _captureAndNavigate() async {
    try {
      // First capture the main content without the background texture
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
      } else {
        throw Exception("Failed to capture screenshot - bytes are null");
      }
    } catch (e) {
      debugPrint("Error capturing screenshot: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${e.toString()}")),
        );
      }
    }
  }

  @override
  void initState() {
    _opacity = 0.0;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    imageProvider = Provider.of<ImageProviderModel>(context, listen: true);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.grey,
        title: const Text(
          "Texture Screen",
          style: TextStyle(fontSize: 23, color: Colors.white),
        ),
        centerTitle: true,
        leading: Padding(
          padding: EdgeInsets.only(left: 15),
          child: CircleAvatar(
            radius: 20,
            backgroundColor: Colors.green,
            child: CloseButton(
              onPressed: () {
                Navigator.pop(context);
              },
              color: Colors.white,
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.green,
              child: IconButton(
                onPressed: _captureAndNavigate,
                icon: const Icon(
                  Icons.check,
                  size: 17,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background texture (now behind everything)
          if (_selectedTexturePath != null)
            Opacity(
              opacity: _opacity,
              child: Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(_selectedTexturePath!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

          // Main content area
          Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: AspectRatio(
                aspectRatio: 1.0,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black54),
                  ),
                  child: Screenshot(
                    controller: screenshotController,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        double width = constraints.maxWidth;
                        double height = constraints.maxHeight;

                        double verticalDividerX = width * horizontalSplitRatio;
                        double horizontalDividerY = height * verticalSplitRatio;

                        int horizontalFlex1 =
                            math.max(1, (horizontalSplitRatio * 100).round());
                        int horizontalFlex2 = math.max(
                            1, ((1.0 - horizontalSplitRatio) * 100).round());
                        int verticalFlex1 =
                            math.max(1, (verticalSplitRatio * 100).round());
                        int verticalFlex2 = math.max(
                            1, ((1.0 - verticalSplitRatio) * 100).round());

                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Column(
                              children: [
                                Expanded(
                                  flex: verticalFlex1,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: horizontalFlex1,
                                        child: GestureDetector(
                                          onTap: () {
                                            imageProvider.pickImage("app13");
                                            setState(() {
                                              selectedindex = 33;
                                            });
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: selectedindex == 33
                                                    ? Colors.green
                                                    : Colors.transparent,
                                                width: 4.0,
                                              ),
                                              color:
                                                  Colors.blue.withOpacity(0.7),
                                            ),
                                            child: InteractiveViewer(
                                              boundaryMargin: EdgeInsets.all(
                                                  double.infinity),
                                              minScale: 0.5,
                                              maxScale: 4.0,
                                              child:
                                                  Consumer<ImageProviderModel>(
                                                builder:
                                                    (context, provider, child) {
                                                  return provider.app13 != null
                                                      ? Image.file(
                                                          provider.app13!,
                                                          fit: BoxFit.cover,
                                                        )
                                                      : const Center(
                                                          child: Text(""),
                                                        );
                                                },
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: horizontalFlex2,
                                        child: GestureDetector(
                                          onTap: () {
                                            imageProvider.pickImage("triangle");
                                            setState(() {
                                              selectedindex = 1;
                                            });
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: selectedindex == 1
                                                    ? Colors.green
                                                    : Colors.transparent,
                                                width: 4.0,
                                              ),
                                              color: Colors.purple
                                                  .withOpacity(0.7),
                                            ),
                                            child: InteractiveViewer(
                                              boundaryMargin: EdgeInsets.all(
                                                  double.infinity),
                                              minScale: 0.5,
                                              maxScale: 4.0,
                                              child:
                                                  Consumer<ImageProviderModel>(
                                                builder:
                                                    (context, provider, child) {
                                                  return provider
                                                              .triangleImage !=
                                                          null
                                                      ? Image.file(
                                                          provider
                                                              .triangleImage!,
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
                                Expanded(
                                  flex: verticalFlex2,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: horizontalFlex1,
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              selectedindex = 2;
                                              imageProvider.pickImage("circle");
                                            });
                                          },
                                          child: Container(
                                            height: 180,
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: selectedindex == 2
                                                    ? Colors.green
                                                    : Colors.transparent,
                                                width: 4.0,
                                              ),
                                              color:
                                                  Colors.brown.withOpacity(0.7),
                                            ),
                                            child: InteractiveViewer(
                                              boundaryMargin: EdgeInsets.all(
                                                  double.infinity),
                                              minScale: 0.5,
                                              maxScale: 4.0,
                                              child:
                                                  Consumer<ImageProviderModel>(
                                                builder:
                                                    (context, provider, child) {
                                                  return provider.circleImage !=
                                                          null
                                                      ? Image.file(
                                                          provider.circleImage!,
                                                          fit: BoxFit.cover,
                                                        )
                                                      : const Center(
                                                          child: Text(""),
                                                        );
                                                },
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: horizontalFlex2,
                                        child: GestureDetector(
                                          onTap: () {
                                            imageProvider.pickImage("shape");
                                            setState(() {
                                              selectedindex = 3;
                                            });
                                          },
                                          child: Container(
                                            height: 180,
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: selectedindex == 3
                                                    ? Colors.green
                                                    : Colors.transparent,
                                                width: 2.0,
                                              ),
                                              color: Colors.yellow
                                                  .withOpacity(0.7),
                                            ),
                                            child: InteractiveViewer(
                                              boundaryMargin: EdgeInsets.all(
                                                  double.infinity),
                                              minScale: 0.5,
                                              maxScale: 4.0,
                                              child:
                                                  Consumer<ImageProviderModel>(
                                                builder:
                                                    (context, provider, child) {
                                                  return provider.shape != null
                                                      ? Image.file(
                                                          provider.shape!,
                                                          fit: BoxFit.cover,
                                                        )
                                                      : const Center(
                                                          child: Text(""),
                                                        );
                                                },
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            // Draggable dividers
                            Positioned(
                              left: verticalDividerX - (_dividerThickness / 2),
                              top: 0,
                              bottom: 0,
                              width: _dividerThickness,
                              child: GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onHorizontalDragUpdate: (details) {
                                  setState(() {
                                    final RenderBox box =
                                        context.findRenderObject() as RenderBox;
                                    final Offset localOffset = box
                                        .globalToLocal(details.globalPosition);
                                    double newRatio = localOffset.dx / width;
                                    horizontalSplitRatio =
                                        newRatio.clamp(_minRatio, _maxRatio);
                                  });
                                },
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.resizeLeftRight,
                                ),
                              ),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              top: horizontalDividerY - (_dividerThickness / 2),
                              height: _dividerThickness,
                              child: GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onVerticalDragUpdate: (details) {
                                  setState(() {
                                    final RenderBox box =
                                        context.findRenderObject() as RenderBox;
                                    final Offset localOffset = box
                                        .globalToLocal(details.globalPosition);
                                    double newRatio = localOffset.dy / height;
                                    verticalSplitRatio =
                                        newRatio.clamp(_minRatio, _maxRatio);
                                  });
                                },
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.resizeUpDown,
                                ),
                              ),
                            ),
                            Positioned(
                              left: verticalDividerX - (_cornerHandleSize / 2),
                              top: horizontalDividerY - (_cornerHandleSize / 2),
                              width: _cornerHandleSize,
                              height: _cornerHandleSize,
                              child: GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onPanUpdate: (details) {
                                  setState(() {
                                    final RenderBox box =
                                        context.findRenderObject() as RenderBox;
                                    final Offset localPos = box
                                        .globalToLocal(details.globalPosition);
                                    double newHorizontalRatio =
                                        localPos.dx / width;
                                    double newVerticalRatio =
                                        localPos.dy / height;
                                    horizontalSplitRatio = newHorizontalRatio
                                        .clamp(_minRatio, _maxRatio);
                                    verticalSplitRatio = newVerticalRatio.clamp(
                                        _minRatio, _maxRatio);
                                  });
                                },
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.move,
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
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        height: 260,
        width: double.infinity,
        color: Colors.black,
        child: SafeArea(
          child: Column(
            children: [
              Container(
                height: 50,
                width: double.infinity,
                color: Colors.black,
                child: Row(
                  children: [
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _currentTextureMode = TextureListMode.state;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 26, vertical: 8),
                        child: Text(
                          "State",
                          style: TextStyle(
                            fontSize: 22,
                            color: _currentTextureMode == TextureListMode.state
                                ? Colors.white
                                : Colors.white54,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    const VerticalDivider(
                        color: Colors.white,
                        thickness: 2.0,
                        width: 20,
                        indent: 2,
                        endIndent: 2),
                    const SizedBox(width: 20),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _currentTextureMode = TextureListMode.animation;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: Text(
                          "Animation",
                          style: TextStyle(
                            fontSize: 23,
                            color:
                                _currentTextureMode == TextureListMode.animation
                                    ? Colors.white
                                    : Colors.white54,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
              if (_currentTextureMode == TextureListMode.state)
                buildTexture()
              else
                buildTexture2(),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Background Opacity",
                      style: TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                          fontWeight: FontWeight.w700),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Slider(
                            value: _opacity,
                            min: 0.0,
                            max: 1.0,
                            activeColor: Colors.green,
                            inactiveColor: Colors.white.withOpacity(0.4),
                            label: _opacity.toStringAsFixed(2),
                            onChanged: (newValue) {
                              setState(() {
                                _opacity = newValue;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTexture() {
    const double itemSize = 70.0;
    const double itemPadding = 5.0;
    const double listHeight = itemSize + (itemPadding * 2);

    return SizedBox(
      height: listHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        itemBuilder: (BuildContext context, int index) {
          final String imagePath = images[index];
          bool isSelectedBg = _selectedTexturePath == imagePath;
          return Padding(
            padding: const EdgeInsets.all(itemPadding),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedTexturePath = imagePath;
                });
              },
              borderRadius: BorderRadius.circular(8.0),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(
                    color: isSelectedBg ? Colors.white : Colors.transparent,
                    width: 2.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6.0),
                  child: Image.asset(
                    imagePath,
                    width: itemSize,
                    height: itemSize,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey,
                        width: itemSize,
                        height: itemSize,
                        child: const Icon(Icons.error),
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildTexture2() {
    const double itemSize = 70.0;
    const double itemPadding = 5.0;
    const double listHeight = itemSize + (itemPadding * 2);

    return SizedBox(
      height: listHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: images2.length,
        itemBuilder: (BuildContext context, int index) {
          final String imagePath = images2[index];
          bool isSelectedBg = _selectedTexturePath == imagePath;
          return Padding(
            padding: const EdgeInsets.all(itemPadding),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedTexturePath = imagePath;
                });
              },
              borderRadius: BorderRadius.circular(8.0),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(
                    color: isSelectedBg ? Colors.white : Colors.transparent,
                    width: 2.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6.0),
                  child: Image.asset(
                    imagePath,
                    width: itemSize,
                    height: itemSize,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey,
                        width: itemSize,
                        height: itemSize,
                        child: const Icon(Icons.error),
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
