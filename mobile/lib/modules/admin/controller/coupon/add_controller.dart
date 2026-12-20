import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:sifonet/modules/admin/core/class/statusrequest.dart';
import 'package:sifonet/modules/admin/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/coupon_data.dart';

class CouponAddController extends GetxController {
  final CouponData couponData = CouponData(Get.find());
  final GlobalKey<FormState> formState = GlobalKey<FormState>();

  late TextEditingController couponId;
  late TextEditingController couponName;
  late TextEditingController couponCount;
  late TextEditingController couponDiscount;
  late TextEditingController couponExpiredate;

  StatusRequest? statusRequest = StatusRequest.none;

  Future<void> pickExpireDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );

    if (picked != null) {
      final value =
          '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      couponExpiredate.text = value;
      update();
    }
  }

  Future<void> addCoupon() async {
    if (!formState.currentState!.validate()) {
      return;
    }

    if (couponExpiredate.text.isEmpty) {
      Get.snackbar('error'.tr, 'please_choose_expire_date'.tr);
      return;
    }

    statusRequest = StatusRequest.loading;
    update();

    final Map<String, dynamic> data = {
      'coupon_name': couponName.text.trim(),
      'coupon_count': couponCount.text.trim(),
      'coupon_discount': couponDiscount.text.trim(),
      'coupon_expiredate': couponExpiredate.text.trim(),
    };

    if (couponId.text.trim().isNotEmpty) {
      data['coupon_id'] = couponId.text.trim();
    }

    try {
      final response = await couponData.add(data);
      statusRequest = handlingData(response);

      if (StatusRequest.success == statusRequest) {
        if (response['status'] == 'success') {
          Get.snackbar('success'.tr, 'coupon_added_successfully'.tr);
          // Force navigate to coupon list and clear intermediate routes
          Get.offAllNamed(AppRoute.couponview);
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
    couponId = TextEditingController();
    couponName = TextEditingController();
    couponCount = TextEditingController();
    couponDiscount = TextEditingController();
    couponExpiredate = TextEditingController();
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
