import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lindi_sticker_widget/lindi_controller.dart';
import 'package:lindi_sticker_widget/lindi_sticker_icon.dart';
import 'package:lindi_sticker_widget/lindi_sticker_widget.dart';
import 'package:photo_college/load/loader.dart';
import 'package:photo_college/load/stickers_loader.dart';
import 'package:photo_college/provider/imageprovider%20model.dart';
import 'package:photo_college/screen/import.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';

class StickerScreen extends StatefulWidget {
  const StickerScreen({super.key});

  @override
  State<StickerScreen> createState() => _StickerScreenState();
}

class _StickerScreenState extends State<StickerScreen> {
  late ImageProviderModel imageProvider;
  int? selectedIndex;
  List<double> containerHeights = [0.25, 0.25, 0.25, 0.25];
  late StickerLoader stickerLoader;
  late LindiController controller;
  double horizontalSplitRatio = 0.5;
  double verticalSplitRatio = 0.5;
  double horizontalSplitRatio1 = 0.5;
  double verticalSplitRatio1 = 0.5;
  double horizontalSplitRatio2 = 0.5;
  double verticalSplitRatio2 = 0.5;
  double firstRowLeftWidth = 0.4;
  double firstRowRightWidth = 0.6;
  double centerHeight = 0.3;
  double bottomRowLeftWidth = 0.5;
  double bottomRowRightWidth = 0.5;
  bool isDragging = false;
  Offset topLeftPosition = Offset(0, 0);
  Offset topRightPosition = Offset(0, 0);
  Offset bottomLeftPosition = Offset(0, 0);
  Offset bottomRightPosition = Offset(0, 0);
  Offset leftPosition = Offset(0, 0);
  Offset rightPosition = Offset(0, 0);
  final double dividerThickness = 10.0;
  final Color dividerColor = Colors.grey;
  final double dividerLineThickness = 1.5;
  final Color selectedBorderColor = Colors.blue;
  final double selectedBorderWidth = 3.0;
  int? activeDividerIndex;
  ScreenshotController screenshotController = ScreenshotController();
  int index = 0;
  List<dynamic> stickersData = [];
  bool isLoading = true;
  final double minRatio = 0.1;
  final double maxRatio = 0.9;

  void preloadThumbnails() {
    for (var stickerCategory in stickersData) {
      String? thumbnailUrl = stickerCategory['thumbnail'];
      if (thumbnailUrl != null && thumbnailUrl.isNotEmpty) {
        precacheImage(NetworkImage(thumbnailUrl), context);
      }
    }
  }

