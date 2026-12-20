import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/modules/admin/core/class/statusrequest.dart';
import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:sifonet/modules/admin/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/coupon_data.dart';
import 'package:sifonet/modules/admin/data/model/couponmodel.dart';
import 'package:sifonet/modules/admin/controller/coupon/view_controller.dart';

class CouponEditController extends GetxController {
  final CouponData couponData = CouponData(Get.find());
  final GlobalKey<FormState> formState = GlobalKey<FormState>();

  late TextEditingController couponId;
  late TextEditingController couponName;
  late TextEditingController couponCount;
  late TextEditingController couponDiscount;
  late TextEditingController couponExpiredate;

  CouponModel? couponModel;
  StatusRequest? statusRequest = StatusRequest.none;

  Future<void> pickExpireDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(couponExpiredate.text) ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 3650)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );

    if (picked != null) {
      final value =
          '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      couponExpiredate.text = value;
      update();
    }
  }

  Future<void> editCoupon() async {
    if (!formState.currentState!.validate()) {
      return;
    }

    statusRequest = StatusRequest.loading;
    update();

    final data = {
      'coupon_id': couponId.text.trim(),
      'coupon_name': couponName.text.trim(),
      'coupon_count': couponCount.text.trim(),
      'coupon_discount': couponDiscount.text.trim(),
      'coupon_expiredate': couponExpiredate.text.trim(),
    };

    try {
      final response = await couponData.edit(data);
      statusRequest = handlingData(response);

      if (StatusRequest.success == statusRequest) {
        if (response['status'] == 'success') {
          Get.snackbar('success'.tr, 'coupon_updated_successfully'.tr);
          Get.offNamed(AppRoute.couponview);
          if (Get.isRegistered<CouponViewController>()) {
            Get.find<CouponViewController>().getData();
          }
        } else {
          statusRequest = StatusRequest.failure;
          Get.snackbar('error'.tr, response['message'] ?? 'try_again'.tr);
        }
      }
    } catch (e) {
      statusRequest = StatusRequest.failure;
      Get.snackbar('error'.tr, e.toString());
    }

    update();
  }

  @override
  void onInit() {
    couponModel = Get.arguments['couponModel'];
    couponId = TextEditingController(text: couponModel?.couponId ?? '');
    couponName = TextEditingController(text: couponModel?.couponName ?? '');
    couponCount = TextEditingController(text: couponModel?.couponCount ?? '');
    couponDiscount = TextEditingController(
      text: couponModel?.couponDiscount ?? '',
    );
    couponExpiredate = TextEditingController(
      text: couponModel?.couponExpiredate ?? '',
    );
    super.onInit();
  }

  @override
  void onClose() {
    couponId.dispose();
    couponName.dispose();
    couponCount.dispose();
    couponDiscount.dispose();
    couponExpiredate.dispose();
    super.onClose();
  }
}
