import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../models/client_model.dart';
import 'dashboard_card.dart';

class GrievancesCard extends StatelessWidget {
  const GrievancesCard({
    super.key,
    required this.client,
    required this.onViewDetails,
  });

  final ClientModel client;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardTitle(
            icon: Icons.description_outlined,
            iconColor: AppColors.success,
            title: 'Grievances',
            trailing: MutedText(
              '${Formatters.indianNumber(client.grievanceTotal)} total',
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _Count(
                  label: 'Resolved',
                  value: client.resolved,
                  color: AppColors.success,
                  valueColor: AppColors.textDark,
                ),
              ),
              Expanded(
                child: _Count(
                  label: 'Pending',
                  value: client.pending,
                  color: AppColors.warning,
                  valueColor: AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: client.resolved,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                flex: client.pending,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.warning,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${client.resolutionRate}% resolution rate',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${client.escalated} escalated > 7 days',
                style: const TextStyle(fontSize: 13, color: AppColors.error),
              ),
            ],
          ),
          CardLink(label: 'View grievance details', onTap: onViewDetails),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({
    required this.label,
    required this.value,
    required this.color,
    required this.valueColor,
  });

  final String label;
  final int value;
  final Color color;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          Formatters.indianNumber(value),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