  Future<void> _captureAndNavigate() async {
    try {
      await Future.delayed(const Duration(milliseconds: 100));

      // Use the correct screenshot controller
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
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to capture screenshot")),
        );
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
            if (firstRowLeftWidth + delta > 0.1 &&
                firstRowRightWidth - delta > 0.1) {
              firstRowLeftWidth += delta;
              firstRowRightWidth -= delta;
            }
          } else if (dividerIndex == 1) {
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

  Widget buildVerticalDivider1(BuildContext context, int dividerIndex) {
    // Add this check to prevent out-of-bounds access
    if (dividerIndex >= containerHeights.length - 1) {
      return Container(); // Return empty container if divider index is invalid
    }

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

  void loadData() async {
    stickerLoader = StickerLoader(stickersData);
    stickersData = await loadStickers();
    preloadThumbnails();
    setState(() {
      isLoading = false;
    });
  }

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
          icon: Icons.edit,
          alignment: Alignment.bottomLeft,
          iconColor: Colors.green,
          onTap: () {
            controller.selectedWidget
                ?.edit(const Icon(Icons.star, size: 50, color: Colors.yellow));
          }),
      LindiStickerIcon(
          icon: Icons.crop_free,
          alignment: Alignment.bottomRight,
          iconColor: Colors.green,
          type: IconType.resize),
    ]);
    loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        leading: Padding(
          padding: EdgeInsets.only(left: 15),
          child: CircleAvatar(
            radius: 20,
            backgroundColor: Colors.green,
            child: IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: Icon(
                  Icons.close,
                  size: 20,
                  color: Colors.white,
                )),
          ),
        ),
        backgroundColor: Colors.grey,
        title: const Text(
          "Sticker Screen",
          style: TextStyle(fontSize: 23, color: Colors.white),
        ),
        centerTitle: true,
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
          Screenshot(
            controller: screenshotController, // Use the correct controller
            child: LindiStickerWidget(
              controller: controller,
              child: Padding(
                padding: EdgeInsets.only(top: 100, left: 20, right: 20),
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
                                    imageProvider.pickImage("shape");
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
                                      color: Colors.blue,
                                    ),
                                    child: InteractiveViewer(
                                      boundaryMargin:
                                          EdgeInsets.all(double.infinity),
                                      minScale: 0.5,
                                      maxScale: 4.0,
                                      child: Consumer<ImageProviderModel>(
                                        builder:
                                            (context, imageProvider, child) {
                                          return imageProvider.shape != null
                                              ? Image.file(
                                                  imageProvider.shape!,
                                                  fit: BoxFit.cover,
                                                )
                                              : const Center(child: Text(""));
                                        },
                                      ),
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
                                          imageProvider.pickImage("hexagon");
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
                                          child: InteractiveViewer(
                                            boundaryMargin:
                                                EdgeInsets.all(double.infinity),
                                            minScale: 0.5,
                                            maxScale: 4.0,
                                            child: Consumer<ImageProviderModel>(
                                              builder: (context, imageProvider,
                                                  child) {
                                                return imageProvider
                                                            .hexagonImage !=
                                                        null
                                                    ? Image.file(
                                                        imageProvider
                                                            .hexagonImage!,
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
                                    _buildHorizontalDivider(context,
                                        availableWidth, availableHeight),
                                    // Top-Right Cell (Yellow)
                                    Expanded(
                                      flex: ((1.0 - horizontalSplitRatio) * 100)
                                          .toInt(),
                                      child: GestureDetector(
                                        onTap: () {
                                          imageProvider.pickImage("circle");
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
                                                            .circleImage !=
                                                        null
                                                    ? Image.file(
                                                        imageProvider
                                                            .circleImage!,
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
                                          imageProvider.pickImage("triangle");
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
                                            color: Colors.cyan,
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
                                                            .triangleImage !=
                                                        null
                                                    ? Image.file(
                                                        imageProvider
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
                                    _buildHorizontalDivider(context,
                                        availableWidth, availableHeight),
                                    // Bottom-Right Cell (Orange)
                                    Expanded(
                                      flex: ((1.0 - horizontalSplitRatio) * 100)
                                          .toInt(),
                                      child: GestureDetector(
                                        onTap: () {
                                          imageProvider.pickImage("square");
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
                                            color: Colors.purpleAccent,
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
                                                        width: 400,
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
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        width: double.infinity,
        height: MediaQuery.of(context).size.height * 0.21,
        color: Colors.white12,
        child: SafeArea(
          child: Column(
            children: [
              Container(
                height: 60,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (int i = 0; i < stickersData.length; i++)
                        _bottombarItem(
                          i,
                          stickersData[i]['thumbnail'] ?? '',
                          onPress: () {
                            setState(() {
                              index = i;
                            });
                          },
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: stickersData.isNotEmpty
                      ? stickersData[index]['stickers']?.length ?? 0
                      : 0,
                  itemBuilder: (BuildContext context, int inx) {
                    String? sticker = stickersData[index]['stickers']?[inx];
                    if (sticker == null) return const SizedBox();
                    return InkWell(
                      onTap: () {
                        controller.add(
                          CachedNetworkImage(
                            imageUrl: sticker,
                            width: 60,
                            height: 60,
                          ),
                        );
                      },
                      child: CachedNetworkImage(
                        imageUrl: sticker,
                        width: 60,
                        height: 60,
                        fadeInDuration: Duration.zero,
                        useOldImageOnUrlChange: true,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottombarItem(int idx, String icon, {required Function() onPress}) {
    return InkWell(
      onTap: onPress,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CachedNetworkImage(
              imageUrl: icon.isNotEmpty ? icon : '',
              width: 35,
              height: 35,
              fit: BoxFit.cover,
              fadeInDuration: Duration.zero,
              useOldImageOnUrlChange: true,
              errorWidget: (context, url, error) => const Icon(Icons.error),
            ),
            const SizedBox(height: 4),
            Container(
              height: 2,
              width: 38,
              color: index == idx ? Colors.deepPurple : Colors.transparent,
            ),
          ],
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
