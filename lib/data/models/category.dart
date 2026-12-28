/// Category item for Home and Menu (§2.2).
class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.slug,
    this.imageUrl,
  });

  factory CategoryItem.fromJson(Map<String, dynamic> json) => CategoryItem(
        id: (json['id'] ?? '').toString(),
        name: (json['name'] ?? '').toString(),
        nameAr: (json['nameAr'] ?? '').toString(),
        slug: (json['slug'] ?? '').toString(),
        imageUrl: json['imageUrl'] as String?,
      );

  final String id;
  final String name;
  final String nameAr;
  final String slug;
  final String? imageUrl;

  String displayName(bool isArabic) => isArabic
      ? (nameAr.isNotEmpty ? nameAr : name)
      : (name.isNotEmpty ? name : nameAr);
}
