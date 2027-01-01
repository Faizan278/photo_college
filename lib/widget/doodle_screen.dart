import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lindi_sticker_widget/lindi_controller.dart';
import 'package:lindi_sticker_widget/lindi_sticker_icon.dart';
import 'package:lindi_sticker_widget/lindi_sticker_widget.dart';
import 'package:photo_college/provider/imageprovider%20model.dart';
import 'package:photo_college/screen/import.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';
// Assuming provider model is here - Make sure this path is correct
// import 'package:photo_college/provider/imageprovider%20model.dart';
// import 'package:provider/provider.dart';

// --- Mock/Placeholder Classes (Replace with your actual implementations) ---

// DrawingPoint class (Ensure offset and paint are accessible)
class DrawingPoint {
  final Offset offset;
  final Paint paint;

  DrawingPoint({required this.offset, required this.paint});
}

// Updated DoodlePainter to handle strokes and current path
class DoodlePainter extends CustomPainter {
  final List<List<DrawingPoint>> strokes; // List of completed strokes
  final List<DrawingPoint>? currentStroke; // The stroke currently being drawn

  DoodlePainter({required this.strokes, this.currentStroke});

  @override
  void paint(Canvas canvas, Size size) {
    // Draw completed strokes
    for (final stroke in strokes) {
      _drawStroke(canvas, stroke);
    }

    // Draw the current stroke if it exists
    if (currentStroke != null) {
      _drawStroke(canvas, currentStroke!);
    }
  }

