class Sticker {
  final List<Map<String, dynamic>> categories = [
    {"name": "Gift", "list": [], "locked": false},
    {"name": "StarFlag", "list": [], "locked": false},
    {"name": "Emoji", "list": [], "locked": false},
    {"name": "Molang", "list": [], "locked": false},
    {"name": "Star", "list": [], "locked": false},
    {"name": "Santa", "list": [], "locked": false},
    {"name": "Cake", "list": [], "locked": false},
    {"name": "Flower", "list": [], "locked": false},
    {"name": "Done", "list": [], "locked": false},
    {"name": "Joy", "list": [], "locked": false},
    {"name": "Hood", "list": [], "locked": false},
    {"name": "Heart", "list": [], "locked": false},
    {"name": "Tent", "list": [], "locked": false},
    {"name": "Heart", "list": [], "locked": false},
    {"name": "Kite", "list": [], "locked": false},
    {"name": "Arrow", "list": [], "locked": false},
    {"name": "Yes", "list": [], "locked": false},
    {"name": "Halloween", "list": [], "locked": false},
    {"name": "Skeleton", "list": [], "locked": false},
    {"name": "Love", "list": [], "locked": false},
    {"name": "Eyemask", "list": [], "locked": false},
    {"name": "Christmas", "list": [], "locked": false},
    {"name": "Swimming", "list": [], "locked": false},
    {"name": "Day", "list": [], "locked": false},
    {"name": "SnowFlake", "list": [], "locked": false},
    {"name": "Autumn", "list": [], "locked": false},
    {"name": "Text", "list": [], "locked": false},
    {"name": "Animal", "list": [], "locked": false},
    {"name": "Bubble", "list": [], "locked": false},
    {"name": "Firework", "list": [], "locked": false},
    {"name": "Party", "list": [], "locked": false},
  ];

  Sticker() {
    categories[0]["list"] = gift();
    categories[1]["list"] = starflag();
    categories[2]["list"] = emoji();
    categories[3]["list"] = molang();
    categories[4]["list"] = star();
    categories[5]["list"] = santa();
    categories[6]["list"] = cake();
    categories[7]["list"] = flower();
    categories[8]["list"] = done();
    categories[9]["list"] = joy();
    categories[10]["list"] = hood();
    categories[11]["list"] = tent();
    categories[12]["list"] = heart();
    categories[13]["list"] = kite();
    categories[14]["list"] = arrow();
    categories[15]["list"] = yes();
    categories[16]["list"] = halloween();
    categories[17]["list"] = skeleton();
    categories[18]["list"] = love();
    categories[19]["list"] = eyemask();
    categories[20]["list"] = christmas();
    categories[21]["list"] = swimming();
    categories[22]["list"] = day();
    categories[23]["list"] = snowflake();
    categories[24]["list"] = autumn();
    categories[25]["list"] = text();
    categories[26]["list"] = animal();
    categories[27]["list"] = bubble();
    categories[28]["list"] = firework();
    categories[29]["list"] = party();
  }

  List<List<String>> list() {
    return categories
        .map((category) => category["list"] as List<String>)
        .toList();
  }

  List<String> gift() =>
      List.generate(17, (index) => "assets/sticker/gift_${index + 1}.png");
  List<String> starflag() =>
      List.generate(13, (index) => "assets/sticker/starflag_${index + 1}.png");
  List<String> emoji() =>
      List.generate(12, (index) => "assets/sticker/emoji_${index + 1}.png");
  List<String> molang() =>
      List.generate(9, (index) => "assets/sticker/molang_${index + 1}.png");
  List<String> star() =>
      List.generate(16, (index) => "assets/sticker/star_${index + 1}.png");
  List<String> santa() =>
      List.generate(13, (index) => "assets/sticker/santa_${index + 1}.png");
  List<String> cake() =>
      List.generate(17, (index) => "assets/sticker/cake_${index + 1}.png");
  List<String> flower() =>
      List.generate(8, (index) => "assets/sticker/flower_${index + 1}.png");
  List<String> done() =>
      List.generate(12, (index) => "assets/sticker/done_${index + 1}.png");
  List<String> joy() =>
      List.generate(9, (index) => "assets/sticker/joy_${index + 1}.png");
  List<String> hood() =>
      List.generate(12, (index) => "assets/sticker/hood_${index + 1}.png");
  List<String> tent() =>
      List.generate(13, (index) => "assets/sticker/tent_${index + 1}.png");
  List<String> heart() =>
      List.generate(12, (index) => "assets/sticker/heart_${index + 1}.png");
  List<String> kite() =>
      List.generate(13, (index) => "assets/sticker/kite_${index + 1}.png");
  List<String> arrow() =>
      List.generate(22, (index) => "assets/sticker/arrow_${index + 1}.png");
  List<String> egg() =>
      List.generate(13, (index) => "assets/sticker/egg_${index + 1}.png");
  List<String> yes() =>
      List.generate(16, (index) => "assets/sticker/yes_${index + 1}.png");
  List<String> halloween() =>
      List.generate(13, (index) => "assets/sticker/halloween_${index + 1}.png");
  List<String> skeleton() =>
      List.generate(19, (index) => "assets/sticker/skeleton_${index + 1}.png");
  List<String> love() =>
      List.generate(15, (index) => "assets/sticker/love_${index + 1}.png");
  List<String> eyemask() =>
      List.generate(13, (index) => "assets/sticker/eyemask_${index + 1}.png");
  List<String> christmas() => List.generate(
      15, (index) => "assets/sticker/merrychirstmas_${index + 1}.png");
  List<String> swimming() =>
      List.generate(13, (index) => "assets/sticker/swimming_${index + 1}.png");
  List<String> day() =>
      List.generate(13, (index) => "assets/sticker/day_${index + 1}.png");
  List<String> snowflake() =>
      List.generate(13, (index) => "assets/sticker/snowflake_${index + 1}.png");
  List<String> autumn() =>
      List.generate(13, (index) => "assets/sticker/autumn_${index + 1}.png");
  List<String> text() =>
      List.generate(16, (index) => "assets/sticker/text_${index + 1}.png");
  List<String> animal() =>
      (List.generate(18, (index) => "assets/sticker/animal_${index + 1}.png"));
  List<String> bubble() =>
      (List.generate(13, (index) => "assets/sticker/bubble_${index + 1}.png"));
  List<String> firework() => (List.generate(
      13, (index) => "assets/sticker/firework_${index + 1}.png"));
  List<String> party() =>
      (List.generate(16, (index) => "assets/sticker/party_${index + 1}.png"));

  void unlockCategory(String categoryName) {
    final category = categories.firstWhere(
      (cat) => cat["name"] == categoryName,
      orElse: () => <String, dynamic>{},
    );
    if (category.isNotEmpty) {
      category["locked"] = true;
    }
  }
}
