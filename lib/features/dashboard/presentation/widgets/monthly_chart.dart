import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';

/// Saldo mensual, con valores negativos debajo del eje cero.
class MonthlyChart extends StatelessWidget {
  const MonthlyChart({super.key, required this.data});

  final List<MonthlyBalance> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const SizedBox(
        height: 220,
        child: Center(
          child: Text('Sin movimientos para el periodo seleccionado.'),
        ),
      );
    }
    final maxAbs = data.fold<double>(
      0,
      (value, item) => math.max(value, item.balance.abs()),
    );
    final bound = maxAbs == 0 ? 10.0 : maxAbs * 1.2;
    final theme = Theme.of(context);
    return SizedBox(
      height: 240,
      child: BarChart(
        key: const ValueKey('monthly-chart'),
        BarChartData(
          minY: -bound,
          maxY: bound,
          baselineY: 0,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(
              color: theme.dividerColor.withValues(alpha: 0.45),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 48,
                interval: bound / 3,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(
                    value.abs() >= 1000
                        ? '${(value / 1000).toStringAsFixed(1)}k'
                        : value.toStringAsFixed(0),
                    style: theme.textTheme.labelSmall,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 34,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= data.length) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      data[index].label,
                      style: theme.textTheme.labelSmall,
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < data.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: data[i].balance,
                    color: data[i].balance < 0
                        ? theme.colorScheme.error
                        : theme.colorScheme.primary,
                    width: data.length > 8 ? 12 : 20,
                    borderRadius: BorderRadius.vertical(
                      top: data[i].balance < 0
                          ? Radius.zero
                          : const Radius.circular(4),
                      bottom: data[i].balance < 0
                          ? const Radius.circular(4)
                          : Radius.zero,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
