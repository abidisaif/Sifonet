import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/modules/admin/controller/coupon/add_controller.dart';
import 'package:sifonet/modules/admin/core/class/statusrequest.dart';

class CouponAdd extends StatelessWidget {
  const CouponAdd({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(CouponAddController());

    return GetBuilder<CouponAddController>(
      builder: (controller) => Scaffold(
        appBar: AppBar(title: Text('add_coupon'.tr)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: controller.formState,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: controller.couponId,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'coupon_id_optional'.tr,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: controller.couponName,
                  decoration: InputDecoration(labelText: 'coupon_name'.tr),
                  validator: (value) => value == null || value.isEmpty
                      ? 'required_field'.tr
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: controller.couponCount,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'coupon_count'.tr),
                  validator: (value) => value == null || value.isEmpty
                      ? 'required_field'.tr
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: controller.couponDiscount,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'coupon_discount'.tr),
                  validator: (value) => value == null || value.isEmpty
                      ? 'required_field'.tr
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: controller.couponExpiredate,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'coupon_expire_date'.tr,
                    suffixIcon: IconButton(
                      onPressed: () => controller.pickExpireDate(context),
                      icon: const Icon(Icons.calendar_month),
                    ),
                  ),
                  onTap: () => controller.pickExpireDate(context),
                  validator: (value) => value == null || value.isEmpty
                      ? 'required_field'.tr
                      : null,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: controller.statusRequest == StatusRequest.loading
                      ? null
                      : controller.addCoupon,
                  child: controller.statusRequest == StatusRequest.loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text('save_coupon'.tr),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
