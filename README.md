# Photo College

A photo collage and editing app built with Flutter, from 2025.

## Features

- Pick photos and place them in collage layouts
- Backgrounds and textures
- Stickers, loaded from Cloud Firestore
- Text with a choice of fonts and colours
- Freehand doodles
- Save the finished picture to the gallery

## Run it

The Firebase keys are not in this repository. Connect your own Firebase project first:

```
flutter pub get
flutterfire configure
flutter run
```

Needs Flutter with Dart 3.6 or newer. Stickers need a Firestore collection named `appData1`.

## Credits

Two packages are included in the source, with their licences: [flutter_resizable_container](https://github.com/andyhorn/flutter_resizable_container) and [resizable_widget](https://github.com/ibako/resizable_widget). Fonts and sample images belong to their owners.
