import 'package:get/get.dart';
import 'package:sifonet/modules/admin/core/class/statusrequest.dart';
import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:sifonet/modules/admin/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/coupon_data.dart';
import 'package:sifonet/modules/admin/data/model/couponmodel.dart';

class CouponViewController extends GetxController {
  final CouponData couponData = CouponData(Get.find());

  List<CouponModel> data = [];
  StatusRequest statusRequest = StatusRequest.none;

  Future<void> getData() async {
    data.clear();
    statusRequest = StatusRequest.loading;
    update();

    final response = await couponData.getData();
    statusRequest = handlingData(response);

    if (StatusRequest.success == statusRequest) {
      if (response['status'] == 'success') {
        final List listdata = response['data'];
        data.addAll(listdata.map((e) => CouponModel.fromJson(e)));
      } else {
        statusRequest = StatusRequest.failure;
      }
    }

    update();
  }

  Future<void> deleteCoupon(String id) async {
    final response = await couponData.delete({'coupon_id': id});

    if (response['status'] == 'success') {
      data.removeWhere((element) => element.couponId == id);
      update();
      Get.snackbar('success'.tr, 'coupon_deleted_successfully'.tr);
    } else {
      Get.snackbar(
        'error'.tr,
        response['message'] ?? 'coupon_delete_failed'.tr,
      );
    }
  }

  void goToEdit(CouponModel couponModel) {
    Get.toNamed(AppRoute.couponedit, arguments: {'couponModel': couponModel});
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
