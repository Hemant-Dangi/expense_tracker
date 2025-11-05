// lib/widgets/charts/pie_chart_widget.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class PieChartWidget extends StatelessWidget {
  final Map<String, double> data;
  const PieChartWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text('No data'));
    }

    final total = data.values.fold(0.0, (s, v) => s + v);

    final colors = [
      Colors.blue,
      Colors.orange,
      Colors.green,
      Colors.purple,
      Colors.red,
      Colors.teal,
    ];

    final entries = data.entries.toList();
    int colorIndex = 0;

    final sections = entries.map((e) {
      final percent = (e.value / total) * 100;

      return PieChartSectionData(
        value: e.value,
        color: colors[colorIndex++ % colors.length],
        radius: 48,
        title: "${percent.toStringAsFixed(1)}%",
        showTitle: true,
        titleStyle: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          height: 165,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sections: sections,
                  centerSpaceRadius: 38,
                  startDegreeOffset: -90,
                  sectionsSpace: 2,
                  borderData: FlBorderData(show: false),
                ),
              ),

              // ✅ Replaced Total with static label
              const Text(
                "Percent\nDistribution",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // ✅ External Legends
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 6,
          children: List.generate(entries.length, (index) {
            final e = entries[index];
            final percent = (e.value / total) * 100;

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: colors[index % colors.length],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  "${e.key}: ${percent.toStringAsFixed(1)}%",
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }
}
