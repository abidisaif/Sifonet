import 'package:sifonet/modules/admin/core/class/statusrequest.dart';
import 'package:sifonet/modules/admin/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/orders/accepted_data.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/orders/archive_data.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/dashboard_data.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/report_data.dart';
import 'package:get/get.dart';

class DashboardController extends GetxController {
  final DashboardData dashboardData = DashboardData(Get.find());
  final ReportData reportData = ReportData(Get.find());
  final OrdersAcceptedData ordersAcceptedData = OrdersAcceptedData(Get.find());
  final OrdersArchiveData ordersArchiveData = OrdersArchiveData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;

  int adminTotal = 0;
  int itemsTotal = 0;
  int ordersTotal = 0;
  int ordersPending = 0;
  int ordersPreparing = 0;
  int ordersReadyForDelivery = 0;
  int ordersArchive = 0;
  int ordersOnDelivery = 0;
  int usersTotal = 0;
  int usersApproved = 0;
  int usersPending = 0;
  int deliveryTotal = 0;
  int deliveryApproved = 0;
  int deliveryPending = 0;
  int paniers = 0;
  int achats = 0;
  String kpiPeriod = '30d';

  double get conversionRate {
    if (paniers == 0) return 0;
    return (achats / paniers) * 100;
  }

  double get cartAbandonRate {
    if (paniers == 0) return 0;
    return ((paniers - achats) / paniers) * 100;
  }

  Future<void> getDashboardStats() async {
    statusRequest = StatusRequest.loading;
    update();

    final response = await dashboardData.getStats();
    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        final data = response['data'] ?? response['stats'] ?? {};

        adminTotal = _toInt(data['admin_total']);
        itemsTotal = _toInt(data['items_total']);
        ordersTotal = _toInt(data['orders_total']);
        ordersPending = _toInt(data['orders_pending']);
        ordersPreparing = _toInt(data['orders_preparing']);
        ordersReadyForDelivery = _toInt(
          data['orders_ready_for_delivery'] ?? data['orders_ready'],
        );
        ordersArchive = _toInt(data['orders_archive']);
        ordersOnDelivery = _toInt(
          data['orders_on_delivery'] ??
              data['orders_delivery'] ??
              data['orders_in_delivery'],
        );
        usersTotal = _toInt(data['users_total']);
        usersApproved = _toInt(data['users_approved']);
        usersPending = _toInt(data['users_pending']);
        deliveryTotal = _toInt(data['delivery_total']);
        deliveryApproved = _toInt(data['delivery_approved']);
        deliveryPending = _toInt(data['delivery_pending']);
        // Prefer paniers/achats from dashboard stats.php when available
        paniers = _toInt(data['paniers'] ?? data['cart_count']);
        achats = _toInt(data['achats'] ?? data['purchases']);

        await _loadAcceptedOrderBreakdown();

        await _loadOrdersArchive();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  Future<void> getReportKpis() async {
    final response = await reportData.getStats(period: kpiPeriod);

    if (response['status'] == 'success') {
      final dynamic payload = response['data'];
      final Map<String, dynamic> data = _normalizePayload(payload);

      paniers = _toInt(data['paniers']);
      achats = _toInt(data['achats']);
    }
  }

  Future<void> _loadAcceptedOrderBreakdown() async {
    try {
      final response = await ordersAcceptedData.getData();
      if (response['status'] != 'success') return;

      final dynamic payload = response['data'];
      if (payload is! List) return;

      int readyCount = 0;
      int onDeliveryCount = 0;

      for (final item in payload) {
        if (item is! Map) continue;

        final status = item['orders_status']?.toString();
        if (status == '2') {
          readyCount++;
        } else if (status == '3') {
          onDeliveryCount++;
        }
      }

      ordersReadyForDelivery = readyCount;
      ordersOnDelivery = onDeliveryCount;
    } catch (_) {}
  }

  Future<void> _loadOrdersArchive() async {
    try {
      final response = await ordersArchiveData.getData();
      if (response['status'] != 'success') return;

      final dynamic payload = response['data'];
      if (payload is! List) return;

      ordersArchive = payload.fold<int>(0, (count, item) {
        if (item is Map && _isDeliveredOrder(item['orders_status'])) {
          return count + 1;
        }
        return count;
      });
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

  Future<void> changeKpiPeriod(String period) async {
    if (kpiPeriod == period) return;
    kpiPeriod = period;
    await getReportKpis();
    update();
  }

  Map<String, dynamic> _normalizePayload(dynamic payload) {
    if (payload is Map<String, dynamic>) return payload;
    if (payload is List && payload.isNotEmpty && payload.first is Map) {
      return Map<String, dynamic>.from(payload.first as Map);
    }
    return <String, dynamic>{};
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  @override
  void onInit() {
    getDashboardStats();
    super.onInit();
  }
}
