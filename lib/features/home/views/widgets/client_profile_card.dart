import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../models/client_model.dart';
import 'dashboard_card.dart';

class ClientProfileCard extends StatelessWidget {
  const ClientProfileCard({
    super.key,
    required this.client,
    required this.updatedLabel,
    required this.onViewAll,
  });

  final ClientModel client;
  final String updatedLabel;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final stats = [
      ('Total Voters', Formatters.indianNumber(client.totalVoters)),
      ('Polling Booths', Formatters.indianNumber(client.booths)),
      ('Wards', '${client.wardCount}'),
      ('Field Workers', '${client.fieldWorkers}'),
      ('First-time Voters', Formatters.indianNumber(client.firstTimeVoters)),
      ('Gender (M:F)', '${client.genderMale} : ${100 - client.genderMale}'),
    ];

    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardTitle(
            icon: Icons.account_balance_outlined,
            title: 'Client Profile',
            trailing: MutedText(updatedLabel),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              '${client.district} · ${client.lokSabha} · Term ${client.term}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13),
            ),
          ),
          const SizedBox(height: 12),
          for (var row = 0; row < 2; row++) ...[
            if (row > 0) const SizedBox(height: 8),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var col = 0; col < 3; col++) ...[
                    if (col > 0) const SizedBox(width: 8),
                    Expanded(
                      child: StatBox(
                        label: stats[row * 3 + col].$1,
                        value: stats[row * 3 + col].$2,
                        centered: true,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          CardLink(label: 'View all details', onTap: onViewAll),
        ],
      ),
    );
  }
}
