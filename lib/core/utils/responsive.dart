int gridColumnsForWidth(double width) {
  if (width < 600) return 2;
  if (width < 900) return 3;
  return 4;
}

double gridChildAspectRatioForWidth(double width) {
  final int columns = gridColumnsForWidth(width);
  if (columns <= 2) return 0.62;
  if (columns == 3) return 0.68;
  return 0.72;
}
