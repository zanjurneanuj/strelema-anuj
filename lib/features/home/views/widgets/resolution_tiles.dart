import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../models/client_model.dart';
import 'dashboard_card.dart';

class ResolutionTiles extends StatelessWidget {
  const ResolutionTiles({super.key, required this.client});

  final ClientModel client;

  @override
  Widget build(BuildContext context) {
    final faster = client.avgResolutionDelta <= 0;
    final moreThisWeek = client.newThisWeekDelta >= 0;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Tile(
              label: 'Avg. resolution',
              value: '${Formatters.decimal(client.avgResolutionDays)} days',
              trend: TrendText(
                text:
                    '${Formatters.decimal(client.avgResolutionDelta.abs())} d ${faster ? 'faster' : 'slower'}',
                isUp: !faster,
                isGood: faster,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _Tile(
              label: 'New this week',
              value: '${client.newThisWeek}',
              trend: TrendText(
                text: '${client.newThisWeekDelta.abs()} vs last week',
                isUp: moreThisWeek,
                isGood: moreThisWeek,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.value, required this.trend});

  final String label;
  final String value;
  final Widget trend;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.trending_up,
                  size: 16,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textGrey,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          trend,
        ],
      ),
    );
  }
}
