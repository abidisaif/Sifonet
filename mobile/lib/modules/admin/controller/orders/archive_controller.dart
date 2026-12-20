import 'package:sifonet/modules/admin/core/class/statusrequest.dart';

import 'package:sifonet/modules/admin/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/admin/core/services/services.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/orders/archive_data.dart';
import 'package:sifonet/modules/admin/data/model/ordersmodel.dart';
import 'package:get/get.dart';

class OrdersArchiveController extends GetxController {
  OrdersArchiveData ordersArchiveData = OrdersArchiveData(Get.find());

  List<OrdersModel> data = [];

  late StatusRequest statusRequest;

  MyServices myServices = Get.find();

  String printOrderType(String val) {
    if (val == "0") {
      return "delivery".tr;
    } else {
      return "receive".tr;
    }
  }

  String printPaymentMethod(String val) {
    if (val == "0") {
      return "cash_on_delivery".tr;
    } else {
      return "payment_cards".tr;
    }
  }

  String printOrderStatus(String val) {
    if (val == "0") {
      return "status_pending_approval".tr;
    } else if (val == "1") {
      return "status_preparing".tr;
    } else if (val == "2") {
      return "status_ready_for_delivery".tr;
    } else if (val == "3") {
      return "status_on_delivery".tr;
    } else {
      return "status_archived".tr;
    }
  }

  getOrders() async {
    data.clear();
    statusRequest = StatusRequest.loading;
    update();
    var response = await ordersArchiveData.getData();
    print("=============================== Controller $response ");
    statusRequest = handlingData(response);
    if (StatusRequest.success == statusRequest) {
      // Start backend
      if (response['status'] == "success") {
        List listdata = response['data'];
        data.addAll(
          listdata
              .where((e) => e is Map && _isDeliveredOrder(e['orders_status']))
              .map((e) => OrdersModel.fromJson(e)),
        );
      } else {
        statusRequest = StatusRequest.failure;
      }
      // End
    }
    update();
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

  refrehOrder() {
    getOrders();
  }

  @override
  void onInit() {
    getOrders();
    super.onInit();
  }
}
