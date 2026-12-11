import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../models/client_model.dart';
import 'dashboard_card.dart';

class PeriodToggle extends StatelessWidget {
  const PeriodToggle({super.key, required this.value, required this.onChanged});

  final MetricPeriod value;
  final ValueChanged<MetricPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.track,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final period in MetricPeriod.values)
            GestureDetector(
              onTap: () => onChanged(period),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: period == value ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  period.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: period == value
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: period == value
                        ? AppColors.textDark
                        : AppColors.textGrey,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class VoterOutreachCard extends StatelessWidget {
  const VoterOutreachCard({super.key, required this.metrics});

  final OutreachMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final isUp = metrics.change >= 0;
    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardTitle(
            icon: Icons.groups_outlined,
            title: 'Voter Outreach',
            trailing: Container(
              padding: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: isUp ? AppColors.successLight : AppColors.errorLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TrendText(
                text: '${metrics.change.abs().toStringAsFixed(1)}%',
                isUp: isUp,
                isGood: isUp,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${metrics.outreach.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'of voters reached',
                style: TextStyle(fontSize: 13, color: AppColors.textGrey),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _TargetBar(
            value: metrics.outreach,
            target: metrics.target.toDouble(),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${Formatters.indianNumber(metrics.contacted)} contacted',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textGrey,
                  ),
                ),
              ),
              Text(
                'Target ${metrics.target}%',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatBox(
                  value: '${metrics.doorToDoor}%',
                  label: 'Door-to-door',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatBox(value: '${metrics.calls}%', label: 'Calls/SMS'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatBox(value: '${metrics.events}%', label: 'Events'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TargetBar extends StatelessWidget {
  const _TargetBar({required this.value, required this.target});

  final double value;
  final double target;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return SizedBox(
          height: 16,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.track,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                height: 8,
                width: width * (value.clamp(0, 100) / 100),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Positioned(
                left: width * (target.clamp(0, 100) / 100) - 2,
                child: Container(
                  width: 4,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
