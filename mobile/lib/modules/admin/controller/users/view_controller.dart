import 'package:sifonet/modules/admin/core/class/statusrequest.dart';
import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:sifonet/modules/admin/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/users_data.dart';
import 'package:sifonet/modules/admin/data/model/usersmodel.dart';
import 'package:get/get.dart';

class UsersViewController extends GetxController {
  UsersData usersData = UsersData(Get.find());

  List<UsersModel> data = [];
  StatusRequest statusRequest = StatusRequest.none;

  Future<void> getData() async {
    data.clear();
    statusRequest = StatusRequest.loading;
    update();
    var response = await usersData.getData();
    statusRequest = handlingData(response);
    if (StatusRequest.success == statusRequest) {
      if (response['status'] == "success") {
        List listdata = response['data'];
        data.addAll(listdata.map((e) => UsersModel.fromJson(e)));
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  Future<void> deleteUser(String id) async {
    var response = await usersData.delete({"id": id});
    if (response['status'] == "success") {
      data.removeWhere((element) => element.usersId == id);
      update();
      Get.snackbar(
        "users_snackbar_success_title".tr,
        "users_delete_success".tr,
      );
    } else {
      Get.snackbar(
        "users_snackbar_error_title".tr,
        response['message'] ?? "users_delete_failed".tr,
      );
    }
  }

  Future<bool> myback() {
    Get.offAllNamed(AppRoute.homepage);
    return Future.value(false);
  }

  @override
  void onInit() {
    getData();
    super.onInit();
  }
}

