import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

Future<List<dynamic>> loadStickers() async {
  try {
    DocumentSnapshot documentSnapshot = await FirebaseFirestore.instance
        .collection("appData1")
        .doc("json")
        .get();
    if (documentSnapshot.exists && documentSnapshot.data() != null) {
      String jsonString = documentSnapshot["stickers"];
      return jsonDecode(jsonString);
    } else {
      throw Exception('Document or field does not exist');
    }
  } catch (e) {
    print('Error loading stickers: $e');
    return [];
  }
}
