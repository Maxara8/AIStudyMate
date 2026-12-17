import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/dashboard_providers.dart';

/// Nedeljni napredak: procenat završenog i grafikon završenih zadataka po danima.
class WeeklyProgressCard extends StatelessWidget {
  const WeeklyProgressCard({super.key, required this.data});

  final DashboardData data;

  static const _days = ['Pon', 'Uto', 'Sre', 'Čet', 'Pet', 'Sub', 'Ned'];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final percent = (data.weeklyProgress * 100).round();
    final maxValue = data.completedPerDay.fold<int>(0, math.max);
    final maxY = math.max(maxValue, 3).toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Nedeljni napredak',
                      style: textTheme.titleMedium),
                ),
                Text(
                  '$percent%',
                  style: textTheme.titleMedium
                      ?.copyWith(color: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: data.weeklyProgress,
                minHeight: 10,
                backgroundColor: AppColors.primaryLight,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Završeno ove nedelje: ${data.completedThisWeek}  •  '
              'Preostalo sa rokom: ${data.dueThisWeek}',
              style: textTheme.bodyMedium?.copyWith(fontSize: 12),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 140,
              child: BarChart(
                BarChartData(
                  minY: 0,
                  maxY: maxY,
                  alignment: BarChartAlignment.spaceAround,
                  barTouchData: BarTouchData(enabled: false),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt().clamp(0, 6);
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              _days[index],
                              style: textTheme.bodyMedium
                                  ?.copyWith(fontSize: 11),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < 7; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: data.completedPerDay[i].toDouble(),
                            color: AppColors.primary,
                            width: 14,
                            borderRadius: BorderRadius.circular(6),
                            backDrawRodData: BackgroundBarChartRodData(
                              show: true,
                              toY: maxY,
                              color: AppColors.primaryLight,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}