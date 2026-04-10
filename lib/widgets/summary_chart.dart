import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';

class SummaryChart extends StatelessWidget {
  final List<Expense> expenses;

  const SummaryChart({super.key, required this.expenses});

  List<BarChartGroupData> _createChartData(BuildContext context) {
    if (expenses.isEmpty) return [];

    // Group expenses by day of the week
    final today = DateTime.now();
    final List<BarChartGroupData> barGroups = [];
    final theme = Theme.of(context);

    // Get the last 7 days starting from today
    for (int i = 6; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      
      // Calculate total amount for that day
      double totalAmount = 0.0;
      for (var expense in expenses) {
        if (expense.date.year == day.year &&
            expense.date.month == day.month &&
            expense.date.day == day.day) {
          totalAmount += expense.amount;
        }
      }

      barGroups.add(
        BarChartGroupData(
          x: 6 - i, // Map -6 to 0 => 0 to 6
          barRods: [
            BarChartRodData(
              toY: totalAmount,
              color: theme.colorScheme.primary,
              width: 16,
              borderRadius: BorderRadius.circular(4),
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: _getMaxAmount() * 1.2, // Provide overhead
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
              ),
            ),
          ],
        ),
      );
    }
    return barGroups;
  }

  double _getMaxAmount() {
    double maxAmount = 0;
    final today = DateTime.now();
    for (int i = 0; i < 7; i++) {
      final day = today.subtract(Duration(days: i));
      double dailyTotal = 0;
      for (var expense in expenses) {
        if (expense.date.year == day.year && expense.date.month == day.month && expense.date.day == day.day) {
          dailyTotal += expense.amount;
        }
      }
      if (dailyTotal > maxAmount) maxAmount = dailyTotal;
    }
    return maxAmount == 0 ? 100 : maxAmount; // default if no expenses
  }

  @override
  Widget build(BuildContext context) {
    if (expenses.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: Text(
          'No data to show.',
          style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
        ),
      );
    }

    return Container(
      height: 200,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: _getMaxAmount() * 1.2,
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final day = DateTime.now().subtract(Duration(days: 6 - value.toInt()));
                  return Text(
                    DateFormat.E().format(day).substring(0, 1),
                    style: const TextStyle(fontSize: 12),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false), // Hide Y axis titles for cleaner look
            ),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: _createChartData(context),
        ),
      ),
    );
  }
}
