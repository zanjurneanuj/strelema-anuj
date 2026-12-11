import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../models/client_model.dart';
import 'dashboard_card.dart';

class SentimentCard extends StatelessWidget {
  const SentimentCard({super.key, required this.client});

  final ClientModel client;

  @override
  Widget build(BuildContext context) {
    final total = client.sentimentTotal == 0 ? 1 : client.sentimentTotal;
    final slices = [
      ('Positive', client.positive, AppColors.success),
      ('Neutral', client.neutral, AppColors.neutral),
      ('Negative', client.negative, AppColors.error),
    ];
    final positivePercent = (client.positive * 100 / total).round();

    return DashboardCard(
      child: Column(
        children: [
          CardTitle(
            icon: Icons.sentiment_satisfied_alt_outlined,
            iconColor: AppColors.secondary,
            title: 'Citizen Sentiment',
            trailing: MutedText(
              'n = ${Formatters.indianNumber(client.sentimentTotal)}',
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: CustomPaint(
                  painter: _DonutPainter(
                    slices
                        .map((s) => (s.$2 / total, s.$3))
                        .toList(growable: false),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$positivePercent%',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                        const Text(
                          'positive',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  children: [
                    for (final slice in slices)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: slice.$3,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                slice.$1,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                            Text(
                              '${(slice.$2 * 100 / total).round()}%',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(
                              width: 40,
                              child: Text(
                                '${slice.$2}',
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.slices);

  final List<(double, Color)> slices;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 14.0;
    const gap = 0.04;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    var start = -math.pi / 2;
    for (final (fraction, color) in slices) {
      final sweep = fraction * 2 * math.pi;
      if (sweep > gap) {
        canvas.drawArc(
          rect,
          start + gap / 2,
          sweep - gap,
          false,
          paint..color = color,
        );
      }
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      !listEquals(oldDelegate.slices, slices);
}
