/// Recipe block returned only by GET /products/{idOrSlug} (§4.2, §7.2).
class Recipe {
  const Recipe({
    this.imageUrl,
    this.videoProvider,
    this.videoId,
    this.videoUrl,
    this.isShorts = false,
    this.stepsAr = const [],
    this.steps = const [],
  });

  factory Recipe.fromJson(Map<String, dynamic> json) => Recipe(
        imageUrl: json['imageUrl'] as String?,
        videoProvider: json['videoProvider'] as String?,
        videoId: json['videoId'] as String?,
        videoUrl: json['videoUrl'] as String?,
        isShorts: json['isShorts'] == true,
        stepsAr: _stringList(json['stepsAr']),
        steps: _stringList(json['steps']),
      );

  final String? imageUrl;
  final String? videoProvider;
  final String? videoId;
  final String? videoUrl;
  final bool isShorts;
  final List<String> stepsAr;
  final List<String> steps;

  List<String> stepsFor(bool isArabic) =>
      isArabic && stepsAr.isNotEmpty ? stepsAr : steps;

  static List<String> _stringList(Object? value) {
    if (value is List) {
      return value.map((e) => e.toString()).toList(growable: false);
    }
    return const [];
  }
}
