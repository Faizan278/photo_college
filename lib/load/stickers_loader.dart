class StickerLoader {
  final List<dynamic> _stickersData;

  StickerLoader(this._stickersData);

  List<String> getStickersByCategory(String category) {
    try {
      final categoryData = _stickersData.firstWhere(
        (element) => element['category'] == category,
        orElse: () => null,
      );

      if (categoryData != null && categoryData['stickers'] != null) {
        return List<String>.from(categoryData['stickers']);
      } else {
        throw Exception('Category not found or no stickers available');
      }
    } catch (e) {
      print('Error fetching stickers: $e');
      return [];
    }
  }
}
