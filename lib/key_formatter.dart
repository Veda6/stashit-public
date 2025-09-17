/// Formats a metadata key string into a user-friendly title.
String formatKey(String key) {
  // 1. Get the last part of a dot-separated key (e.g., 'nutrition.calories' -> 'calories')
  String lastPart = key.split('.').last;

  // 2. Use a RegExp to split camelCase into separate words (e.g., 'prepTime' -> 'prep Time')
  final RegExp camelCase = RegExp(r'(?<=[a-z])(?=[A-Z])');
  String spaced = lastPart.replaceAll(camelCase, ' ');

  // 3. Capitalize the first letter and return
  if (spaced.isEmpty) return '';
  return spaced[0].toUpperCase() + spaced.substring(1);
}
