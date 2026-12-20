import 'package:equatable/equatable.dart';

class Category extends Equatable {
  const Category({required this.slug, required this.name});

  factory Category.fromJson(dynamic json) {
    if (json is String) {
      return Category(slug: json, name: json);
    }
    final Map<String, dynamic> map = json as Map<String, dynamic>;
    return Category(
      slug: map['slug'] as String? ?? '',
      name: map['name'] as String? ?? '',
    );
  }

  final String slug;
  final String name;

  @override
  List<Object?> get props => [slug, name];
}
