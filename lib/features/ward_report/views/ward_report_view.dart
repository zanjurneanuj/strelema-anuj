import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../home/models/ward_model.dart';
import '../../home/views/widgets/dashboard_card.dart';
import '../controllers/ward_report_controller.dart';

class WardReportView extends GetView<WardReportController> {
  const WardReportView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final client = controller.client;
      final ward = controller.ward;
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
                'Ward Report',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              if (client != null && ward != null)
                Text(
                  '${ward.name} · ${client.name}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textGrey,
                  ),
                ),
            ],
          ),
        ),
        body: ward == null
            ? const Center(
                child: Text(
                  'This ward is no longer available.',
                  style: TextStyle(color: AppColors.textGrey),
                ),
              )
            : _Body(ward: ward),
      );
    });
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.ward});

  final WardModel ward;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatTile(
                  label: 'Outreach',
                  value: '${ward.outreach}%',
                  color: ward.isBelowAverage
                      ? AppColors.error
                      : AppColors.success,
                  footer: TrendText(
                    text:
                        '${ward.isBelowAverage ? 'below' : 'above'} avg ${ward.constituencyAvg}%',
                    isUp: !ward.isBelowAverage,
                    isGood: !ward.isBelowAverage,
                    size: 10,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  label: 'Pending',
                  value: '${ward.pending}',
                  color: AppColors.warning,
                  footer: MutedText('${ward.overdue} > 7 days', size: 11),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  label: 'Resolved',
                  value: '${ward.resolved}',
                  color: AppColors.success,
                  footer: MutedText('${ward.resolutionRate}% rate', size: 11),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        DashboardCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(
                title: 'Issue categories',
                trailing: '${ward.grievanceTotal} grievances',
              ),
              const SizedBox(height: 6),
              for (var i = 0; i < ward.categories.length; i++)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              ward.categories[i].name,
                              style: const TextStyle(fontSize: 15),
                            ),
                          ),
                          Text(
                            '${ward.categories[i].percent}%',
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
                          value: ward.categories[i].percent / 100,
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
        ),
        const SizedBox(height: 14),
        DashboardCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle(
                title: 'Booth performance',
                trailing: 'Lowest reach first',
              ),
              const SizedBox(height: 4),
              for (final booth in ward.boothPerformance)
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.tile,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.secondary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Booth ${booth.booth} · ${booth.name}',
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${booth.reach}%',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.error,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warningLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${booth.open} open',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        DashboardCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Net sentiment · ${ward.sentimentWeeks.length} weeks',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TrendText(
                    text: ward.isImproving ? 'improving' : 'declining',
                    isUp: ward.isImproving,
                    isGood: ward.isImproving,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SentimentBars(values: ward.sentimentWeeks),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.trailing});

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        MutedText(trailing),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
    required this.footer,
  });

  final String label;
  final String value;
  final Color color;
  final Widget footer;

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
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          footer,
        ],
      ),
    );
  }
}

class _SentimentBars extends StatelessWidget {
  const _SentimentBars({required this.values});

  final List<int> values;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const SizedBox.shrink();
    final maxValue = values.reduce((a, b) => a > b ? a : b).clamp(1, 1000);
    return SizedBox(
      height: 90,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    height: 64 * values[i] / maxValue,
                    decoration: BoxDecoration(
                      color: i == values.length - 1
                          ? AppColors.success
                          : AppColors.successSoft,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 6),
                  MutedText('W${i + 1}', size: 10),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
