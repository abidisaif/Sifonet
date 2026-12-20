import 'package:sifonet/core/class/statusrequest.dart';
import 'package:sifonet/core/functions/handingdatacontroller.dart';
import 'package:sifonet/core/services/services.dart';
import 'package:sifonet/data/datasource/remote/orders/notification_data.dart';
import 'package:get/get.dart';

class NotificationController extends GetxController {
  NotificationData notificationData = NotificationData(Get.find());

  List data = [];

  late StatusRequest statusRequest;

  MyServices myServices = Get.find();

  String translateNotification(String? value) {
    switch (value) {
      case "success":
        return "notification_success".tr;
      case "notification_order_approved":
      case "The Order Has been Approved":
        return "notification_order_approved".tr;
      case "notification_order_preparing":
      case "The order is being prepared":
        return "notification_order_preparing".tr;
      case "notification_order_on_the_way":
      case "Your order is on the way":
        return "notification_order_on_the_way".tr;
      case "notification_order_delivered":
      case "Your order has been delivered":
        return "notification_order_delivered".tr;
      default:
        return value ?? "";
    }
  }

  getData() async {
    statusRequest = StatusRequest.loading;
    var response = await notificationData.getData(
      myServices.sharedPreferences.getString("id")!,
    );

    print("=============================== Controller $response ");
    statusRequest = handlingData(response);
    if (StatusRequest.success == statusRequest) {
      // Start backend
      if (response['status'] == "success") {
        data.addAll(response['data']);
      } else {
        statusRequest = StatusRequest.failure;
      }
      // End
    }
    update();
  }

  @override
  void onInit() {
    getData();
    super.onInit();
  }
}
