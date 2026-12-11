import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../home/models/client_model.dart';
import '../../home/views/widgets/ward_list_widgets.dart';
import '../controllers/all_wards_controller.dart';

class AllWardsView extends GetView<AllWardsController> {
  const AllWardsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final client = controller.client;
      final wards = controller.wards;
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
                'All Wards',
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
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  _Totals(client: client),
                  const SizedBox(height: 12),
                  WardSearchBar(
                    controller: controller.searchController,
                    onChanged: (value) => controller.query.value = value,
                    onSortTap: () => showWardSortSheet(
                      current: () => controller.sort.value,
                      onSelected: controller.setSort,
                    ),
                  ),
                  const SizedBox(height: 12),
                  WardFilterChips(
                    selected: controller.filter.value,
                    onSelected: controller.setFilter,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: WardSortLine(sort: controller.sort.value),
                      ),
                      Text(
                        '${wards.length} of ${client.wards.length}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        const WardTableHeader(),
                        if (wards.isEmpty) const WardEmptyState(),
                        for (final ward in wards) ...[
                          if (ward != wards.first)
                            const Divider(height: 1, color: AppColors.border),
                          WardRow(
                            ward: ward,
                            onTap: () => controller.openWard(ward),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
      );
    });
  }
}

class _Totals extends StatelessWidget {
  const _Totals({required this.client});

  final ClientModel client;

  @override
  Widget build(BuildContext context) {
    final booths = client.wards.fold<int>(0, (sum, w) => sum + w.booths);
    final voters = client.wards.fold<int>(0, (sum, w) => sum + w.voters);
    final pending = client.wards.fold<int>(0, (sum, w) => sum + w.pending);
    final stats = [
      ('Wards', '${client.wards.length}', AppColors.textDark),
      ('Booths', Formatters.indianNumber(booths), AppColors.textDark),
      ('Voters', Formatters.lakhs(voters), AppColors.textDark),
      ('Pending', Formatters.indianNumber(pending), AppColors.warning),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (var i = 0; i < stats.length; i++) ...[
              if (i > 0)
                const VerticalDivider(width: 1, color: AppColors.border),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      stats[i].$2,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: stats[i].$3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      stats[i].$1,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
