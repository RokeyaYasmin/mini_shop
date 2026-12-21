const double kContentMaxWidth = 1200;

int gridColumnsForWidth(double width) {
  if (width < 600) return 2;
  if (width < 900) return 3;
  return 4;
}

double gridChildAspectRatioForWidth(double width, [double textScale = 1.0]) {
  final int columns = gridColumnsForWidth(width);
  final double base = columns <= 2
      ? 0.62
      : columns == 3
      ? 0.68
      : 0.72;
  final double scaleAdjustment = (textScale - 1.0).clamp(0.0, 1.0) * 0.16;
  return base - scaleAdjustment;
}
