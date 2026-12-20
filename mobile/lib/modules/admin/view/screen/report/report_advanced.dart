import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sifonet/modules/admin/controller/report/report_controller.dart';
import 'package:sifonet/modules/admin/core/class/handlingdataview.dart';

class AdvancedReportScreen extends StatelessWidget {
  const AdvancedReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(ReportController());

    return Scaffold(
      appBar: AppBar(
        title: Text('44'.tr),
        actions: [
          IconButton(
            onPressed: () => Get.find<ReportController>().exportCsv(),
            icon: const Icon(Icons.download_outlined),
            tooltip: 'report_export_csv'.tr,
          ),
        ],
      ),
      body: GetBuilder<ReportController>(
        builder: (controller) {
          return HandlingDataView(
            statusRequest: controller.statusRequest,
            widget: RefreshIndicator(
              onRefresh: controller.getReportStats,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  _HeroCard(
                    title: 'report_kpi_summary_title'.tr,
                    subtitle: 'report_filters_title'.tr,
                    trailing: Icon(
                      Icons.analytics_outlined,
                      color: Theme.of(context).colorScheme.primary,
                      size: 44,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _FilterSection(
                    title: 'report_period_title'.tr,
                    child: _ChipGroup(
                      chips: [
                        _FilterChipData(
                          label: '24h',
                          selected: controller.period == '1d',
                          onTap: () => controller.changePeriod('1d'),
                        ),
                        _FilterChipData(
                          label: '7d',
                          selected: controller.period == '7d',
                          onTap: () => controller.changePeriod('7d'),
                        ),
                        _FilterChipData(
                          label: '30d',
                          selected: controller.period == '30d',
                          onTap: () => controller.changePeriod('30d'),
                        ),
                        _FilterChipData(
                          label: '90d',
                          selected: controller.period == '90d',
                          onTap: () => controller.changePeriod('90d'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _KpiGrid(
                    cards: [
                      _KpiCardData(
                        title: '55'.tr,
                        value: controller.consultations.toString(),
                        icon: Icons.visibility_outlined,
                        color: Colors.indigo,
                      ),
                      _KpiCardData(
                        title: '48'.tr,
                        value: controller.achats.toString(),
                        icon: Icons.shopping_bag_outlined,
                        color: Colors.green,
                      ),
                      _KpiCardData(
                        title: '49'.tr,
                        value: controller.paniers.toString(),
                        icon: Icons.shopping_cart_outlined,
                        color: Colors.orange,
                      ),
                      _KpiCardData(
                        title: '51'.tr,
                        value:
                            '${controller.conversionRate.toStringAsFixed(1)}%',
                        icon: Icons.trending_up_outlined,
                        color: Colors.teal,
                      ),
                      _KpiCardData(
                        title: '52'.tr,
                        value:
                            '${controller.cartAbandonRate.toStringAsFixed(1)}%',
                        icon: Icons.remove_shopping_cart_outlined,
                        color: Colors.deepOrange,
                      ),
                      _KpiCardData(
                        title: 'report_orders_total'.tr,
                        value: controller.ordersTotal.toString(),
                        icon: Icons.receipt_long_outlined,
                        color: Colors.blue,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _SectionTitle(title: 'report_bi_trends_title'.tr),
                  const SizedBox(height: 8),
                  _ChartCard(
                    title: 'report_line_trend'.tr,
                    child: _TrendLineChart(
                      snapshots: controller.trendSnapshots,
                    ),
                  ),
                  _SectionTitle(title: 'report_smart_insights_title'.tr),
                  const SizedBox(height: 8),
                  _AlertCard(lines: controller.insightLines),
                  const SizedBox(height: 14),
                  _SectionTitle(title: 'report_tables_title'.tr),
                  const SizedBox(height: 8),
                  _RankedListCard(
                    title: 'report_top_selling'.tr,
                    emptyText: 'report_no_summary_data'.tr,
                    items: controller.topSelling,
                    labelKeys: const ['items_name', 'name', 'title'],
                    valueKeys: const [
                      'countitems',
                      'sold_count',
                      'count',
                      'total',
                    ],
                  ),
                  const SizedBox(height: 10),
                  _RankedListCard(
                    title: 'report_top_orders'.tr,
                    emptyText: 'report_no_detail_data'.tr,
                    items: controller.topOrders,
                    labelKeys: const ['orders_id', 'id', 'title'],
                    valueKeys: const [
                      'count',
                      'total',
                      'orders_count',
                      'activity',
                    ],
                  ),
                  const SizedBox(height: 10),
                  _RankedListCard(
                    title: 'report_top_users'.tr,
                    emptyText: 'report_no_detail_data'.tr,
                    items: controller.topUsers,
                    labelKeys: const [
                      'users_name',
                      'name',
                      'users_email',
                      'title',
                    ],
                    valueKeys: const [
                      'count',
                      'total',
                      'orders_count',
                      'activity',
                    ],
                  ),
                  const SizedBox(height: 10),
                  _RankedListCard(
                    title: 'report_top_delivery'.tr,
                    emptyText: 'report_no_detail_data'.tr,
                    items: controller.topDelivery,
                    labelKeys: const [
                      'delivery_name',
                      'name',
                      'delivery_email',
                      'title',
                    ],
                    valueKeys: const [
                      'deliveries_count',
                      'count',
                      'total',
                      'orders_count',
                      'activity',
                    ],
                  ),
                  // 'Top producers' section removed as requested.
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget trailing;

  const _HeroCard({
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.black54, height: 1.3),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class _FilterSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _FilterSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _ChipGroup extends StatelessWidget {
  final List<_FilterChipData> chips;

  const _ChipGroup({required this.chips});

  @override
  Widget build(BuildContext context) {
    final Color accent = Theme.of(context).colorScheme.primary;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: chips
          .map(
            (chip) => ChoiceChip(
              label: Text(
                chip.label,
                style: TextStyle(
                  color: chip.selected ? Colors.white : accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              selected: chip.selected,
              onSelected: (_) => chip.onTap(),
              showCheckmark: false,
              backgroundColor: Colors.white,
              selectedColor: accent,
              side: BorderSide(color: accent, width: 1.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
          )
          .toList(),
    );
  }
}

class _FilterChipData {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipData({
    required this.label,
    required this.selected,
    required this.onTap,
  });
}

class _KpiGrid extends StatelessWidget {
  final List<_KpiCardData> cards;

  const _KpiGrid({required this.cards});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cards.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 118,
      ),
      itemBuilder: (context, index) => _KpiCard(data: cards[index]),
    );
  }
}

class _KpiCardData {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCardData({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
}

class _KpiCard extends StatelessWidget {
  final _KpiCardData data;

  const _KpiCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(data.icon, color: data.color, size: 22),
            const SizedBox(height: 6),
            FittedBox(
              alignment: Alignment.centerLeft,
              fit: BoxFit.scaleDown,
              child: Text(
                data.value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              data.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.black54, height: 1.0),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final Widget child;
  final double? width;

  const _ChartCard({required this.title, required this.child, this.width});

  @override
  Widget build(BuildContext context) {
    final card = Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );

    return width == null ? card : SizedBox(width: width, child: card);
  }
}

class _TrendLineChart extends StatelessWidget {
  final List<ReportSnapshot> snapshots;

  const _TrendLineChart({required this.snapshots});

  @override
  Widget build(BuildContext context) {
    if (snapshots.isEmpty) {
      return _NoDataBox(text: 'report_no_trend_data'.tr, height: 180);
    }

    final labels = snapshots.map((e) => _prettyPeriodLabel(e.period)).toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final chartWidth = math.max(constraints.maxWidth, 560.0);

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: chartWidth,
                height: 255,
                child: CustomPaint(
                  painter: _MultiLinePainter(
                    labels: labels,
                    series: [
                      _LineSeries(
                        color: Colors.indigo,
                        values: snapshots
                            .map((e) => e.consultations.toDouble())
                            .toList(),
                      ),
                      _LineSeries(
                        color: Colors.green,
                        values: snapshots
                            .map((e) => e.purchases.toDouble())
                            .toList(),
                      ),
                      _LineSeries(
                        color: Colors.orange,
                        values: snapshots
                            .map((e) => e.carts.toDouble())
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 2,
          children: [
            _LegendDot(
              label: '55'.tr,
              color: Colors.indigo,
              total: _seriesTotal(
                snapshots.map((e) => e.consultations.toDouble()),
              ),
            ),
            _LegendDot(
              label: '48'.tr,
              color: Colors.green,
              total: _seriesTotal(snapshots.map((e) => e.purchases.toDouble())),
            ),
            _LegendDot(
              label: '49'.tr,
              color: Colors.orange,
              total: _seriesTotal(snapshots.map((e) => e.carts.toDouble())),
            ),
          ],
        ),
      ],
    );
  }
}

class _AlertCard extends StatelessWidget {
  final List<String> lines;

  const _AlertCard({required this.lines});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: const Color(0xFFFFF8E1),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.deepOrange,
                ),
                const SizedBox(width: 8),
                Text(
                  'report_alerts'.tr,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...lines.map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.check_circle_outline,
                        size: 16,
                        color: Colors.teal,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(line)),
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

class _RankedListCard extends StatelessWidget {
  final String title;
  final String emptyText;
  final List<Map<String, dynamic>> items;
  final List<String> labelKeys;
  final List<String> valueKeys;

  const _RankedListCard({
    required this.title,
    required this.emptyText,
    required this.items,
    required this.labelKeys,
    required this.valueKeys,
  });

  @override
  Widget build(BuildContext context) {
    final limited = items.take(5).toList();

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            if (limited.isEmpty)
              _NoDataBox(text: emptyText, height: 96)
            else
              ...List.generate(limited.length, (index) {
                final item = limited[index];
                final name = _readString(
                  item,
                  labelKeys,
                  fallback: '${'report_item_prefix'.tr} ${index + 1}',
                );
                final value = _readInt(item, valueKeys);

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == limited.length - 1 ? 0 : 10,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.primary.withOpacity(0.12),
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        value.toString(),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _NoDataBox extends StatelessWidget {
  final String text;
  final double height;

  const _NoDataBox({required this.text, required this.height});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Center(
        child: Text(
          text,
          style: const TextStyle(color: Colors.black54),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final String label;
  final Color color;
  final int total;

  const _LegendDot({
    required this.label,
    required this.color,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            '$label: $total',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _LineSeries {
  final Color color;
  final List<double> values;

  const _LineSeries({required this.color, required this.values});

  int get total => values.fold<int>(0, (sum, value) => sum + value.round());
}

class _MultiLinePainter extends CustomPainter {
  final List<String> labels;
  final List<_LineSeries> series;

  _MultiLinePainter({required this.labels, required this.series});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final axisPaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1;
    final gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1;

    const left = 28.0;
    const right = 8.0;
    const top = 14.0;
    const bottom = 26.0;

    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;
    final maxValue = math.max(
      1.0,
      series
          .expand((item) => item.values)
          .fold<double>(0, (previous, element) => math.max(previous, element)),
    );

    for (int i = 0; i <= 4; i++) {
      final dy = top + (chartHeight / 4) * i;
      canvas.drawLine(
        Offset(left, dy),
        Offset(size.width - right, dy),
        gridPaint,
      );
    }

    canvas.drawLine(
      Offset(left, top),
      Offset(left, top + chartHeight),
      axisPaint,
    );
    canvas.drawLine(
      Offset(left, top + chartHeight),
      Offset(size.width - right, top + chartHeight),
      axisPaint,
    );

    final step = labels.length <= 1 ? 0.0 : chartWidth / (labels.length - 1);

    for (var seriesIndex = 0; seriesIndex < series.length; seriesIndex++) {
      final line = series[seriesIndex];
      final points = <Offset>[];
      for (var i = 0; i < line.values.length; i++) {
        final x = labels.length == 1
            ? left + chartWidth / 2
            : left + (step * i);
        final y =
            top + chartHeight - ((line.values[i] / maxValue) * chartHeight);
        points.add(Offset(x, y));
      }

      paint
        ..color = line.color
        ..strokeWidth = 3.2;

      for (var i = 0; i < points.length - 1; i++) {
        canvas.drawLine(points[i], points[i + 1], paint);
      }

      for (final point in points) {
        canvas.drawCircle(point, 4.2, Paint()..color = line.color);
        canvas.drawCircle(point, 1.8, Paint()..color = Colors.white);
      }

      for (var i = 0; i < points.length; i++) {
        final point = points[i];
        final valueLabel = line.values[i].toStringAsFixed(0);
        final labelPainter = TextPainter(
          text: TextSpan(
            text: valueLabel,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: line.color,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        final verticalOffset = seriesIndex == 0
            ? -18.0
            : seriesIndex == 1
            ? -34.0
            : 8.0;

        labelPainter.paint(
          canvas,
          Offset(point.dx - labelPainter.width / 2, point.dy + verticalOffset),
        );
      }
    }

    for (var i = 0; i < labels.length; i++) {
      final x = labels.length == 1 ? left + chartWidth / 2 : left + (step * i);
      final painter = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: const TextStyle(fontSize: 9, color: Colors.black54),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        Offset(x - painter.width / 2, size.height - bottom + 8),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MultiLinePainter oldDelegate) {
    return oldDelegate.labels != labels || oldDelegate.series != series;
  }
}

String _prettyPeriodLabel(String period) {
  switch (period) {
    case '1d':
      return '24h';
    case '7d':
      return '7d';
    case '30d':
      return '30d';
    case '90d':
      return '90d';
    default:
      return period;
  }
}

String _readString(
  Map<String, dynamic> item,
  List<String> keys, {
  required String fallback,
}) {
  for (final key in keys) {
    final value = item[key];
    if (value != null && value.toString().trim().isNotEmpty) {
      return value.toString();
    }
  }
  return fallback;
}

int _readInt(Map<String, dynamic> item, List<String> keys) {
  for (final key in keys) {
    final value = item[key];
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) return parsed;
    }
  }
  return 0;
}

int _seriesTotal(Iterable<double> values) {
  return values.fold<int>(0, (sum, value) => sum + value.round());
}
