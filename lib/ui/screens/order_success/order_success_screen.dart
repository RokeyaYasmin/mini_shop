import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/price_formatter.dart';

class OrderSuccessScreen extends StatefulWidget {
  const OrderSuccessScreen({
    super.key,
    required this.amountPaidInCents,
    required this.itemCount,
  });

  final int amountPaidInCents;
  final int itemCount;

  @override
  State<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends State<OrderSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _circleScale;
  late final Animation<double> _checkFade;
  late final Animation<double> _confettiProgress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _circleScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.6, curve: Curves.elasticOut),
    );
    _checkFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.45, 0.8, curve: Curves.easeIn),
    );
    _confettiProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.3, 1, curve: Curves.easeOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goHome() {
    Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) _goHome();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Order placed'),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 160,
                  height: 160,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (BuildContext context, Widget? child) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(160, 160),
                            painter: _ConfettiPainter(
                              progress: _confettiProgress.value,
                              colors: const [
                                AppColors.accent,
                                AppColors.inStock,
                                AppColors.star,
                              ],
                            ),
                          ),
                          ScaleTransition(
                            scale: _circleScale,
                            child: Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(
                                color: AppColors.inStock.withValues(
                                  alpha: 0.15,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: FadeTransition(
                                opacity: _checkFade,
                                child: const Icon(
                                  Icons.check_rounded,
                                  size: 48,
                                  color: AppColors.inStock,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Order placed!',
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Thanks for shopping with us. Your order is on its way.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        Expanded(
                          child: _InfoColumn(
                            label: 'Amount paid',
                            value: formatCents(widget.amountPaidInCents),
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 36,
                          color: theme.colorScheme.outlineVariant,
                        ),
                        Expanded(
                          child: _InfoColumn(
                            label: 'Items',
                            value: '${widget.itemCount}',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _goHome,
                    child: const Text('Continue shopping'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoColumn extends StatelessWidget {
  const _InfoColumn({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}

class _ConfettiDot {
  const _ConfettiDot({
    required this.angle,
    required this.distance,
    required this.size,
    required this.colorIndex,
  });

  final double angle;
  final double distance;
  final double size;
  final int colorIndex;
}

final List<_ConfettiDot> _confettiDots = List<_ConfettiDot>.generate(14, (
  int i,
) {
  final Random random = Random(i * 97);
  return _ConfettiDot(
    angle: random.nextDouble() * 2 * pi,
    distance: 50 + random.nextDouble() * 40,
    size: 3 + random.nextDouble() * 3,
    colorIndex: i % 3,
  );
});

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.progress, required this.colors});

  final double progress;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final double opacity = (1 - progress).clamp(0.0, 1.0);
    if (opacity <= 0 || progress <= 0) return;
    final Offset center = Offset(size.width / 2, size.height / 2);
    for (final _ConfettiDot dot in _confettiDots) {
      final double traveled = dot.distance * progress;
      final Offset offset =
          center + Offset(cos(dot.angle), sin(dot.angle)) * traveled;
      final Paint paint = Paint()
        ..color = colors[dot.colorIndex].withValues(alpha: opacity);
      canvas.drawCircle(offset, dot.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
