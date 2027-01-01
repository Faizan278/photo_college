import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:photo_college/model/thumbnail.dart';
import 'package:photo_college/model/thumbnails.dart';
import 'package:photo_college/screen/import.dart';
import 'package:photo_college/widget/gesture_detector_widget.dart';
import 'package:screenshot/screenshot.dart';

class Thumbnail1 extends StatefulWidget {
  final String assets;

  const Thumbnail1({super.key, required this.assets});

  @override
  State<Thumbnail1> createState() => _Thumbnail1State();
}

class _Thumbnail1State extends State<Thumbnail1> {
  int index = 0;
  int? selectedindex;
  late List<Thumbnail> thumbnails = [];
  ScreenshotController screenshotController = ScreenshotController();
  @override
  void initState() {
    super.initState();
    thumbnails = Thumbnails().list().cast<Thumbnail>();
  }

  Future<void> _captureAndNavigate() async {
    try {
      if (selectedindex == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Please select an image first")),
          );
        }
        return;
      }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey,
      appBar: AppBar(
        backgroundColor: Colors.orange,
        leading: Padding(
          padding: EdgeInsets.only(left: 15),
          child: CircleAvatar(
            backgroundColor: Colors.black,
            radius: 15,
            child: CloseButton(
              onPressed: () {
                Navigator.pop(context);
              },
              color: Colors.white,
            ),
          ),
        ),
        title: Text(
          "Thumbnail",
          style: TextStyle(
              fontSize: 23, color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 15),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.black,
              child: IconButton(
                  onPressed: () {
                    _captureAndNavigate();
                  },
                  icon: Icon(
                    Icons.check,
                    size: 22,
                    color: Colors.white,
                  )),
            ),
          )
        ],
      ),
      body: Screenshot(
        controller: screenshotController, // Use the same controller instance
        child: Padding(
          padding: EdgeInsets.only(left: 30, right: 30),
          child: Center(
            child: GestureDetectorWidget(
              child: selectedindex != null
                  ? Image.asset(thumbnails[selectedindex!].assets)
                  : const Text(""),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          height: MediaQuery.of(context).size.height * 0.08,
          width: double.infinity,
          color: Colors.yellow,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              SizedBox(
                height: 55,
                child: ListView.builder(
                  itemCount: Thumbnails().list().length,
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    Thumbnail thumbnail = Thumbnails().list()[index];
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedindex = index;
                        });
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Container(
                          height: 65,
                          width: 70,
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: selectedindex == index
                                    ? Colors.cyan
                                    : Colors.transparent),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: Image.asset(
                              thumbnail.assets,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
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
}
