String formatCategoryLabel(String slug) {
  if (slug.isEmpty) return slug;
  return slug
      .split('-')
      .where((String part) => part.isNotEmpty)
      .map((String part) => part[0].toUpperCase() + part.substring(1))
      .join(' ');
}