  void _drawStroke(Canvas canvas, List<DrawingPoint> stroke) {
    if (stroke.isEmpty) return;

    // Draw lines between points for strokes with more than one point
    for (int i = 0; i < stroke.length - 1; i++) {
      final currentPoint = stroke[i];
      final nextPoint = stroke[i + 1];
      // Ensure paint style is stroke for lines
      final linePaint = currentPoint.paint..style = PaintingStyle.stroke;
      canvas.drawLine(currentPoint.offset, nextPoint.offset, linePaint);
    }

    // Draw points for single-point strokes or enhance endpoints
    if (stroke.isNotEmpty) {
      final pointPaint = stroke.last.paint
        ..style =
            PaintingStyle.stroke // Use stroke for points too for consistency
        ..strokeCap = StrokeCap.round; // Make points round
      canvas.drawPoints(PointMode.points, [stroke.last.offset], pointPaint);
      if (stroke.length == 1) {
        // Draw the first point if it's the only one (a tap)
        canvas.drawPoints(PointMode.points, [stroke.first.offset], pointPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant DoodlePainter oldDelegate) {
    // Repaint if strokes or currentStroke change
    return oldDelegate.strokes != strokes ||
        oldDelegate.currentStroke != currentStroke;
  }
}
// --- End Mocks/Placeholders ---

class DoodleScreen extends StatefulWidget {
  const DoodleScreen({super.key});

  @override
  State<DoodleScreen> createState() => _DoodleScreenState();
}

class _DoodleScreenState extends State<DoodleScreen> {
  late ImageProviderModel imageProvider;
  int _selectedBottomBarIndex = 1; // Keep track of Basic/Magic/Animated tab

  ScreenshotController screenshotController = ScreenshotController();
  // --- Sticker Control ---
  late LindiController controller;
  bool _isStickerModeActive = false; // NEW: State to control sticker mode
  Offset topLeftPosition = Offset(0, 0);
  Offset topRightPosition = Offset(0, 0);
  Offset bottomLeftPosition = Offset(0, 0);
  Offset bottomRightPosition = Offset(0, 0);
  Offset leftPosition = Offset(0, 0);
  Offset rightPosition = Offset(0, 0);
  // --- Drawing State ---
  List<List<DrawingPoint>> strokes = [];
  List<DrawingPoint>? _currentStroke;
  List<List<DrawingPoint>> _undoneStrokes = [];
  Color selectedColor = Colors.red;
  final List<Color> brushColors = [
    Colors.black,
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.yellow,
    Colors.white,
    Colors.orange,
    Colors.purple
  ];
  final List<Color> brushColors1 = [
    Colors.deepPurple,
    Colors.grey,
    Colors.pink,
    Colors.greenAccent,
    Colors.yellowAccent,
    Colors.white,
    Colors.deepPurpleAccent,
    Colors.amber
  ];
  final List<Color> brushColors2 = [
    Colors.black54,
    Colors.indigo,
    Colors.cyanAccent,
    Colors.blue,
    Colors.teal,
    Colors.white,
    Colors.cyan,
    Colors.pink
  ];
  double strokeWidth = 5.0;

  // --- Layout State ---
  final double _containerPaddingLeft = 5.0;
  final double _containerPaddingTop = 146.0;
  final double _containerWidth = 380.0;
  final double _containerHeight = 360.0;
  double horizontalSplitRatio = 0.5;
  double verticalSplitRatio = 0.5;
  int? selectedIndex; // For the colored containers
  final double minRatio = 0.1;
  final double maxRatio = 0.9;
  final double dividerThickness = 10.0;
  final Color dividerColor = Colors.grey;
  final double dividerLineThickness = 1.5;

  Future<void> captureAndNavigate() async {
    try {
      // Add a brief delay before capturing to ensure UI is ready
      await Future.delayed(const Duration(milliseconds: 300));

      // Capture with higher pixel ratio for better quality
      Uint8List? bytes = await screenshotController.capture(
        pixelRatio: 3.0, // Increased from 2.0
        delay: const Duration(milliseconds: 300), // Increased delay
      );

      if (bytes != null && mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => Import(capturedBytes: bytes),
          ),
        );
      } else {
        debugPrint("Capture failed - bytes are null or widget not mounted");
      }
    } catch (e) {
      debugPrint("Error capturing screenshot: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error capturing image: ${e.toString()}")),
        );
      }
    }
  }

  void initState() {
    super.initState();
    imageProvider = Provider.of<ImageProviderModel>(context,
        listen: false); // Uncomment if using Provider

    // Initialize LindiController (always initialize it)
    controller = LindiController(
        borderColor: Colors.white,
        icons: [
          LindiStickerIcon(
              icon: Icons.done,
              alignment: Alignment.topRight,
              iconColor: Colors.green,
              onTap: () {
                controller.selectedWidget?.done();
                // Maybe deactivate sticker mode after confirming?
                // setState(() { _isStickerModeActive = false; });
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
              icon: Icons.edit, // Example: Edit could add a default sticker
              alignment: Alignment.bottomLeft,
              iconColor: Colors.green,
              onTap: () {
                controller.selectedWidget?.edit(
                    const Icon(Icons.star, size: 50, color: Colors.yellow));
              }),
          LindiStickerIcon(
              icon: Icons.crop_free,
              alignment: Alignment.bottomRight,
              iconColor: Colors.green,
              type: IconType.resize),
        ]);
  }

  // --- Drawing Action Methods ---
  void _startStroke(Offset offset) {
    // Only draw if sticker mode is NOT active
    if (_isStickerModeActive) return;
    _undoneStrokes.clear();
    final paint = Paint()
      ..color = selectedColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    setState(() {
      _currentStroke = [DrawingPoint(offset: offset, paint: paint)];
    });
  }

  void _updateStroke(Offset offset) {
    if (_currentStroke == null || _isStickerModeActive) return;
    final paint = Paint()
      ..color = selectedColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    setState(() {
      _currentStroke = List.from(_currentStroke!)
        ..add(DrawingPoint(offset: offset, paint: paint));
    });
  }

  void _endStroke() {
    if (_currentStroke == null || _isStickerModeActive) return;
    setState(() {
      if (_currentStroke!.isNotEmpty) {
        strokes.add(List.from(_currentStroke!));
      }
      _currentStroke = null;
    });
  }

  void _undo() {
    // Ensure we only undo drawing strokes, not sticker actions etc.
    // (This check is implicitly handled by the button disabling logic, but good practice)
    if (_isStickerModeActive) return;

    setState(() {
      if (strokes.isNotEmpty) {
        // 1. Get the stroke to be removed
        final removedStroke = strokes.last;
        // 2. Create a NEW list for strokes excluding the last one
        strokes = List.from(strokes)..removeLast();
        // 3. Create a NEW list for undoneStrokes adding the removed one
        _undoneStrokes = List.from(_undoneStrokes)..add(removedStroke);
      }
    });
  }

  void _redo() {
    if (_isStickerModeActive) return;

    setState(() {
      if (_undoneStrokes.isNotEmpty) {
        // 1. Get the stroke to be redone
        final redoneStroke = _undoneStrokes.last;
        // 2. Create a NEW list for strokes adding the redone one
        strokes = List.from(strokes)..add(redoneStroke);
        // 3. Create a NEW list for undoneStrokes excluding the last one
        _undoneStrokes = List.from(_undoneStrokes)..removeLast();
      }
    });
  }

  void _clearDrawing() {
    if (_isStickerModeActive) return;

    setState(() {
      // Assign NEW empty lists
      strokes = [];
      _undoneStrokes = [];
      _currentStroke = null; // Also clear any stroke currently being drawn
    });
  }

  // --- Build Method ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "Doodle Screen",
          style: TextStyle(
            fontSize: 23,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.only(left: 15),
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
            padding: const EdgeInsets.only(right: 15),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.green,
              child: IconButton(
                  onPressed: () {
                    captureAndNavigate();
                  },
                  icon: const Icon(
                    Icons.check,
                    size: 22,
                    color: Colors.white,
                  )),
            ),
          ),
        ],
      ),
      // Use a Stack to layer the different interaction modes
      body: Screenshot(
        controller: screenshotController,
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(top: 100, left: 15, right: 15),
              child: Image.asset("assets/images/6.png"),
            ),

            Center(
              child: Positioned(
                // top: _containerPaddingTop,
                left: _containerPaddingLeft,
                child: SizedBox(
                  width: _containerWidth,
                  height: _containerHeight,
                  child: LindiStickerWidget(
                    controller: controller,
                    child: IgnorePointer(
                      ignoring: _isStickerModeActive,
                      child: GestureDetector(
                        onPanStart: (details) =>
                            _startStroke(details.localPosition),
                        onPanUpdate: (details) =>
                            _updateStroke(details.localPosition),
                        onPanEnd: (details) => _endStroke(),
                        onTapDown: (details) =>
                            _startStroke(details.localPosition),
                        onTapUp: (details) => _endStroke(),
                        child: CustomPaint(
                          painter: DoodlePainter(
                            strokes: strokes,
                            currentStroke: _currentStroke,
                          ),
                          child: Container(color: Colors.transparent),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Bottom buttons (unchanged)
            Padding(
              padding: EdgeInsets.only(left: 15, bottom: 10),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.green,
                  child: IconButton(
                    onPressed: _clearDrawing,
                    icon: Icon(Icons.close, size: 22, color: Colors.white),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(right: 15, bottom: 10),
              child: Align(
                alignment: Alignment.bottomRight,
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.green,
                  child: IconButton(
                    onPressed: () {
                      // Convert current drawing to a sticker
                      if (strokes.isNotEmpty || _currentStroke != null) {
                        final recorder = PictureRecorder();
                        final canvas = Canvas(recorder);
                        final painter = DoodlePainter(
                          strokes: strokes,
                          currentStroke: _currentStroke,
                        );

                        painter.paint(
                            canvas, Size(_containerWidth, _containerHeight));
                        final picture = recorder.endRecording();

                        controller.add(
                          CustomPaint(
                            painter: _StickerPainter(picture),
                            size: Size(_containerWidth, _containerHeight),
                          ),
                        );

                        // Clear the current drawing
                      }
                    },
                    icon: Icon(Icons.check, size: 22, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          height: 150, // Fixed height
          width: double.infinity,
          color: Colors.grey, // Outer container color
          child: Column(
            children: [
              // --- Top Row (Basic, Magic, Animated) ---
              Container(
                height: 60,
                color: Colors.black, // Background for mode selection
                width: double.infinity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildBottomBarOption("Basic", 0),
                    _buildVerticalSeparator(),
                    _buildBottomBarOption("Magic", 1),
                    _buildVerticalSeparator(),
                    _buildBottomBarOption("Animated", 2),
                  ],
                ),
              ),

              Container(
                height: 90,
                color: Colors.black,
                child: Row(
                  children: [
                    // Show colors only if a relevant tab (e.g., Basic or Magic) is selected
                    if (_selectedBottomBarIndex == 0)
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.only(left: 10),
                          child: Row(
                            children: brushColors.map((color) {
                              return _buildColorBrush(color);
                            }).toList(),
                          ),
                        ),
                      ),
                    if (_selectedBottomBarIndex == 1)
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.only(left: 10),
                          child: Row(
                            children: brushColors1.map((color) {
                              return _buildColorBrush(color);
                            }).toList(),
                          ),
                        ),
                      ),
                    if (_selectedBottomBarIndex == 2)
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.only(left: 10),
                          child: Row(
                            children: brushColors2.map((color) {
                              return _buildColorBrush(color);
                            }).toList(),
                          ),
                        ),
                      ),

                    // Spacer if colors are hidden
                    if (!(_selectedBottomBarIndex == 0 ||
                        _selectedBottomBarIndex == 1 ||
                        _selectedBottomBarIndex == 2))
                      const Spacer(),

                    // --- Sticker Mode Toggle Button ---
                    _buildActionButton(
                      _isStickerModeActive
                          ? Icons.draw
                          : Icons.sticky_note_2_outlined,
                      () {
                        setState(() {
                          _isStickerModeActive = !_isStickerModeActive;
                          // Deselect sticker when switching out of sticker mode
                          if (!_isStickerModeActive) {
                            // controller.unselectWidget(); // Call your extension method or appropriate Lindi method if available
                          }
                          // Clear container selection
                          selectedIndex = null;
                        });
                      },
                      tooltip: _isStickerModeActive
                          ? 'Switch to Drawing/Selection'
                          : 'Switch to Sticker Mode',
                      isActive: _isStickerModeActive,
                    ),

                    // --- Standard Action Buttons ---
                    // 2. Update calls to pass null onPressed when in sticker mode
                    _buildActionButton(
                      Icons.undo,
                      // Only allow undo if NOT in sticker mode
                      _isStickerModeActive ? null : _undo,
                      tooltip: 'Undo Drawing',
                    ),
                    _buildActionButton(
                      Icons.redo,
                      // Only allow redo if NOT in sticker mode
                      _isStickerModeActive ? null : _redo,
                      tooltip: 'Redo Drawing',
                    ),
                    _buildActionButton(
                      Icons.delete_outline,
                      // Only allow clear if NOT in sticker mode
                      _isStickerModeActive ? null : _clearDrawing,
                      tooltip: 'Clear Drawing',
                    ),
                    const SizedBox(width: 10),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildBottomBarOption(String title, int index) {
    final bool isSelected = _selectedBottomBarIndex == index;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedBottomBarIndex = index;
          // When switching tabs, ensure sticker mode is OFF? Or keep it independent?
          // Let's keep it independent for now. User explicitly toggles sticker mode.
          // if (_isStickerModeActive) _isStickerModeActive = false;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 18,
            color: isSelected ? Colors.white : Colors.white60,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildVerticalSeparator() {
    return Container(
      height: 60,
      width: 1.5,
      color: Colors.white38,
    );
  }

  Widget _buildColorBrush(Color color) {
    bool isSelected = selectedColor == color;
    return GestureDetector(
      onTap: () {
        // Select color only if not in sticker mode
        if (!_isStickerModeActive) {
          setState(() {
            selectedColor = color;
          });
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 12.5),
        width: 35,
        height: 35,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            // Indicate disabled state if in sticker mode
            color: _isStickerModeActive
                ? Colors.grey
                : (isSelected ? Colors.orangeAccent : Colors.white54),
            width: isSelected && !_isStickerModeActive ? 3.0 : 1.5,
          ),
          boxShadow: isSelected && !_isStickerModeActive
              ? [
                  BoxShadow(
                      color: Colors.white.withOpacity(0.5),
                      blurRadius: 4,
                      spreadRadius: 1)
                ]
              : [],
        ),
        // Optionally add an overlay if sticker mode is active
        child: _isStickerModeActive
            ? Center(
                child: Icon(Icons.block,
                    color: Colors.black.withOpacity(0.5), size: 20))
            : null,
      ),
    );
  }

  Widget _buildActionButton(
      IconData icon, VoidCallback? onPressed, // Make onPressed nullable
      {String? tooltip,
      bool isActive = false}) {
    // Keep isActive for the sticker toggle
    final bool isEnabled = onPressed != null; // Check if enabled
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: IconButton(
        icon: Icon(icon),
        // Set color: grey if disabled, orange if active (sticker toggle), white otherwise
        color: !isEnabled
            ? Colors.white38 // Use a muted color when disabled
            : (isActive ? Colors.orangeAccent : Colors.white),
        iconSize: 28.0,
        onPressed: onPressed, // Pass the potentially null callback
        tooltip: tooltip,
      ),
    );
  }

  // --- Divider Builder Widgets ---
  Widget buildVerticalDivider(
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

  Widget buildHorizontalDivider(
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

// End _DoodleScreenState
class _StickerPainter extends CustomPainter {
  final Picture picture;

  _StickerPainter(this.picture);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPicture(picture);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
