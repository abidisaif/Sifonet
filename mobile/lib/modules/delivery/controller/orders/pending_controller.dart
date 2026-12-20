import 'package:sifonet/modules/delivery/core/class/statusrequest.dart';
import 'package:sifonet/modules/delivery/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/delivery/core/services/services.dart';
import 'package:sifonet/modules/delivery/data/datasource/remote/orders/pending_data.dart';
import 'package:sifonet/modules/delivery/data/model/ordersmodel.dart';
import 'package:get/get.dart';

class OrdersPendingController extends GetxController {
  OrdersPendingData ordersPendingData = OrdersPendingData(Get.find());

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
      return "status_on_the_way".tr;
    } else {
      return "status_archived".tr;
    }
  }

  getOrders() async {
    data.clear();
    statusRequest = StatusRequest.loading;
    update();
    var response = await ordersPendingData.getData();

    print("=============================== Controller $response ");
    statusRequest = handlingData(response);
    if (StatusRequest.success == statusRequest) {
      // Start backend
      if (response['status'] == "success") {
        List listdata = response['data'];
        data.addAll(listdata.map((e) => OrdersModel.fromJson(e)));
      } else {
        statusRequest = StatusRequest.failure;
      }
      // End
    }
    update();
  }

  approveOrders(String usersid, String ordersid) async {
    //print("DELIVERY ID SENT = ${myServices.sharedPreferences.getString("id")}");

    data.clear();
    statusRequest = StatusRequest.loading;
    update();
    var response = await ordersPendingData.approveOrder(
      myServices.sharedPreferences.getString("id")!,
      usersid,
      ordersid,
    );
    print("=============================== Controller $response ");
    statusRequest = handlingData(response);
    if (StatusRequest.success == statusRequest) {
      // Start backend
      if (response['status'] == "success") {
        getOrders();
      } else {
        statusRequest = StatusRequest.failure;
      }
      // End
    }
    update();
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
