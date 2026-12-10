import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../state/finance_provider.dart';
import '../theme/app_theme.dart';

class TrendChartCard extends StatelessWidget {
  const TrendChartCard({super.key});

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final spots = finance.trendSpots;
    final labels = finance.trendLabels;
    final double maxY = spots.isEmpty
        ? 200000.0
        : spots
            .reduce((a, b) => a > b ? a : b)
            .clamp(1.0, double.infinity)
            .toDouble();
    final double interval =
        (maxY / 2).ceilToDouble().clamp(1.0, double.infinity).toDouble();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryGradientEnd],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tren Keuangan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${finance.range.label} • ${_rangeLabel(finance)}',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              _RangeDropdown(
                value: finance.range,
                onChanged: (r) => context.read<FinanceProvider>().setRange(r),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: LineChart(_chartData(spots, labels, interval)),
          ),
        ],
      ),
    );
  }

  LineChartData _chartData(
      List<double> values, List<String> labels, double interval) {
    final step = (labels.length / 7).ceil().clamp(1, labels.length);
    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: interval,
        getDrawingHorizontalLine: (value) => FlLine(
          color: Colors.white24,
          strokeWidth: 1,
          dashArray: [6, 4],
        ),
      ),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: interval,
            reservedSize: 44,
            getTitlesWidget: (value, meta) {
              if (value == 0) return const SizedBox.shrink();
              return Text(
                '${(value / 1000).round()}K',
                style: const TextStyle(color: Colors.white70, fontSize: 10),
              );
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            getTitlesWidget: (value, meta) {
              final i = value.toInt();
              if (i < 0 || i >= labels.length || i % step != 0) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  labels[i],
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                ),
              );
            },
          ),
        ),
      ),
      extraLinesData: ExtraLinesData(
        horizontalLines: [
          HorizontalLine(y: 0, color: AppColors.expense, strokeWidth: 2),
        ],
      ),
      lineBarsData: [
        LineChartBarData(
          spots: [
            for (int i = 0; i < values.length; i++)
              FlSpot(i.toDouble(), values[i]),
          ],
          isCurved: true,
          color: AppColors.chartLine,
          barWidth: 3,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: AppColors.chartLine.withOpacity(0.2),
          ),
        ),
      ],
    );
  }
}

String _rangeLabel(FinanceProvider finance) {
  final now = DateTime.now();
  final start = switch (finance.range) {
    DateRange.week => now.subtract(const Duration(days: 6)),
    DateRange.month => now.subtract(const Duration(days: 29)),
    DateRange.quarter => now.subtract(const Duration(days: 89)),
  };
  return '${DateFormat('dd MMM', 'id').format(start)} - ${DateFormat('dd MMM yyyy', 'id').format(now)}';
}

class _RangeDropdown extends StatelessWidget {
  final DateRange value;
  final ValueChanged<DateRange> onChanged;

  const _RangeDropdown({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<DateRange>(
          value: value,
          isDense: true,
          dropdownColor: AppColors.primary,
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white),
          style: const TextStyle(color: Colors.white, fontSize: 12),
          items: DateRange.values
              .map((r) => DropdownMenuItem(
                    value: r,
                    child: Text(r.label,
                        style: const TextStyle(color: Colors.white)),
                  ))
              .toList(),
          onChanged: (r) {
            if (r != null) onChanged(r);
          },
        ),
      ),
    );
  }
}
