import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../home/models/client_model.dart';
import '../../home/models/ward_model.dart';
import '../../home/views/widgets/dashboard_card.dart';
import '../controllers/grievance_details_controller.dart';
import 'widgets/saved_entries_card.dart';

class GrievanceDetailsView extends GetView<GrievanceDetailsController> {
  const GrievanceDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final client = controller.client;
      return Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          centerTitle: false,
          titleSpacing: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Grievance Details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              if (client != null)
                Text(
                  '${client.constituency} · ${client.name}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textGrey,
                  ),
                ),
            ],
          ),
        ),
        body: client == null
            ? const Center(
                child: Text(
                  'This client is no longer available.',
                  style: TextStyle(color: AppColors.textGrey),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _Summary(client: client),
                  const SizedBox(height: 14),
                  const SavedEntriesCard(),
                  const SizedBox(height: 14),
                  _Resolution(client: client),
                  const SizedBox(height: 14),
                  _Categories(
                    categories: controller.categories,
                    total: client.grievanceTotal,
                  ),
                  const SizedBox(height: 14),
                  _WardList(
                    wards: controller.wards,
                    filter: controller.filter.value,
                    onFilter: controller.setFilter,
                    onWardTap: controller.openWard,
                  ),
                ],
              ),
      );
    });
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.client});

  final ClientModel client;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Tile(
              label: 'Total',
              value: Formatters.indianNumber(client.grievanceTotal),
              color: AppColors.textDark,
              footer: '${client.newThisWeek} new this week',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _Tile(
              label: 'Pending',
              value: Formatters.indianNumber(client.pending),
              color: AppColors.warning,
              footer: '${client.escalated} > 7 days',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _Tile(
              label: 'Resolved',
              value: Formatters.indianNumber(client.resolved),
              color: AppColors.success,
              footer: '${client.resolutionRate}% rate',
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.value,
    required this.color,
    required this.footer,
  });

  final String label;
  final String value;
  final Color color;
  final String footer;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          MutedText(footer, size: 11),
        ],
      ),
    );
  }
}

class _Resolution extends StatelessWidget {
  const _Resolution({required this.client});

  final ClientModel client;

  @override
  Widget build(BuildContext context) {
    final faster = client.avgResolutionDelta <= 0;
    final moreThisWeek = client.newThisWeekDelta >= 0;
    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CardTitle(icon: Icons.timer_outlined, title: 'Resolution'),
          const SizedBox(height: 14),
          _Line(
            label: 'Average resolution time',
            value: '${Formatters.decimal(client.avgResolutionDays)} days',
            trend: TrendText(
              text:
                  '${Formatters.decimal(client.avgResolutionDelta.abs())} d ${faster ? 'faster' : 'slower'}',
              isUp: !faster,
              isGood: faster,
            ),
          ),
          const Divider(height: 24, color: AppColors.border),
          _Line(
            label: 'New this week',
            value: '${client.newThisWeek}',
            trend: TrendText(
              text: '${client.newThisWeekDelta.abs()} vs last week',
              isUp: moreThisWeek,
              isGood: moreThisWeek,
            ),
          ),
          const Divider(height: 24, color: AppColors.border),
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
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${client.resolutionRate}% resolved',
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
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, required this.trend});

  final String label;
  final String value;
  final Widget trend;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
        trend,
      ],
    );
  }
}

class _Categories extends StatelessWidget {
  const _Categories({required this.categories, required this.total});

  final List<CategoryShare> categories;
  final int total;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardTitle(
            icon: Icons.category_outlined,
            title: 'Issue categories',
            trailing: MutedText('${Formatters.indianNumber(total)} grievances'),
          ),
          if (categories.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: MutedText('No category data yet.', size: 13),
            ),
          for (var i = 0; i < categories.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          categories[i].name,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      Text(
                        '${categories[i].percent}%',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: categories[i].percent / 100,
                      minHeight: 6,
                      color: i == 0
                          ? AppColors.primary
                          : AppColors.primaryMuted,
                      backgroundColor: AppColors.track,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _WardList extends StatelessWidget {
  const _WardList({
    required this.wards,
    required this.filter,
    required this.onFilter,
    required this.onWardTap,
  });

  final List<WardModel> wards;
  final GrievanceWardFilter filter;
  final ValueChanged<GrievanceWardFilter> onFilter;
  final ValueChanged<WardModel> onWardTap;

  static const _filters = [
    (GrievanceWardFilter.all, 'All wards'),
    (GrievanceWardFilter.overdue, 'Overdue'),
    (GrievanceWardFilter.highPending, 'High pending'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CardTitle(
                  icon: Icons.map_outlined,
                  title: 'Ward-wise grievances',
                  trailing: MutedText('Most pending first'),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final option in _filters)
                      ChoiceChip(
                        label: Text(option.$2),
                        selected: filter == option.$1,
                        onSelected: (_) => onFilter(option.$1),
                        showCheckmark: false,
                        selectedColor: AppColors.primary,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: filter == option.$1
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: filter == option.$1
                              ? Colors.white
                              : AppColors.textGrey,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          if (wards.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: MutedText('No wards match this filter.', size: 13),
              ),
            ),
          for (final ward in wards) ...[
            _WardRow(ward: ward, onTap: () => onWardTap(ward)),
            if (ward != wards.last)
              const Divider(height: 1, color: AppColors.border),
          ],
        ],
      ),
    );
  }
}

class _WardRow extends StatelessWidget {
  const _WardRow({required this.ward, required this.onTap});

  final WardModel ward;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ward.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text.rich(
                    TextSpan(
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                      children: [
                        TextSpan(
                          text: '${ward.pending} pending',
                          style: const TextStyle(color: AppColors.warning),
                        ),
                        const TextSpan(text: ' · '),
                        TextSpan(
                          text: '${ward.overdue} overdue',
                          style: TextStyle(
                            color: ward.overdue > 0
                                ? AppColors.error
                                : AppColors.textMuted,
                          ),
                        ),
                        TextSpan(text: ' · ${ward.resolved} resolved'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 70,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${ward.resolutionRate}%',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: ward.resolutionRate / 100,
                      minHeight: 5,
                      color: AppColors.success,
                      backgroundColor: AppColors.track,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
