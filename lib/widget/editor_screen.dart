import 'package:flutter/material.dart';

class EditorScreen extends StatelessWidget {
  final List<Color> effectColors = [
    Colors.red,
    Colors.pink,
    Colors.cyan,
    Colors.lightBlue,
    Colors.orange,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar mock (you can skip this in an actual app)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: const [
                  Text("12:56 PM", style: TextStyle(color: Colors.white)),
                  Spacer(),
                  Icon(Icons.battery_full, color: Colors.white),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Main editable area
            Expanded(
              child: Center(
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.8,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color: Colors.grey,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(child: Text("Editable Area")),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  CircleAvatar(
                    backgroundColor: Colors.black54,
                    child: Icon(Icons.close, color: Colors.white),
                  ),
                  CircleAvatar(
                    backgroundColor: Colors.green,
                    child: Icon(Icons.check, color: Colors.white),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Tabs
            DefaultTabController(
              length: 3,
              child: Column(
                children: const [
                  TabBar(
                    tabs: [
                      Tab(text: "Basic"),
                      Tab(text: "Magic"),
                      Tab(text: "Animated"),
                    ],
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.grey,
                  ),
                ],
              ),
            ),

            // Horizontal effects list
            Container(
              height: 100,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: effectColors.length,
                itemBuilder: (context, index) {
                  return Container(
                    width: 60,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: effectColors[index],
                      borderRadius: BorderRadius.circular(12),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
