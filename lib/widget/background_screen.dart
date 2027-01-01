import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui; // <--- Make sure this import exists and uses 'ui' alias

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// Assuming photo_college imports are correct for your project structure
import 'package:photo_college/helpher/tints.dart';
import 'package:photo_college/model/tint.dart';
import 'package:photo_college/screen/import.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';

// Assuming PixelColorImage class is in this file or correctly imported
// Assuming ImageProviderModel is correctly imported
import '../provider/imageprovider model.dart'; // Adjust path if needed

// Enum to manage bottom bar state - Added blur mode
enum BottomBarMode { color, pixelColor, blur }

class BackgroundScreen extends StatefulWidget {
  const BackgroundScreen({super.key});

  @override
  State<BackgroundScreen> createState() => _BackgroundScreenState();
}

class _BackgroundScreenState extends State<BackgroundScreen> {
  late ImageProviderModel imageProvider;
  ScreenshotController screenshotController = ScreenshotController();
  late List<Tint> tints = [];
  int tintIndex = 0;
  int? selectedImageIndex;
  BottomBarMode _selectedMode = BottomBarMode.color;
  Color? _pickedPixelColor;

  // Blur-related variables
  double _blurValue = 0.0; // Range: 0.0 (no blur) to 10.0 (max blur)
  bool _isBlurEnabled = false;

  // Split ratios and UI constants
  double horizontalSplitRatio1 = 0.5;
  final double minRatio1 = 0.1;
  final double maxRatio1 = 0.9;
  final double dividerThickness1 = 10.0;

