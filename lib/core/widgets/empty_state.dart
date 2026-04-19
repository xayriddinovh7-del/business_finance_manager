import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        padding: EdgeInsets.all(compact ? 32 : 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _IconContainer(icon: icon, compact: compact),
            SizedBox(height: compact ? 20 : 28),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              description,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.6,
                  ),
            ),
            if (actionLabel != null) ...[
              SizedBox(height: compact ? 24 : 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(actionLabel!),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
              if (secondaryActionLabel != null) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onSecondaryAction,
                    child: Text(secondaryActionLabel!),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _IconContainer extends StatelessWidget {
  const _IconContainer({required this.icon, required this.compact});

  final IconData icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 64.0 : 88.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: const Color(0xFF334155)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary500.withOpacity(0.08),
            blurRadius: 32,
            spreadRadius: 8,
          ),
        ],
      ),
      child: Icon(
        icon,
        size: size * 0.45,
        color: AppColors.primary400,
      ),
    );
  }
}

class OnboardingBanner extends StatelessWidget {
  const OnboardingBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary500.withOpacity(0.12),
            AppColors.primary700.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary500.withOpacity(0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary500.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.rocket_launch_rounded,
                  color: AppColors.primary400,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Xush kelibsiz, FinanceIQ-ga!',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Moliyaviy monitoring tizimingiz tayyor.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.primary400,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const _StepList(),
        ],
      ),
    );
  }
}

class _StepList extends StatelessWidget {
  const _StepList();

  static const _steps = [
    (
      icon: Icons.category_rounded,
      label: "Kategoriyalarni sozlang",
      done: true,
    ),
    (
      icon: Icons.smart_toy_rounded,
      label: "Telegram botni ulang: @FinanceIQ_bot",
      done: false,
    ),
    (
      icon: Icons.add_circle_outline_rounded,
      label: "Birinchi tranzaksiyani qo'shing",
      done: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _steps.map((step) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: step.done
                      ? AppColors.primary500.withOpacity(0.2)
                      : AppColors.bgElevated,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: step.done
                        ? AppColors.primary500
                        : const Color(0xFF334155),
                  ),
                ),
                child: step.done
                    ? const Icon(Icons.check_rounded,
                        size: 12, color: AppColors.primary400)
                    : null,
              ),
              const SizedBox(width: 10),
              Icon(
                step.icon,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  step.label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: step.done
                            ? AppColors.textTertiary
                            : AppColors.textSecondary,
                        decoration: step.done
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
