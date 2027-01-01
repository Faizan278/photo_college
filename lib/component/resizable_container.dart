import 'package:flutter/material.dart';
import 'package:flutter_resizable_container/flutter_resizable_container.dart';

import 'resizeable_divider.dart';

class Resizable extends StatefulWidget {
  const Resizable({
    super.key,
  });

  @override
  State<Resizable> createState() => ResizableState();
}

class ResizableState extends State<Resizable> {
  final controller = ResizableController();
  int? selectedindex;
  @override
  void initState() {
    super.initState();

    controller.addListener(() {
      // ... react to size change events
      final List<double> pixels = controller.pixels;
      print(pixels.join(', '));
    });
  }

  @override
  void dispose() {
    controller.dispose(); // don't forget to dispose your controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(
          "Resizable Container",
          style: TextStyle(fontSize: 23, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          SizedBox(
            height: 200,
          ),
          Center(
            child: Container(
                height: 350,
                width: 350,
                decoration: BoxDecoration(
                  color: Colors.blue,
                ),
                child: ResizableContainer(children: [
                  ResizableChild(
                    divider: ResizableDivider(
                      thickness: 2,
                      padding: 3,
                      color: Colors.blue,
                    ),
                    size: ResizableSize.expand(max: 250),
                    child: NavbarWidget(),
                  ),
                  const ResizableChild(
                    divider: ResizableDivider(
                        thickness: 2, padding: 3, color: Colors.yellow),
                    child: BodyWidget(),
                  ),
                  const ResizableChild(
                    size: ResizableSize.ratio(0.25, min: 100),
                    child: SidePanelWidget(),
                  ),
                ], direction: Axis.vertical)),
          ),
        ],
      ),
    );
  }
}
