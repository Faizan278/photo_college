import 'package:flutter/material.dart';
import 'package:flutter_resizable_container/flutter_resizable_container.dart';
import 'package:photo_college/provider/imageprovider%20model.dart';
import 'package:provider/provider.dart';

class NavbarWidget extends StatefulWidget {
  const NavbarWidget({super.key});

  @override
  State<NavbarWidget> createState() => _NavbarWidgetState();
}

class _NavbarWidgetState extends State<NavbarWidget> {
  late ImageProviderModel imageprovider;

  @override
  void initState() {
    super.initState();
    imageprovider = Provider.of<ImageProviderModel>(context, listen: false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      color: Colors.white,
      child: GestureDetector(
        onTap: () async {
          await imageprovider.pickImage("hexagon");
          setState(() {}); // Ensure UI refresh
        },
        child: Stack(
          children: [
            Consumer<ImageProviderModel>(
              builder: (context, imageProvider, child) {
                return imageProvider.hexagonImage != null
                    ? Image.file(
                        imageProvider.hexagonImage!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      )
                    : const Center(child: Text("Tap to pick an image"));
              },
            ),
            ResizableContainer(
              children: [
                ResizableChild(
                  divider: ResizableDivider(
                    padding: 3,
                    thickness: 4,
                    color: Colors.white,
                  ),
                  child: Text(""),
                ),
                ResizableChild(
                  divider: ResizableDivider(
                    thickness: 2,
                    padding: 3,
                    color: Colors.white,
                  ),
                  child: Text(""),
                ),
              ],
              direction: Axis.horizontal,
            ),
          ],
        ),
      ),
    );
  }
}

class BodyWidget extends StatelessWidget {
  const BodyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      color: Colors.red,
      child: Center(child: Text('BodyWidget')),
    );
  }
}

class SidePanelWidget extends StatelessWidget {
  const SidePanelWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      color: Colors.green,
      child: Center(child: Text('SidePanelWidget')),
    );
  }
}
