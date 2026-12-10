class ScenarioRequest {
  final String level;
  final List<String> interests;
  final List<String> goals;
  final int count;
  final List<String> avoidTitles;

  const ScenarioRequest({
    required this.level,
    required this.interests,
    required this.goals,
    this.count = 5,
    this.avoidTitles = const [],
  });
}

class Scenario {
  late String id;
  late String title;
  late String category;
  late String icon;
  late String description;
  late List<String> steps;
  late String level;
  late int estimatedMinutes;
  late int newWordsCount;

  Scenario.fromJSON(Map<String, dynamic> json, String levelName) {
    id = json['id'] ?? '';
    title = json['title'] ?? '';
    category = (json['category'] ?? '').toString().trim();
    icon = json['icon'] ?? 'chat';
    description = json['description'] ?? '';
    steps = (json['steps'] as List).map((step) => step.toString()).toList();
    level = levelName;
    estimatedMinutes = json['estimatedMinutes'] ?? 5;
    newWordsCount = json['newWordsCount'] ?? 3;
  }

  String get categoryLabel => category.isEmpty ? 'General' : category;
}
