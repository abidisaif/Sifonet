import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:sifonet/modules/admin/core/class/statusrequest.dart';
import 'package:sifonet/modules/admin/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/dashboard_data.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/orders/archive_data.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/report_data.dart';

class ReportSnapshot {
  final String period;
  final int consultations;
  final int purchases;
  final int carts;

  const ReportSnapshot({
    required this.period,
    required this.consultations,
    required this.purchases,
    required this.carts,
  });
}

class ReportController extends GetxController {
  final ReportData reportData = ReportData(Get.find());
  final DashboardData dashboardData = DashboardData(Get.find());
  final OrdersArchiveData ordersArchiveData = OrdersArchiveData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;

  int consultations = 0;
  int achats = 0;
  int paniers = 0;
  int ordersTotal = 0;
  int ordersPending = 0;
  int ordersPreparing = 0;
  int ordersArchive = 0;
  int usersTotal = 0;
  int usersApproved = 0;
  int usersPending = 0;
  int deliveryTotal = 0;
  int deliveryApproved = 0;
  int deliveryPending = 0;
  List<Map<String, dynamic>> topSelling = [];
  List<Map<String, dynamic>> topOrders = [];
  List<Map<String, dynamic>> topUsers = [];
  List<Map<String, dynamic>> topDelivery = [];
  // 'topProducers' removed — section deleted from UI.
  List<ReportSnapshot> trendSnapshots = [];

  String period = '30d';
  String orderStatusFilter = 'all';
  String entityScope = 'all';

  double get conversionRate {
    if (consultations == 0) return 0;
    return (achats / consultations) * 100;
  }

  double get cartAbandonRate {
    if (paniers == 0) return 0;
    return ((paniers - achats) / paniers) * 100;
  }

  List<String> get insightLines {
    final List<String> lines = [];

    if (consultations >= 500) {
      lines.add('report_insight_traffic_high'.tr);
    } else if (consultations >= 150) {
      lines.add('report_insight_traffic_medium'.tr);
    } else if (consultations > 0) {
      lines.add('report_insight_traffic_low'.tr);
    }

    if (conversionRate >= 25) {
      lines.add('report_insight_conversion_excellent'.tr);
    } else if (conversionRate >= 12) {
      lines.add('report_insight_conversion_good'.tr);
    } else if (consultations > 0) {
      lines.add('report_insight_conversion_low'.tr);
    }

    if (paniers > 0 && cartAbandonRate >= 60) {
      lines.add('report_insight_cart_high'.tr);
    } else if (paniers > 0 && cartAbandonRate >= 35) {
      lines.add('report_insight_cart_medium'.tr);
    } else if (paniers > 0) {
      lines.add('report_insight_cart_good'.tr);
    }

    if (topSelling.isNotEmpty) {
      final item = topSelling.first;
      final name =
          (item['items_name'] ?? item['name'] ?? 'report_product_fallback'.tr)
              .toString();
      final sold = _toInt(item['countitems'] ?? item['sold_count']);

      int totalTop = 0;
      for (final e in topSelling) {
        totalTop += _toInt(e['countitems'] ?? e['sold_count']);
      }

      final dominance = totalTop == 0 ? 0 : (sold / totalTop) * 100;
      lines.add(
        '${'report_insight_top_product_prefix'.tr}: $name ($sold ${'report_sales'.tr}).',
      );

      if (dominance >= 45) {
        lines.add('report_insight_top_product_dominant'.tr);
      } else {
        lines.add('report_insight_top_product_balanced'.tr);
      }
    }

    if (ordersPending > ordersArchive && ordersPending > 0) {
      lines.add('report_insight_orders_pending_many'.tr);
    }

    if (usersPending > usersApproved && usersPending > 0) {
      lines.add('report_insight_users_pending_many'.tr);
    }

    if (lines.isEmpty) {
      lines.add('report_insight_insufficient_data'.tr);
    }

    return lines;
  }

  Future<void> getReportStats() async {
    statusRequest = StatusRequest.loading;
    update();

    try {
      final response = await reportData.getStats(
        period: period,
        orderStatus: orderStatusFilter,
        entityScope: entityScope,
      );
      statusRequest = handlingData(response);

      if (statusRequest == StatusRequest.success) {
        if (response['status'] == 'success') {
          final dynamic payload = response['data'];
          final Map<String, dynamic> data = _normalizePayload(payload);

          consultations = _toInt(data['consultations']);
          achats = _toInt(data['achats']);
          paniers = _toInt(data['paniers']);

          topSelling = _parseTopSelling(response['insights']);
          topOrders = _parseOptionalList(response['insights'], 'top_orders');
          topUsers = _parseOptionalList(response['insights'], 'top_users');
          topDelivery = _parseOptionalList(
            response['insights'],
            'top_delivery',
          );

          await _loadDashboardStats(data);
          await _loadTrendSnapshots();
        } else {
          statusRequest = StatusRequest.failure;
        }
      }
    } catch (_) {
      statusRequest = StatusRequest.failure;
    }

    update();
  }

