import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../data/models/report_models.dart';

class MetricSummaryTableWidget extends StatelessWidget {
  final List<PreVisitMetricSummary> metrics;

  const MetricSummaryTableWidget({super.key, required this.metrics});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.table_chart_outlined, color: AppColors.primary, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Metric Comparison (Previous vs Current)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 20,
                headingRowHeight: 40,
                dataRowHeight: 52,
                headingRowColor: WidgetStateProperty.all(AppColors.background),
                columns: const [
                  DataColumn(label: Text('Metric', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Previous', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Current', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Change', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Trend', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                rows: metrics.map((m) {
                  final isPositiveChange = m.absoluteChange > 0;
                  final isImproving = m.trendDirection == 'IMPROVING';
                  final isPlateau = m.trendDirection == 'PLATEAU';

                  Color trendColor = AppColors.success;
                  IconData trendIcon = Icons.trending_up;

                  if (isPlateau) {
                    trendColor = AppColors.warning;
                    trendIcon = Icons.trending_flat;
                  } else if (!isImproving && m.trendDirection == 'DECLINING') {
                    trendColor = AppColors.error;
                    trendIcon = Icons.trending_down;
                  }

                  return DataRow(
                    cells: [
                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(m.displayName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            Row(
                              children: m.dataSources.map((s) {
                                final isReport = s == 'clinical_report';
                                return Container(
                                  margin: const EdgeInsets.only(right: 4, top: 2),
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: isReport ? Colors.blue.shade50 : Colors.purple.shade50,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: isReport ? Colors.blue.shade200 : Colors.purple.shade200,
                                    ),
                                  ),
                                  child: Text(
                                    isReport ? 'REPORT' : 'AI',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: isReport ? Colors.blue.shade800 : Colors.purple.shade800,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      DataCell(Text('${m.previousValue} ${m.unit}')),
                      DataCell(Text('${m.currentValue} ${m.unit}', style: const TextStyle(fontWeight: FontWeight.bold))),
                      DataCell(
                        Text(
                          '${isPositiveChange ? '+' : ''}${m.absoluteChange} ${m.unit}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isImproving ? AppColors.success : (isPlateau ? AppColors.warning : AppColors.error),
                          ),
                        ),
                      ),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: trendColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(trendIcon, size: 14, color: trendColor),
                              const SizedBox(width: 4),
                              Text(
                                m.trendDirection,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: trendColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
