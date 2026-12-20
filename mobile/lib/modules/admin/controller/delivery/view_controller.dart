import 'package:sifonet/modules/admin/core/class/statusrequest.dart';
import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:sifonet/modules/admin/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/delivery_data.dart';
import 'package:sifonet/modules/admin/data/model/deliverymodel.dart';
import 'package:get/get.dart';

class DeliveryViewController extends GetxController {
  DeliveryData deliveryData = DeliveryData(Get.find());

  List<DeliveryModel> data = [];
  StatusRequest statusRequest = StatusRequest.none;

  Future<void> getData() async {
    data.clear();
    statusRequest = StatusRequest.loading;
    update();
    var response = await deliveryData.getData();
    print("=============================== Delivery Controller $response ");
    statusRequest = handlingData(response);
    if (StatusRequest.success == statusRequest) {
      if (response['status'] == "success") {
        List listdata = response['data'];
        data.addAll(listdata.map((e) => DeliveryModel.fromJson(e)));
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  deleteDelivery(String id) {
    deliveryData.delete({"id": id});
    data.removeWhere((element) => element.deliveryId == id);
    update();
  }

  approveDelivery(String id) async {
    var response = await deliveryData.approve({"id": id});
    if (response['status'] == "success") {
      int index = data.indexWhere((element) => element.deliveryId == id);
      if (index != -1) {
        data[index].deliveryApprove = "1";
      }
      update();
      Get.snackbar(
        "delivery_snackbar_success_title".tr,
        "delivery_approve_success".tr,
      );
    }
  }

  goToPageEdit(DeliveryModel deliveryModel) {
    Get.toNamed("/deliveryedit", arguments: {"deliveryModel": deliveryModel});
  }

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<bool> myback() {
    Get.offAllNamed(AppRoute.homepage);
    return Future.value(false);
  }
}

