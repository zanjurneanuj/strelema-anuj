import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../new_entry/views/new_entry_view.dart';
import '../../sync_queue/views/sync_queue_view.dart';
import '../controllers/home_controller.dart';
import '../models/client_model.dart';
import 'widgets/client_profile_card.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/grievances_card.dart';
import 'widgets/home_drawer.dart';
import 'widgets/key_metrics_section.dart';
import 'widgets/resolution_tiles.dart';
import 'widgets/section_tabs.dart';
import 'widgets/sentiment_card.dart';
import 'widgets/ward_summary_card.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      drawer: const HomeDrawer(),
      body: Obx(() {
        switch (controller.tabIndex.value) {
          case 0:
            return const _Dashboard();
          case 1:
            return const NewEntryView();
          default:
            return const SyncQueueView();
        }
      }),
      bottomNavigationBar: Obx(
        () => NavigationBar(
          backgroundColor: Colors.white,
          indicatorColor: AppColors.selectedRow,
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              fontSize: 12,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: states.contains(WidgetState.selected)
                  ? AppColors.primary
                  : AppColors.textGrey,
            ),
          ),
          selectedIndex: controller.tabIndex.value,
          onDestinationSelected: controller.onTabSelected,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view, color: AppColors.primary),
              label: 'Dashboard',
            ),
            const NavigationDestination(
              icon: Icon(Icons.add_box_outlined),
              selectedIcon: Icon(Icons.add_box, color: AppColors.primary),
              label: 'New Entry',
            ),
            NavigationDestination(
              icon: _SyncIcon(count: controller.pendingSync.value),
              selectedIcon: _SyncIcon(
                count: controller.pendingSync.value,
                color: AppColors.primary,
              ),
              label: 'Sync Queue',
            ),
          ],
        ),
      ),
    );
  }
}

class _Dashboard extends GetView<HomeController> {
  const _Dashboard();

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Stack(
        children: [
          _scrollView(),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: topInset,
            child: const ColoredBox(color: AppColors.header),
          ),
        ],
      ),
    );
  }

  Widget _scrollView() {
    return RefreshIndicator(
      onRefresh: controller.refreshData,
      color: AppColors.primary,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          const SliverToBoxAdapter(child: DashboardHeader()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            sliver: SliverToBoxAdapter(
              child: Obx(() {
                final client = controller.selectedClient;
                if (controller.isLoading.value && client == null) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  );
                }
                if (client == null) {
                  return _DashboardError(
                    message:
                        controller.errorMessage.value ?? 'No client data yet.',
                    onRetry: controller.retry,
                  );
                }
                final section = controller.section.value;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTabs(
                      selected: section,
                      onChanged: controller.selectSection,
                      tabs: [
                        const SectionTab(Icons.insights_outlined, 'Overview'),
                        const SectionTab(
                          Icons.report_problem_outlined,
                          'Grievances',
                        ),
                        SectionTab(
                          Icons.map_outlined,
                          'Wards',
                          badge: '${client.wards.length}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    RepaintBoundary(
                      child: KeyedSubtree(
                        key: ValueKey(section),
                        child: switch (section) {
                          0 => _OverviewSection(client: client),
                          1 => _GrievancesSection(client: client),
                          _ => const WardSummaryCard(),
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _footerText(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

String _footerText() {
  final controller = Get.find<HomeController>();
  if (controller.isLive.value) {
    return 'Live data · also saved for offline viewing · pull to refresh';
  }
  final error = controller.errorMessage.value;
  final prefix = error == null ? '' : '$error\n';
  if (controller.isBundled.value) {
    return '${prefix}Showing sample data bundled with the app · it will update once you are online';
  }
  return '${prefix}Showing cached data · changes sync when you are back online · pull to refresh';
}

class _DashboardError extends StatelessWidget {
  const _DashboardError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 64),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 48,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textGrey, fontSize: 14),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, color: AppColors.primary),
            label: const Text(
              'Try again',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewSection extends GetView<HomeController> {
  const _OverviewSection({required this.client});

  final ClientModel client;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClientProfileCard(
            client: client,
            updatedLabel: controller.updatedLabel,
            onViewAll: controller.openClientOverview,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Key Metrics',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              PeriodToggle(
                value: controller.period.value,
                onChanged: controller.setPeriod,
              ),
            ],
          ),
          const SizedBox(height: 12),
          VoterOutreachCard(
            metrics: client.metricsFor(controller.period.value),
          ),
        ],
      ),
    );
  }
}

class _GrievancesSection extends GetView<HomeController> {
  const _GrievancesSection({required this.client});

  final ClientModel client;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GrievancesCard(
          client: client,
          onViewDetails: controller.openGrievances,
        ),
        const SizedBox(height: 12),
        ResolutionTiles(client: client),
        const SizedBox(height: 12),
        SentimentCard(client: client),
      ],
    );
  }
}

class _SyncIcon extends StatelessWidget {
  const _SyncIcon({required this.count, this.color});

  final int count;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: count > 0,
      backgroundColor: AppColors.error,
      label: Text(count > 99 ? '99+' : '$count'),
      child: Icon(Icons.sync, color: color),
    );
  }
}