  Future<void> changePeriod(String value) async {
    if (period == value) return;
    period = value;
    await getReportStats();
  }

  Future<void> changeOrderStatus(String value) async {
    if (orderStatusFilter == value) return;
    orderStatusFilter = value;
    await getReportStats();
  }

  Future<void> changeEntityScope(String value) async {
    if (entityScope == value) return;
    entityScope = value;
    await getReportStats();
  }

  Future<void> exportCsv() async {
    final fileName =
        'sifonet_report_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.csv';
    final csvContent = '\ufeff${_buildCsv()}';

    try {
      final bytes = Uint8List.fromList(utf8.encode(csvContent));
      final savePath = await FilePicker.platform.saveFile(
        dialogTitle: 'report_export_title'.tr,
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: const ['csv'],
        bytes: bytes,
      );

      if (savePath != null && savePath.isNotEmpty) {
        Get.snackbar(
          'report_export_title'.tr,
          '${'report_export_success'.tr}: $savePath',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
    } catch (_) {
      // Fallback below
    }

    try {
      final directory = await getTemporaryDirectory();
      final file = File(p.join(directory.path, fileName));
      await file.writeAsString(csvContent, encoding: utf8);

      Get.snackbar(
        'report_export_title'.tr,
        '${'report_export_success'.tr}: ${file.path}\n(Export direct non disponible sur cet appareil)',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {
      Get.snackbar(
        'report_export_title'.tr,
        'report_export_failure'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Map<String, dynamic> _normalizePayload(dynamic payload) {
    if (payload is Map<String, dynamic>) return payload;
    if (payload is List && payload.isNotEmpty && payload.first is Map) {
      return Map<String, dynamic>.from(payload.first as Map);
    }
    return <String, dynamic>{};
  }

  List<Map<String, dynamic>> _parseTopSelling(dynamic insightsPayload) {
    if (insightsPayload is! Map) return [];

    final dynamic listPayload = insightsPayload['top_selling'];
    if (listPayload is! List) return [];

    return listPayload
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  List<Map<String, dynamic>> _parseOptionalList(
    dynamic insightsPayload,
    String key,
  ) {
    if (insightsPayload is! Map) return [];

    final dynamic listPayload = insightsPayload[key];
    if (listPayload is! List) return [];

    return listPayload
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<void> _loadDashboardStats(Map<String, dynamic> reportDataMap) async {
    ordersTotal = _toInt(reportDataMap['orders_total']);
    ordersPending = _toInt(reportDataMap['orders_pending']);
    ordersPreparing = _toInt(reportDataMap['orders_preparing']);
    ordersArchive = _toInt(reportDataMap['orders_archive']);

    usersTotal = _toInt(reportDataMap['users_total']);
    usersApproved = _toInt(reportDataMap['users_approved']);
    usersPending = _toInt(reportDataMap['users_pending']);
    deliveryTotal = _toInt(reportDataMap['delivery_total']);
    deliveryApproved = _toInt(reportDataMap['delivery_approved']);
    deliveryPending = _toInt(reportDataMap['delivery_pending']);

    final bool missingOrdersStats =
        !reportDataMap.containsKey('orders_total') ||
        !reportDataMap.containsKey('orders_pending') ||
        !reportDataMap.containsKey('orders_preparing') ||
        !reportDataMap.containsKey('orders_archive');

    final bool missingUsersDeliveryStats =
        !reportDataMap.containsKey('users_total') ||
        !reportDataMap.containsKey('users_approved') ||
        !reportDataMap.containsKey('users_pending') ||
        !reportDataMap.containsKey('delivery_total') ||
        !reportDataMap.containsKey('delivery_approved') ||
        !reportDataMap.containsKey('delivery_pending');

    if (missingOrdersStats || missingUsersDeliveryStats) {
      try {
        final response = await dashboardData.getStats();
        if (response['status'] != 'success') return;

        final dynamic payload = response['data'] ?? response['stats'];
        final Map<String, dynamic> data = _normalizePayload(payload);

        ordersTotal = _toInt(data['orders_total']);
        ordersPending = _toInt(data['orders_pending']);
        ordersPreparing = _toInt(data['orders_preparing']);
        ordersArchive = _toInt(data['orders_archive']);

        usersTotal = _toInt(data['users_total']);
        usersApproved = _toInt(data['users_approved']);
        usersPending = _toInt(data['users_pending']);
        deliveryTotal = _toInt(data['delivery_total']);
        deliveryApproved = _toInt(data['delivery_approved']);
        deliveryPending = _toInt(data['delivery_pending']);
      } catch (_) {}
    }

    try {
      final response = await ordersArchiveData.getData();
      if (response['status'] != 'success') return;

      final dynamic payload = response['data'];
      if (payload is List) {
        ordersArchive = payload.fold<int>(0, (count, item) {
          if (item is Map && _isDeliveredOrder(item['orders_status'])) {
            return count + 1;
          }
          return count;
        });
      }
    } catch (_) {}
  }

  bool _isDeliveredOrder(dynamic status) {
    final value = status?.toString();
    return value != null &&
        value.isNotEmpty &&
        value != '0' &&
        value != '1' &&
        value != '2' &&
        value != '3';
  }

  Future<void> _loadTrendSnapshots() async {
    const periods = ['1d', '7d', '30d', '90d'];
    final List<ReportSnapshot> snapshots = [];

    for (final value in periods) {
      try {
        final response = await reportData.getStats(
          period: value,
          orderStatus: orderStatusFilter,
          entityScope: entityScope,
        );

        if (response['status'] != 'success') continue;

        final dynamic payload = response['data'];
        final Map<String, dynamic> data = _normalizePayload(payload);
        snapshots.add(
          ReportSnapshot(
            period: value,
            consultations: _toInt(data['consultations']),
            purchases: _toInt(data['achats']),
            carts: _toInt(data['paniers']),
          ),
        );
      } catch (_) {}
    }

    trendSnapshots = snapshots;
  }

  String _buildCsv() {
    final buffer = StringBuffer();
    buffer.writeln('section,metric,value');
    buffer.writeln('kpi,consultations,$consultations');
    buffer.writeln('kpi,purchases,$achats');
    buffer.writeln('kpi,carts,$paniers');
    buffer.writeln('kpi,conversion_rate,${conversionRate.toStringAsFixed(1)}');
    buffer.writeln(
      'kpi,cart_abandon_rate,${cartAbandonRate.toStringAsFixed(1)}',
    );
    buffer.writeln('orders,total,$ordersTotal');
    buffer.writeln('orders,pending,$ordersPending');
    buffer.writeln('orders,preparing,$ordersPreparing');
    buffer.writeln('orders,delivered,$ordersArchive');
    buffer.writeln('users,total,$usersTotal');
    buffer.writeln('users,approved,$usersApproved');
    buffer.writeln('users,pending,$usersPending');
    buffer.writeln('delivery,total,$deliveryTotal');
    buffer.writeln('delivery,approved,$deliveryApproved');
    buffer.writeln('delivery,pending,$deliveryPending');

    for (final snapshot in trendSnapshots) {
      buffer.writeln(
        'trend_${snapshot.period},consultations,${snapshot.consultations}',
      );
      buffer.writeln(
        'trend_${snapshot.period},purchases,${snapshot.purchases}',
      );
      buffer.writeln('trend_${snapshot.period},carts,${snapshot.carts}');
    }

    for (final item in topSelling.take(10)) {
      final name =
          (item['items_name'] ?? item['name'] ?? 'report_product_fallback'.tr)
              .toString();
      final sold = _toInt(item['countitems'] ?? item['sold_count']);
      buffer.writeln('top_selling,${_csvEscape(name)},$sold');
    }

    for (final item in topOrders.take(10)) {
      final orderId = (item['orders_id'] ?? item['id'] ?? item['title'] ?? '')
          .toString();
      final activity = _toInt(
        item['activity'] ??
            item['orders_count'] ??
            item['count'] ??
            item['total'],
      );
      buffer.writeln('top_orders,${_csvEscape(orderId)},$activity');
    }

    for (final item in topUsers.take(10)) {
      final userLabel =
          (item['users_name'] ??
                  item['name'] ??
                  item['users_email'] ??
                  item['title'] ??
                  '')
              .toString();
      final activity = _toInt(
        item['orders_count'] ??
            item['activity'] ??
            item['count'] ??
            item['total'],
      );
      buffer.writeln('top_users,${_csvEscape(userLabel)},$activity');
    }

    for (final item in topDelivery.take(10)) {
      final deliveryLabel =
          (item['delivery_name'] ??
                  item['name'] ??
                  item['delivery_email'] ??
                  item['title'] ??
                  '')
              .toString();
      final activity = _toInt(
        item['deliveries_count'] ??
            item['activity'] ??
            item['orders_count'] ??
            item['count'] ??
            item['total'],
      );
      buffer.writeln('top_delivery,${_csvEscape(deliveryLabel)},$activity');
    }

    // top_producers CSV export removed (section deleted from UI)

    return buffer.toString();
  }

  String _csvEscape(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  @override
  void onInit() {
    getReportStats();
    super.onInit();
  }
}
