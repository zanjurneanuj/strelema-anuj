import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../home/models/client_model.dart';
import '../../home/models/ward_model.dart';
import '../../home/views/widgets/client_avatar.dart';
import '../../home/views/widgets/dashboard_card.dart';
import '../../home/views/widgets/ward_list_widgets.dart';
import '../controllers/client_overview_controller.dart';

class ClientOverviewView extends GetView<ClientOverviewController> {
  const ClientOverviewView({super.key});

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
                'Client Overview',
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
                  _Profile(client: client),
                  const SizedBox(height: 14),
                  _Voters(client: client),
                  const SizedBox(height: 14),
                  _OutreachByPeriod(client: client),
                  const SizedBox(height: 14),
                  _WardOutreach(
                    wards: controller.wardsByOutreach,
                    onWardTap: controller.openWard,
                    onViewAll: controller.openAllWards,
                  ),
                ],
              ),
      );
    });
  }
}

class _Profile extends StatelessWidget {
  const _Profile({required this.client});

  final ClientModel client;

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Constituency', client.constituency),
      ('Region', client.region),
      ('Assembly Constituency No.', '${client.acNumber}'),
      ('District', client.district),
      ('Lok Sabha', client.lokSabha),
      ('Term', client.term),
    ];
    return DashboardCard(
      child: Column(
        children: [
          Row(
            children: [
              ClientAvatar(
                client: client,
                radius: 26,
                fontSize: 16,
                backgroundColor: AppColors.accent,
                textColor: AppColors.header,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      client.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${client.constituency}, ${client.region}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final row in rows) ...[
            const Divider(height: 20, color: AppColors.border),
            Row(
              children: [
                Expanded(
                  child: Text(
                    row.$1,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textGrey,
                    ),
                  ),
                ),
                Text(
                  row.$2,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Voters extends StatelessWidget {
  const _Voters({required this.client});

  final ClientModel client;

  @override
  Widget build(BuildContext context) {
    final firstTimeShare = client.totalVoters == 0
        ? 0.0
        : client.firstTimeVoters * 100 / client.totalVoters;
    final perBooth = client.booths == 0
        ? 0
        : (client.totalVoters / client.booths).round();
    final perWorker = client.fieldWorkers == 0
        ? 0
        : (client.totalVoters / client.fieldWorkers).round();
    final stats = [
      ('Total Voters', Formatters.indianNumber(client.totalVoters)),
      (
        'First-time Voters',
        '${Formatters.indianNumber(client.firstTimeVoters)} (${firstTimeShare.toStringAsFixed(1)}%)',
      ),
      ('Polling Booths', Formatters.indianNumber(client.booths)),
      ('Voters per Booth', Formatters.indianNumber(perBooth)),
      ('Field Workers', '${client.fieldWorkers}'),
      ('Voters per Worker', Formatters.indianNumber(perWorker)),
    ];
    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CardTitle(icon: Icons.how_to_vote_outlined, title: 'Voters'),
          const SizedBox(height: 12),
          for (var row = 0; row < stats.length; row += 2) ...[
            if (row > 0) const SizedBox(height: 8),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: StatBox(label: stats[row].$1, value: stats[row].$2),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StatBox(
                      label: stats[row + 1].$1,
                      value: stats[row + 1].$2,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Male ${client.genderMale}%',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textGrey,
                  ),
                ),
              ),
              Text(
                'Female ${100 - client.genderMale}%',
                style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                flex: client.genderMale,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                flex: 100 - client.genderMale,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OutreachByPeriod extends StatelessWidget {
  const _OutreachByPeriod({required this.client});

  final ClientModel client;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CardTitle(
            icon: Icons.groups_outlined,
            title: 'Voter Outreach',
            trailing: MutedText('7 / 30 / 90 days'),
          ),
          for (final period in MetricPeriod.values)
            if (client.metrics[period] case final metrics?) ...[
              const SizedBox(height: 14),
              _PeriodRow(label: period.label, metrics: metrics),
            ],
        ],
      ),
    );
  }
}

class _PeriodRow extends StatelessWidget {
  const _PeriodRow({required this.label, required this.metrics});

  final String label;
  final OutreachMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final isUp = metrics.change >= 0;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.tile,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${metrics.outreach.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(width: 6),
              TrendText(
                text: '${metrics.change.abs().toStringAsFixed(1)}%',
                isUp: isUp,
                isGood: isUp,
              ),
              const Spacer(),
              Text(
                'Target ${metrics.target}%',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: (metrics.outreach / 100).clamp(0.0, 1.0),
              minHeight: 6,
              color: AppColors.primary,
              backgroundColor: AppColors.track,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${Formatters.indianNumber(metrics.contacted)} contacted · '
            'Door-to-door ${metrics.doorToDoor}% · Calls/SMS ${metrics.calls}% · '
            'Events ${metrics.events}%',
            style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}

class _WardOutreach extends StatelessWidget {
  const _WardOutreach({
    required this.wards,
    required this.onWardTap,
    required this.onViewAll,
  });

  final List<WardModel> wards;
  final ValueChanged<WardModel> onWardTap;
  final VoidCallback onViewAll;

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
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: CardTitle(
              icon: Icons.map_outlined,
              title: 'Ward outreach',
              trailing: MutedText('Lowest first'),
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          for (final ward in wards) ...[
            InkWell(
              onTap: () => onWardTap(ward),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  ward.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text(
                                '${ward.outreach}%',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: ward.isBelowAverage
                                      ? AppColors.error
                                      : AppColors.success,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: ward.outreach / 100,
                              minHeight: 5,
                              color: ward.isBelowAverage
                                  ? AppColors.error
                                  : AppColors.success,
                              backgroundColor: AppColors.track,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${ward.isBelowAverage ? 'Below' : 'Above'} constituency avg ${ward.constituencyAvg}%',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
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
            ),
            const Divider(height: 1, color: AppColors.border),
          ],
          ViewAllWardsFooter(count: wards.length, onTap: onViewAll),
        ],
      ),
    );
  }
}
