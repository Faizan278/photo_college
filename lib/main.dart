import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:photo_college/provider/imageprovider%20model.dart';
import 'package:photo_college/screen/import.dart';
import 'package:photo_college/widget/background_screen.dart';
import 'package:photo_college/widget/doodle_screen.dart';
import 'package:photo_college/widget/layout_screen.dart';
import 'package:photo_college/widget/sticker_screen.dart';
import 'package:photo_college/widget/text_screen.dart';
import 'package:photo_college/widget/texture_screen.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(MultiProvider(providers: [
    ChangeNotifierProvider(create: (context) => ImageProviderModel()),
    ChangeNotifierProvider(create: (context) => ImageProviderModel1()),
  ], child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  get bytes => null;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Design',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
        sliderTheme: SliderThemeData(
          showValueIndicator: ShowValueIndicator.always,
        ),
      ),
      routes: <String, WidgetBuilder>{
        '/': (_) => Import(
              capturedBytes: bytes,
            ),
        '/layout': (_) => LayoutScreen(),
        '/bg': (_) => BackgroundScreen(),
        '/text': (_) => TextScreen(),
        '/sticker': (_) => StickerScreen(),
        '/doodle': (_) => DoodleScreen(),
        '/texture': (_) => TextureScreen(),
      },
      initialRoute: '/',
    );
  }
}
