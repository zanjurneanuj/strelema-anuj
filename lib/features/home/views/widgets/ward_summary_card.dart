import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../controllers/home_controller.dart';
import 'ward_list_widgets.dart';

class WardSummaryCard extends GetView<HomeController> {
  const WardSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Obx(() {
        final client = controller.selectedClient;
        if (client == null) return const SizedBox.shrink();
        final wards = controller.visibleWards;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Ward Summary Report',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${client.wards.length} wards · tap a ward for the detailed report',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: controller.openAllWards,
                        icon: const Icon(Icons.open_in_full, size: 16),
                        label: const Text('View all'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.border),
                          visualDensity: VisualDensity.compact,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  WardSearchBar(
                    controller: controller.wardSearchController,
                    onChanged: (value) => controller.wardQuery.value = value,
                    onSortTap: () => showWardSortSheet(
                      current: () => controller.wardSort.value,
                      onSelected: controller.setWardSort,
                    ),
                  ),
                  const SizedBox(height: 12),
                  WardFilterChips(
                    selected: controller.wardFilter.value,
                    onSelected: controller.setWardFilter,
                  ),
                  const SizedBox(height: 12),
                  WardSortLine(sort: controller.wardSort.value),
                  const SizedBox(height: 10),
                ],
              ),
            ),
            const WardTableHeader(),
            if (wards.isEmpty) const WardEmptyState(),
            for (final ward in wards) ...[
              WardRow(ward: ward, onTap: () => controller.openWard(ward)),
              const Divider(height: 1, color: AppColors.border),
            ],
            ViewAllWardsFooter(
              count: client.wards.length,
              onTap: controller.openAllWards,
            ),
          ],
        );
      }),
    );
  }
}
