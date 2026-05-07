import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/meal_provider.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MealProvider>();
    final weeklyData = provider.getWeeklyData();
    final goal = provider.goal;
    final todayTotals = provider.todayTotals;
    final achievementPct = ((todayTotals['calories']! / goal.targetCalories) * 100).clamp(0.0, 100.0);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Analytics', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF4CAF82),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Goal Achievement
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Today\'s Goal Achievement', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: Stack(
                          children: [
                            Center(
                              child: SizedBox(
                                width: 80,
                                height: 80,
                                child: CircularProgressIndicator(
                                  value: achievementPct / 100,
                                  strokeWidth: 8,
                                  backgroundColor: Colors.grey.shade200,
                                  color: achievementPct >= 90 ? Colors.green : achievementPct >= 50 ? Colors.orange : Colors.red,
                                ),
                              ),
                            ),
                            Center(
                              child: Text('${achievementPct.toInt()}%',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _GoalRow('Calories', todayTotals['calories']!, goal.targetCalories, 'kcal'),
                            _GoalRow('Protein', todayTotals['protein']!, goal.targetProtein, 'g'),
                            _GoalRow('Carbs', todayTotals['carbs']!, goal.targetCarbs, 'g'),
                            _GoalRow('Fats', todayTotals['fats']!, goal.targetFats, 'g'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Weekly bar chart
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Weekly Calorie Trend', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text('Goal: ${goal.targetCalories.toInt()} kcal/day', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 180,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: (goal.targetCalories * 1.3),
                        barGroups: weeklyData.asMap().entries.map((e) {
                          final calories = e.value['calories'] as double;
                          return BarChartGroupData(
                            x: e.key,
                            barRods: [
                              BarChartRodData(
                                toY: calories == 0 ? 0.5 : calories,
                                color: calories >= goal.targetCalories
                                    ? Colors.red.shade400
                                    : const Color(0xFF4CAF82),
                                width: 20,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ],
                          );
                        }).toList(),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final date = weeklyData[value.toInt()]['date'] as DateTime;
                                return Text(DateFormat('E').format(date), style: const TextStyle(fontSize: 11));
                              },
                            ),
                          ),
                        ),
                        gridData: FlGridData(
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (_) => FlLine(color: Colors.grey.shade200),
                        ),
                        extraLinesData: ExtraLinesData(
                          horizontalLines: [
                            HorizontalLine(
                              y: goal.targetCalories,
                              color: Colors.orange.withValues(alpha: 0.6),
                              strokeWidth: 2,
                              dashArray: [5, 5],
                            ),
                          ],
                        ),
                        borderData: FlBorderData(show: false),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _Legend(color: const Color(0xFF4CAF82), label: 'Under goal'),
                      const SizedBox(width: 16),
                      _Legend(color: Colors.red.shade400, label: 'Over goal'),
                      const SizedBox(width: 16),
                      _Legend(color: Colors.orange, label: 'Goal line', isDashed: true),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Macro breakdown
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Today\'s Macro Breakdown', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),
                  _MacroBar('Protein', todayTotals['protein']!, goal.targetProtein, Colors.blue),
                  const SizedBox(height: 8),
                  _MacroBar('Carbs', todayTotals['carbs']!, goal.targetCarbs, Colors.orange),
                  const SizedBox(height: 8),
                  _MacroBar('Fats', todayTotals['fats']!, goal.targetFats, Colors.purple),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalRow extends StatelessWidget {
  final String label;
  final double value, target;
  final String unit;
  const _GoalRow(this.label, this.value, this.target, this.unit);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text('${value.toInt()}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          Text(' / ${target.toInt()} $unit', style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}

class _MacroBar extends StatelessWidget {
  final String label;
  final double value, target;
  final Color color;
  const _MacroBar(this.label, this.value, this.target, this.color);

  @override
  Widget build(BuildContext context) {
    final pct = (value / target).clamp(0.0, 1.0);
    return Row(
      children: [
        SizedBox(width: 60, child: Text(label, style: const TextStyle(fontSize: 13))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 10,
              backgroundColor: Colors.grey.shade200,
              color: color,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('${value.toInt()}/${target.toInt()}g', style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  final bool isDashed;
  const _Legend({required this.color, required this.label, this.isDashed = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 3,
          decoration: BoxDecoration(
            color: isDashed ? Colors.transparent : color,
            border: isDashed ? Border(bottom: BorderSide(color: color, width: 2)) : null,
          ),
          child: isDashed
              ? null
              : Container(color: color),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}
