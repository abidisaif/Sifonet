import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/modules/admin/controller/coupon/view_controller.dart';
import 'package:sifonet/modules/admin/core/class/handlingdataview.dart';
import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:sifonet/modules/admin/data/model/couponmodel.dart';

class CouponView extends StatelessWidget {
  const CouponView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(CouponViewController());

    return Scaffold(
      appBar: AppBar(title: Text('coupons'.tr)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.toNamed(AppRoute.couponadd),
        child: const Icon(Icons.add),
      ),
      body: GetBuilder<CouponViewController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: WillPopScope(
            onWillPop: controller.myback,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: controller.data.length,
              itemBuilder: (context, index) {
                final CouponModel coupon = controller.data[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          coupon.couponName ?? '-',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text('${'coupon_id'.tr}: ${coupon.couponId ?? '-'}'),
                        Text(
                          '${'coupon_count'.tr}: ${coupon.couponCount ?? '-'}',
                        ),
                        Text(
                          '${'coupon_discount'.tr}: ${coupon.couponDiscount ?? '-'}%',
                        ),
                        Text(
                          '${'coupon_expire_date'.tr}: ${coupon.couponExpiredate ?? '-'}',
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => controller.goToEdit(coupon),
                              icon: const Icon(Icons.edit),
                              label: Text('edit'.tr),
                            ),
                            ElevatedButton.icon(
                              onPressed: () {
                                Get.defaultDialog(
                                  title: 'delete_coupon'.tr,
                                  middleText: 'delete_coupon_confirm'.tr,
                                  textConfirm: 'dialog_confirm'.tr,
                                  textCancel: 'dialog_cancel'.tr,
                                  onCancel: () {},
                                  onConfirm: () {
                                    controller.deleteCoupon(coupon.couponId!);
                                    Get.back();
                                  },
                                );
                              },
                              icon: const Icon(Icons.delete_outline),
                              label: Text('delete'.tr),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
