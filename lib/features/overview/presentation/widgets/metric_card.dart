import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/currency_formatter.dart';

class MetricCard extends StatefulWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.amount,
    required this.icon,
    required this.gradient,
    required this.iconBg,
    this.changePercent,
    this.changeSuffix,
    this.isLoading = false,
  });

  final String label;
  final double amount;
  final IconData icon;
  final LinearGradient gradient;
  final Color iconBg;
  final double? changePercent;
  final String? changeSuffix;
  final bool isLoading;

  @override
  State<MetricCard> createState() => _MetricCardState();
}

class _MetricCardState extends State<MetricCard>
    with SingleTickerProviderStateMixin {
  bool _hovered = false;
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: AppConstants.animationNormal,
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _hovered
                ? const Color(0xFF334155)
                : const Color(0xFF1E293B),
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  )
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: widget.isLoading
              ? _ShimmerContent(controller: _shimmerController)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _IconBox(
                          icon: widget.icon,
                          gradient: widget.gradient,
                          bg: widget.iconBg,
                        ),
                        const Spacer(),
                        if (widget.changePercent != null)
                          _ChangeBadge(percent: widget.changePercent!),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      widget.label,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: AppColors.textTertiary,
                            letterSpacing: 0.3,
                          ),
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        CurrencyFormatter.formatCompact(widget.amount),
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.5,
                            ),
                      ),
                    ),
                    if (widget.changePercent != null) ...[
                      const SizedBox(height: 8),
                      _ChangeLabel(
                        percent: widget.changePercent!,
                        suffix: widget.changeSuffix ?? 'o\'tgan oyga nisbatan',
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({
    required this.icon,
    required this.gradient,
    required this.bg,
  });

  final IconData icon;
  final LinearGradient gradient;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: bg.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 24),
    );
  }
}

class _ChangeBadge extends StatelessWidget {
  const _ChangeBadge({required this.percent});

  final double percent;

  bool get _isPositive => percent >= 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _isPositive ? AppColors.successBg : AppColors.dangerBg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _isPositive
                ? Icons.trending_up_rounded
                : Icons.trending_down_rounded,
            size: 12,
            color: _isPositive ? AppColors.success : AppColors.danger,
          ),
          const SizedBox(width: 3),
          Text(
            CurrencyFormatter.formatChange(percent),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: _isPositive ? AppColors.success : AppColors.danger,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _ChangeLabel extends StatelessWidget {
  const _ChangeLabel({required this.percent, required this.suffix});

  final double percent;
  final String suffix;

  bool get _isPositive => percent >= 0;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          _isPositive ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
          size: 12,
          color: _isPositive ? AppColors.success : AppColors.danger,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            '${CurrencyFormatter.formatChange(percent)} $suffix',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textTertiary,
                ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _ShimmerContent extends StatelessWidget {
  const _ShimmerContent({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ShimmerBox(width: 48, height: 48, radius: 14),
            SizedBox(height: 20),
            _ShimmerBox(width: 80, height: 12, radius: 4),
            SizedBox(height: 8),
            _ShimmerBox(width: 140, height: 28, radius: 6),
            SizedBox(height: 8),
            _ShimmerBox(width: 100, height: 10, radius: 4),
          ],
        );
      },
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox({
    required this.width,
    required this.height,
    required this.radius,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