  Future<void> captureAndNavigate() async {
    try {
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
        debugPrint("Capture failed - bytes are null or widget not mounted");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Failed to capture image.")),
          );
        }
      }
    } catch (e, stack) {
      debugPrint("Error in captureAndNavigate: $e");
      debugPrint(stack.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("An error occurred during capture.")),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    imageProvider = Provider.of<ImageProviderModel>(context, listen: false);
    tints = Tints().list();
  }

  Future<void> _showPixelColorPicker(int imageIndex) async {
    final fileToPick = (imageIndex == 2)
        ? imageProvider.shape
        : (imageIndex == 3)
            ? imageProvider.squareImage
            : null;

    if (fileToPick == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select an image first.")),
      );
      return;
    }

    try {
      final Uint8List imageBytes = await fileToPick.readAsBytes();
      if (!mounted) return;

      // Assuming PixelColorImage().show(...) exists and works as intended
      PixelColorImage().show(
        context,
        image: imageBytes,
        onPick: (color) {
          if (mounted) {
            setState(() {
              _pickedPixelColor = color;
              selectedImageIndex = imageIndex;
              _selectedMode = BottomBarMode.pixelColor;
            });
          }
        },
      );
    } catch (e) {
      debugPrint("Error reading image file for pixel picker: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Error loading image for color picking.")),
        );
      }
    }
  }

  Color? _getColorForImage(int imageIdx) {
    if (selectedImageIndex != imageIdx) return null;

    if (_selectedMode == BottomBarMode.pixelColor &&
        _pickedPixelColor != null) {
      return _pickedPixelColor;
    } else if (_selectedMode == BottomBarMode.color &&
        tints.isNotEmpty &&
        tintIndex >= 0 &&
        tintIndex < tints.length) {
      return tints[tintIndex].color;
    }
    return null;
  }

  double _getOpacityForImage(int imageIdx) {
    if (selectedImageIndex != imageIdx) return 1.0;
    if (_selectedMode == BottomBarMode.pixelColor &&
        _pickedPixelColor != null) {
      return 1.0; // Typically pixel color is applied fully opaque
    } else if (_selectedMode == BottomBarMode.color &&
        tints.isNotEmpty &&
        tintIndex >= 0 &&
        tintIndex < tints.length) {
      return tints[tintIndex].opacity;
    }
    return 1.0;
  }

  // Helper to build image with optional blur effect
  // Change the method signature to accept ImageFilter directly
  Widget _buildImageWithEffects(
    ImageProviderModel imgProvider,
    int imageIdx,
  ) {
    // Removed the function parameter since we'll use ImageFilter.blur directly
    final Color? applyColor = _getColorForImage(imageIdx);
    final double applyOpacity = _getOpacityForImage(imageIdx);
    final File? imageFile =
        imageIdx == 2 ? imgProvider.shape : imgProvider.squareImage;

    Widget imageWidget = imageFile != null
        ? Image.file(
            imageFile,
            fit: BoxFit.cover,
            color: (_selectedMode != BottomBarMode.blur || !_isBlurEnabled) &&
                    applyColor != null
                ? applyColor.withOpacity(applyOpacity)
                : null,
            colorBlendMode:
                (_selectedMode != BottomBarMode.blur || !_isBlurEnabled) &&
                        applyColor != null
                    ? BlendMode.color
                    : null,
          )
        : Container(
            color: imageIdx == 2 ? Colors.red.shade100 : Colors.blue.shade100,
            child: Center(
                child: Text(
              " ${imageIdx - 1}",
              style: TextStyle(color: Colors.transparent),
            )),
          );

    if (_isBlurEnabled &&
        _selectedMode == BottomBarMode.blur &&
        selectedImageIndex == imageIdx) {
      return ImageFiltered(
        imageFilter: ui.ImageFilter.blur(
          sigmaX: _blurValue,
          sigmaY: _blurValue,
        ),
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text(
          "Background Screen",
          style: TextStyle(fontSize: 22, color: Colors.white),
        ),
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.only(left: 15),
          child: CircleAvatar(
            radius: 15,
            backgroundColor: Colors.green,
            child: CloseButton(
              onPressed: () {
                Navigator.pop(context);
              },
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
                onPressed: captureAndNavigate,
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
      body: Screenshot(
        controller: screenshotController,
        child: Stack(
          children: [
            Center(
              child: Container(
                height: 300,
                width: 350,
                decoration: BoxDecoration(
                    color: Colors.grey[200], // Changed background slightly
                    border: Border.all(color: Colors.black54)),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    double availableWidth = constraints.maxWidth;
                    // double availableHeight = constraints.maxHeight; // Not used directly here
                    double verticalDividerX =
                        availableWidth * horizontalSplitRatio1;

                    int horizontalFlex2 =
                        math.max(1, (horizontalSplitRatio1 * 100).round());
                    int horizontalFlex3 = math.max(
                        1, ((1.0 - horizontalSplitRatio1) * 100).round());

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment
                              .stretch, // Stretch children vertically
                          children: [
                            // Left Image Container
                            Expanded(
                              flex: horizontalFlex2,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedImageIndex = 2;
                                    // Reset blur enable state when tapping to pick new image/color? Optional.
                                    // _isBlurEnabled = false;
                                    if (_selectedMode == BottomBarMode.color) {
                                      imageProvider.pickImage("shape");
                                    } else if (_selectedMode ==
                                        BottomBarMode.pixelColor) {
                                      _showPixelColorPicker(2);
                                    }
                                    // No specific action needed here for Blur mode,
                                    // just selecting the image is enough.
                                  });
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: selectedImageIndex == 2
                                            ? (_selectedMode ==
                                                    BottomBarMode.blur
                                                ? Colors.blue
                                                : Colors
                                                    .green) // Indicate selection & mode
                                            : Colors.transparent,
                                        width: 3.0), // Thicker border
                                    // Placeholder color removed, handled by _buildImageWithEffects
                                  ),
                                  clipBehavior: Clip
                                      .hardEdge, // Clip the child (ImageFiltered)
                                  child: InteractiveViewer(
                                    // Consider boundaryMargin for better interaction
                                    boundaryMargin:
                                        EdgeInsets.all(double.infinity),
                                    minScale: 0.5,
                                    maxScale: 4.0,
                                    child: Consumer<ImageProviderModel>(
                                      builder: (context, imgProvider, child) {
                                        // --- FIXED CALL ---
                                        return _buildImageWithEffects(
                                            imgProvider, 2);
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            // Right Image Container
                            Expanded(
                              flex: horizontalFlex3,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedImageIndex = 3;
                                    // _isBlurEnabled = false; // Optional reset
                                    if (_selectedMode == BottomBarMode.color) {
                                      imageProvider.pickImage("square");
                                    } else if (_selectedMode ==
                                        BottomBarMode.pixelColor) {
                                      _showPixelColorPicker(3);
                                    }
                                  });
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: selectedImageIndex == 3
                                            ? (_selectedMode ==
                                                    BottomBarMode.blur
                                                ? Colors.blue
                                                : Colors.green)
                                            : Colors.transparent,
                                        width: 3.0),
                                    // Placeholder color removed
                                  ),
                                  clipBehavior: Clip.hardEdge, // Clip the child
                                  child: InteractiveViewer(
                                    boundaryMargin:
                                        EdgeInsets.all(double.infinity),
                                    minScale: 0.5,
                                    maxScale: 4.0,
                                    child: Consumer<ImageProviderModel>(
                                      builder: (context, imgProvider, child) {
                                        // --- FIXED CALL ---
                                        return _buildImageWithEffects(
                                            imgProvider, 3);
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        // --- Draggable Divider ---
                        Positioned(
                          left: verticalDividerX - (dividerThickness1 / 2),
                          top: 0,
                          bottom: 0,
                          width: dividerThickness1,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onHorizontalDragUpdate: (details) {
                              setState(() {
                                final RenderBox? box =
                                    context.findRenderObject()
                                        as RenderBox?; // Make nullable
                                if (box == null)
                                  return; // Check if render object exists
                                final Offset localOffset =
                                    box.globalToLocal(details.globalPosition);
                                double newRatio = localOffset.dx
                                        .clamp(0.0, availableWidth) /
                                    availableWidth; // Ensure dx is within bounds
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
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          // Adjusted height slightly if needed, ensure enough space for slider+switch
          height: MediaQuery.of(context).size.height * 0.16,
          width: double.infinity,
          color: Colors.black87,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // --- Tab Selection Row ---
              SizedBox(
                // Use SizedBox for fixed height
                height: 50,
                child: DecoratedBox(
                  // Use DecoratedBox for color
                  decoration: BoxDecoration(color: Colors.grey[800]),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Color Tint Tab
                      _buildBottomNavTab(
                          BottomBarMode.color, "Color", Colors.green),
                      Container(width: 1, height: 30, color: Colors.white54),
                      // Pixel Color Tab
                      _buildBottomNavTab(
                          BottomBarMode.pixelColor, "Pixel", Colors.green),
                      Container(width: 1, height: 30, color: Colors.white54),
                      // Blur Tab
                      _buildBottomNavTab(
                          BottomBarMode.blur, "Blur", Colors.blue),
                    ],
                  ),
                ),
              ),
              // --- Content Area ---
              Expanded(
                child: Padding(
                  // Add padding around the content area
                  padding:
                      const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
                  child: _buildBottomBarContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper to build navigation tabs to reduce repetition
  Widget _buildBottomNavTab(
      BottomBarMode mode, String label, Color indicatorColor) {
    bool isSelected = _selectedMode == mode;
    return Expanded(
      child: InkWell(
        onTap: () {
          if (_selectedMode != mode) {
            // Avoid unnecessary setState calls
            setState(() {
              _selectedMode = mode;
              // Optional: Reset specific states when switching modes
              // if (mode != BottomBarMode.blur) _isBlurEnabled = false;
              // if (mode != BottomBarMode.pixelColor) _pickedPixelColor = null;
              // if (mode != BottomBarMode.color) tintIndex = 0; // Or keep last selected tint?
            });
          }
        },
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? Colors.black : Colors.transparent,
            border: Border(
              bottom: BorderSide(
                color: isSelected ? indicatorColor : Colors.transparent,
                width: 3.0,
              ),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBarContent() {
    switch (_selectedMode) {
      case BottomBarMode.color:
        return ListView.builder(
          itemCount: tints.length,
          shrinkWrap: true,
          scrollDirection: Axis.horizontal,
          itemBuilder: (context, listIndex) {
            Tint tint = tints[listIndex];
            bool isSelected = tintIndex == listIndex;
            return GestureDetector(
              onTap: () {
                if (tintIndex != listIndex) {
                  // Avoid unnecessary setState
                  setState(() {
                    tintIndex = listIndex;
                    _pickedPixelColor =
                        null; // Switch from pixel color if active
                  });
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor:
                      isSelected ? Colors.orange : Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: tint.color,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      case BottomBarMode.pixelColor:
        return Container(
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                selectedImageIndex == null
                    ? "Select an image above first"
                    : "Tap image ${selectedImageIndex! - 1} again to pick color",
                style: TextStyle(color: Colors.white70, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              if (_pickedPixelColor != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Picked: ", style: TextStyle(color: Colors.white70)),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: _pickedPixelColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1),
                      ),
                    ),
                    IconButton(
                      // Add a clear button
                      icon: Icon(Icons.clear, color: Colors.white54, size: 18),
                      tooltip: "Clear picked color",
                      onPressed: () {
                        setState(() {
                          _pickedPixelColor = null;
                          // Optionally switch back to color mode or deselect image?
                          // _selectedMode = BottomBarMode.color;
                          // selectedImageIndex = null;
                        });
                      },
                    )
                  ],
                )
              else
                const SizedBox(
                    height: 20 +
                        2 +
                        18), // Placeholder for spacing when no color picked
            ],
          ),
        );
      case BottomBarMode.blur:
        // Ensure enough vertical space if content is too tall
        return SingleChildScrollView(
          // Wrap in SingleChildScrollView if needed
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (selectedImageIndex == null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Text(
                    "Select an image above to apply blur",
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),
              Padding(
                // Reduce top padding if text is shown
                padding: EdgeInsets.only(
                    top: selectedImageIndex == null ? 0 : 8.0, bottom: 0),
                child: Row(
                  children: [
                    const SizedBox(width: 10),
                    Text("Blur",
                        style: TextStyle(color: Colors.white, fontSize: 19)),
                    Expanded(
                      child: Slider(
                        value: _blurValue,
                        min: 0.0,
                        max: 10.0, // Max blur sigma
                        // Granularity
                        activeColor: Colors.green,
                        inactiveColor: Colors.blue[200]?.withOpacity(0.5),
                        label: _blurValue.toStringAsFixed(1),
                        onChanged: selectedImageIndex != null
                            ? (value) {
                                // Only allow change if an image is selected
                                setState(() {
                                  _blurValue = value;
                                  if (value > 0 && !_isBlurEnabled) {
                                    _isBlurEnabled =
                                        true; // Auto-enable if slider moved
                                  }
                                });
                              }
                            : null, // Disable slider if no image selected
                      ),
                    ),
                    Text(_blurValue.toStringAsFixed(1),
                        style: TextStyle(color: Colors.white, fontSize: 14)),
                    const SizedBox(width: 10),
                  ],
                ),
              ),
            ],
          ),
        );
    }
  }
}

// Dummy PixelColorImage class for compilation if not provided elsewhere
class PixelColorImage {
  void show(BuildContext context,
      {required Uint8List image, required Function(Color) onPick}) {
    // Replace with your actual implementation
    print("PixelColorImage.show called. Implement your picker logic here.");
    // Simulate picking a color after a delay
    Future.delayed(Duration(seconds: 1), () {
      final randomColor = Color((math.Random().nextDouble() * 0xFFFFFF).toInt())
          .withOpacity(1.0);
      print("Simulating color pick: $randomColor");
      onPick(randomColor);
      Navigator.maybePop(context); // Close if it opened a dialog/route
    });
    // Show a simple dialog as placeholder
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
              title: Text("Color Picker Placeholder"),
              content: Text("Tap outside to simulate pick (random color)"),
            ));
  }
}

// import 'dart:math' as math;
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:photo_college/helpher/tints.dart';
// import 'package:photo_college/model/pixel_color.dart';
// import 'package:photo_college/model/tint.dart';
// import 'package:photo_college/screen/import.dart';
// import 'package:provider/provider.dart';
// import 'package:screenshot/screenshot.dart';
//
// // Assuming PixelColorImage class is in this file or correctly imported/ <-- *** IMPORT YOUR PIXEL COLOR CLASS ***
// import '../provider/imageprovider model.dart';
//
// // Enum to manage bottom bar state
// enum BottomBarMode { color, pixelColor }
//
// class BackgroundScreen extends StatefulWidget {
//   const BackgroundScreen({super.key});
//
//   @override
//   State<BackgroundScreen> createState() => _BackgroundScreenState();
// }
//
// class _BackgroundScreenState extends State<BackgroundScreen> {
//   late ImageProviderModel imageProvider;
//   ScreenshotController screenshotController = ScreenshotController();
//   late List<Tint> tints = [];
//   int tintIndex = 0; // Index for the selected tint
//   int? selectedImageIndex; // To know which image area is selected (2 or 3)
//   BottomBarMode _selectedMode = BottomBarMode.color; // State for bottom bar
//   Color? _pickedPixelColor; // State to store the picked pixel color
//
//   // Split ratios and UI constants (keep as is)
//   double horizontalSplitRatio1 = 0.5;
//   final double minRatio1 = 0.1;
//   final double maxRatio1 = 0.9;
//   final double dividerThickness1 = 10.0;
//
//   Future<void> captureAndNavigate() async {
//     // ... (keep captureAndNavigate function as is)
//     try {
//       // Capture using the same controller instance
//       Uint8List? bytes = await screenshotController.capture(
//         pixelRatio: 2.0, // Adjust pixelRatio as needed for quality
//         delay: const Duration(milliseconds: 200), // Optional delay
//       );
//
//       if (bytes != null && mounted) {
//         // Check if the widget is still in the tree
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => Import(capturedBytes: bytes),
//           ),
//         );
//       } else {
//         debugPrint("Capture failed - bytes are null or widget not mounted");
//         // Optionally show a message to the user
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text("Failed to capture image.")),
//           );
//         }
//       }
//     } catch (e, stack) {
//       debugPrint("Error in captureAndNavigate: $e");
//       debugPrint(stack.toString());
//       // Optionally show a message to the user
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("An error occurred during capture.")),
//         );
//       }
//     }
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     imageProvider = Provider.of<ImageProviderModel>(context, listen: false);
//     tints = Tints().list();
//   }
//
//   // --- Function to show Pixel Color Picker ---
//   Future<void> _showPixelColorPicker(int imageIndex) async {
//     final fileToPick = (imageIndex == 2)
//         ? imageProvider.shape
//         : (imageIndex == 3)
//             ? imageProvider.squareImage
//             : null;
//
//     if (fileToPick == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please select an image first.")),
//       );
//       return;
//     }
//
//     try {
//       final Uint8List imageBytes = await fileToPick.readAsBytes();
//       if (!mounted) return; // Check if widget is still mounted after async gap
//
//       PixelColorImage().show(
//         context,
//         image: imageBytes,
//         onPick: (color) {
//           if (mounted) {
//             // Check again before calling setState
//             setState(() {
//               _pickedPixelColor = color;
//               // Optional: Deselect tint index or keep it? Let's keep it for now.
//               // tintIndex = -1; // Or some indicator that pixel color is active
//               selectedImageIndex =
//                   imageIndex; // Keep track of which image got the color
//               _selectedMode =
//                   BottomBarMode.pixelColor; // Ensure mode is correct
//             });
//           }
//         },
//       );
//     } catch (e) {
//       debugPrint("Error reading image file for pixel picker: $e");
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//               content: Text("Error loading image for color picking.")),
//         );
//       }
//     }
//   }
//   // --- End Function ---
//
//   // --- Helper to get the color to apply based on mode ---
//   Color? _getColorForImage(int imageIdx) {
//     if (selectedImageIndex != imageIdx) {
//       return null; // Don't apply color if this image isn't the selected one
//     }
//
//     if (_selectedMode == BottomBarMode.pixelColor &&
//         _pickedPixelColor != null) {
//       return _pickedPixelColor;
//     } else if (_selectedMode == BottomBarMode.color &&
//         tints.isNotEmpty &&
//         tintIndex >= 0 &&
//         tintIndex < tints.length) {
//       return tints[tintIndex].color;
//     }
//     return null; // Default no color
//   }
//
//   // --- Helper to get the opacity to apply based on mode ---
//   double _getOpacityForImage(int imageIdx) {
//     if (selectedImageIndex != imageIdx) {
//       return 1.0; // Default opacity
//     }
//     if (_selectedMode == BottomBarMode.pixelColor &&
//         _pickedPixelColor != null) {
//       return 1.0; // Pixel color usually has full opacity
//     } else if (_selectedMode == BottomBarMode.color &&
//         tints.isNotEmpty &&
//         tintIndex >= 0 &&
//         tintIndex < tints.length) {
//       return tints[tintIndex].opacity;
//     }
//     return 1.0; // Default opacity
//   }
//   // --- End Helpers ---
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         // ... (AppBar remains the same)
//         backgroundColor: Colors.green,
//         title: const Text(
//           "Background Screen",
//           style: TextStyle(fontSize: 22, color: Colors.black),
//         ),
//         centerTitle: true,
//         leading: Padding(
//           padding: const EdgeInsets.only(left: 15),
//           child: CircleAvatar(
//             radius: 15,
//             backgroundColor: Colors.orange,
//             child: CloseButton(
//               onPressed: () {
//                 Navigator.pop(context);
//               },
//             ),
//           ),
//         ),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.only(right: 10),
//             child: CircleAvatar(
//               radius: 20,
//               backgroundColor: Colors.orange,
//               child: IconButton(
//                 onPressed: captureAndNavigate,
//                 icon: const Icon(
//                   Icons.check,
//                   size: 17,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//       body: Screenshot(
//         controller: screenshotController,
//         child: Stack(
//           children: [
//             Center(
//               child: Container(
//                 height: 300,
//                 width: 350,
//                 decoration: BoxDecoration(
//                     color: Colors.yellow, // Background for the layout area
//                     border: Border.all(color: Colors.black54)),
//                 child: LayoutBuilder(
//                   builder: (context, constraints) {
//                     // ... (LayoutBuilder logic remains the same)
//                     double availableWidth = constraints.maxWidth;
//                     double availableHeight = constraints.maxHeight;
//                     double verticalDividerX =
//                         availableWidth * horizontalSplitRatio1;
//
//                     int horizontalFlex2 =
//                         math.max(1, (horizontalSplitRatio1 * 100).round());
//                     int horizontalFlex3 = math.max(
//                         1, ((1.0 - horizontalSplitRatio1) * 100).round());
//
//                     return Stack(
//                       clipBehavior: Clip.none,
//                       children: [
//                         Row(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             // --- Image Container 1 (Left) ---
//                             Expanded(
//                               flex: horizontalFlex2,
//                               child: GestureDetector(
//                                 onTap: () {
//                                   if (_selectedMode == BottomBarMode.color) {
//                                     imageProvider
//                                         .pickImage("shape"); // Original action
//                                     setState(() {
//                                       selectedImageIndex =
//                                           2; // Select this image
//                                     });
//                                   } else {
//                                     // Pixel Color Mode: Trigger picker
//                                     setState(() {
//                                       selectedImageIndex =
//                                           2; // Select this image first
//                                     });
//                                     _showPixelColorPicker(2);
//                                   }
//                                 },
//                                 child: Container(
//                                   height: 300,
//                                   // width: 160, // Width is controlled by Expanded
//                                   decoration: BoxDecoration(
//                                     border: Border.all(
//                                         color: selectedImageIndex == 2
//                                             ? Colors.green // Highlight selected
//                                             : Colors.transparent,
//                                         width: 2.0), // Increased width
//                                     color: Colors.red, // Placeholder bg
//                                   ),
//                                   child: InteractiveViewer(
//                                     child: Consumer<ImageProviderModel>(
//                                       builder: (context, imgProvider, child) {
//                                         // Determine color and opacity based on mode and selection
//                                         final Color? applyColor =
//                                             _getColorForImage(2);
//                                         final double applyOpacity =
//                                             _getOpacityForImage(2);
//
//                                         return imgProvider.shape != null
//                                             ? Image.file(
//                                                 imgProvider.shape!,
//                                                 fit: BoxFit.cover,
//                                                 // Apply color based on mode
//                                                 color: applyColor
//                                                     ?.withOpacity(applyOpacity),
//                                                 colorBlendMode: BlendMode
//                                                     .color, // Or adjust blend mode if needed
//                                               )
//                                             : const Center(
//                                                 child: Text(
//                                                     "")); // Placeholder text
//                                       },
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                             // --- Image Container 2 (Right) ---
//                             Expanded(
//                               flex: horizontalFlex3,
//                               child: GestureDetector(
//                                 onTap: () {
//                                   if (_selectedMode == BottomBarMode.color) {
//                                     imageProvider
//                                         .pickImage("square"); // Original action
//                                     setState(() {
//                                       selectedImageIndex =
//                                           3; // Select this image
//                                     });
//                                   } else {
//                                     // Pixel Color Mode: Trigger picker
//                                     setState(() {
//                                       selectedImageIndex =
//                                           3; // Select this image first
//                                     });
//                                     _showPixelColorPicker(3);
//                                   }
//                                 },
//                                 child: Container(
//                                   height: 300,
//                                   // width: 150, // Width is controlled by Expanded
//                                   decoration: BoxDecoration(
//                                     border: Border.all(
//                                         color: selectedImageIndex == 3
//                                             ? Colors.green // Highlight selected
//                                             : Colors.transparent,
//                                         width: 2.0), // Increased width
//                                     color: Colors.blue, // Placeholder bg
//                                   ),
//                                   child: InteractiveViewer(
//                                     child: Consumer<ImageProviderModel>(
//                                       builder: (context, imgProvider, child) {
//                                         // Determine color and opacity based on mode and selection
//                                         final Color? applyColor =
//                                             _getColorForImage(3);
//                                         final double applyOpacity =
//                                             _getOpacityForImage(3);
//
//                                         return imgProvider.squareImage != null
//                                             ? Image.file(
//                                                 imgProvider.squareImage!,
//                                                 fit: BoxFit.cover,
//                                                 // Apply color based on mode
//                                                 color: applyColor
//                                                     ?.withOpacity(applyOpacity),
//                                                 colorBlendMode: BlendMode
//                                                     .color, // Or adjust blend mode if needed
//                                               )
//                                             : const Center(
//                                                 child: Text(
//                                                     "")); // Placeholder text
//                                       },
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         // --- Draggable Divider ---
//                         Positioned(
//                           left: verticalDividerX - (dividerThickness1 / 2),
//                           top: 0,
//                           bottom: 0,
//                           width: dividerThickness1,
//                           child: GestureDetector(
//                             behavior: HitTestBehavior.translucent,
//                             onHorizontalDragUpdate: (details) {
//                               setState(() {
//                                 // ... (Divider drag logic remains the same)
//                                 final RenderBox box =
//                                     context.findRenderObject() as RenderBox;
//                                 final Offset localOffset =
//                                     box.globalToLocal(details.globalPosition);
//                                 double newRatio =
//                                     localOffset.dx / availableWidth;
//                                 horizontalSplitRatio1 =
//                                     newRatio.clamp(minRatio1, maxRatio1);
//                               });
//                             },
//                             child: MouseRegion(
//                               cursor: SystemMouseCursors.resizeLeftRight,
//                               child: Container(
//                                 color: Colors.black.withOpacity(0.1),
//                                 alignment: Alignment.center,
//                                 child: Container(
//                                     width: 1.5, color: Colors.black54),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     );
//                   },
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//       // --- Modified Bottom Navigation Bar ---
//       bottomNavigationBar: SafeArea(
//         child: Container(
//           // Increased height slightly to accommodate tabs and content
//           height: MediaQuery.of(context).size.height * 0.18,
//           width: double.infinity,
//           color: Colors.black87, // Background for the entire bottom bar
//           child: Column(
//             // Use Column layout
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // --- Tab Selection Row ---
//               Container(
//                 height: 50, // Height for the tabs
//                 color: Colors.grey[800], // Background for the tab bar area
//                 child: Row(
//                   mainAxisAlignment:
//                       MainAxisAlignment.spaceEvenly, // Distribute tabs
//                   children: [
//                     // --- Color Tab ---
//                     Expanded(
//                       // Make tabs take equal space
//                       child: InkWell(
//                         onTap: () {
//                           setState(() {
//                             _selectedMode = BottomBarMode.color;
//                           });
//                         },
//                         child: Container(
//                           decoration: BoxDecoration(
//                             color: _selectedMode == BottomBarMode.color
//                                 ? Colors.black // Highlight selected tab
//                                 : Colors.transparent,
//                             border: Border(
//                               bottom: BorderSide(
//                                 color: _selectedMode == BottomBarMode.color
//                                     ? Colors.green // Indicator for selected
//                                     : Colors.transparent,
//                                 width: 3.0,
//                               ),
//                             ),
//                           ),
//                           child: const Center(
//                             child: Text(
//                               "Color Tints", // Renamed for clarity
//                               style: TextStyle(
//                                   fontSize: 16,
//                                   color: Colors.white), // Adjusted font size
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//
//                     // --- Vertical Divider ---
//                     Container(
//                       width: 1, // Thin divider
//                       height: 30,
//                       color: Colors.white54,
//                     ),
//
//                     // --- Pixel Color Tab ---
//                     Expanded(
//                       // Make tabs take equal space
//                       child: InkWell(
//                         onTap: () {
//                           setState(() {
//                             _selectedMode = BottomBarMode.pixelColor;
//                           });
//                         },
//                         child: Container(
//                           decoration: BoxDecoration(
//                             color: _selectedMode == BottomBarMode.pixelColor
//                                 ? Colors.black // Highlight selected tab
//                                 : Colors.transparent,
//                             border: Border(
//                               bottom: BorderSide(
//                                 color: _selectedMode == BottomBarMode.pixelColor
//                                     ? Colors.green // Indicator for selected
//                                     : Colors.transparent,
//                                 width: 3.0,
//                               ),
//                             ),
//                           ),
//                           child: const Center(
//                             child: Text(
//                               "Pixel Color",
//                               style: TextStyle(
//                                   fontSize: 16,
//                                   color: Colors.white), // Adjusted font size
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//
//               // --- Conditional Content Area ---
//               Expanded(
//                 // Takes remaining space in the Column
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                       vertical: 5), // Padding for content
//                   child:
//                       _buildBottomBarContent(), // Build content based on mode
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // --- Widget Builder for Bottom Bar Content ---
//   Widget _buildBottomBarContent() {
//     if (_selectedMode == BottomBarMode.color) {
//       // --- Show Tint List ---
//       return ListView.builder(
//         itemCount: tints.length,
//         shrinkWrap: true, // Important for ListView inside Column/Expanded
//         scrollDirection: Axis.horizontal,
//         itemBuilder: (context, listIndex) {
//           Tint tint = tints[listIndex];
//           return GestureDetector(
//             onTap: () {
//               setState(() {
//                 tintIndex = listIndex; // Update selected tint index
//                 _pickedPixelColor =
//                     null; // Clear picked color when selecting a tint
//                 // Don't necessarily clear selectedImageIndex here, tint applies to the selected image
//               });
//             },
//             child: Padding(
//               padding:
//                   const EdgeInsets.symmetric(horizontal: 6), // Adjusted padding
//               child: CircleAvatar(
//                 radius: 22, // Slightly larger
//                 // Highlight based on selected tint index
//                 backgroundColor:
//                     tintIndex == listIndex ? Colors.orange : Colors.transparent,
//                 child: Padding(
//                   padding: const EdgeInsets.all(2),
//                   child: CircleAvatar(
//                     radius: 20,
//                     backgroundColor: tint.color,
//                   ),
//                 ),
//               ),
//             ),
//           );
//         },
//       );
//     } else {
//       // --- Show Pixel Color Info/Actions ---
//       return Container(
//         alignment: Alignment.center,
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(
//               "Tap an image above to pick its color",
//               style: TextStyle(color: Colors.white70, fontSize: 14),
//             ),
//             SizedBox(height: 5),
//             // Display the currently picked color if available
//             if (_pickedPixelColor != null)
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text("Picked: ", style: TextStyle(color: Colors.white70)),
//                   Container(
//                     width: 20,
//                     height: 20,
//                     decoration: BoxDecoration(
//                       color: _pickedPixelColor,
//                       shape: BoxShape.circle,
//                       border: Border.all(color: Colors.white, width: 1),
//                     ),
//                   ),
//                 ],
//               )
//           ],
//         ),
//       );
//     }
//   }
// }
