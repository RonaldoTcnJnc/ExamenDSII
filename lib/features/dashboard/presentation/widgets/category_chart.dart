import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';

/// Distribución de egresos por categoría.
class CategoryChart extends StatelessWidget {
  const CategoryChart({super.key, required this.data});

  final List<CategoryTotal> data;

  static const _colors = <Color>[
    Color(0xff914b50),
    Color(0xffd8878d),
    Color(0xffb66b70),
    Color(0xffe4aaad),
    Color(0xff704047),
    Color(0xffc98b74),
  ];

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const SizedBox(
        height: 220,
        child: Center(child: Text('Sin gastos para el filtro seleccionado.')),
      );
    }
    final total = data.fold<double>(0, (sum, item) => sum + item.amount);
    return Column(
      children: [
        SizedBox(
          height: 210,
          child: PieChart(
            key: const ValueKey('category-chart'),
            PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 42,
              sections: [
                for (var i = 0; i < data.length; i++)
                  PieChartSectionData(
                    value: data[i].amount,
                    color: _colors[i % _colors.length],
                    radius: 62,
                    title: '${(data[i].amount / total * 100).round()}%',
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 14,
          runSpacing: 8,
          children: [
            for (var i = 0; i < data.length; i++)
              _LegendItem(
                color: _colors[i % _colors.length],
                label:
                    '${data[i].category} · ${data[i].amount.toStringAsFixed(2)}',
              ),
          ],
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Flexible(
        child: Text(label, style: Theme.of(context).textTheme.labelSmall),
      ),
    ],
  );
}
