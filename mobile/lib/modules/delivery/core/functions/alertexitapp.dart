import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/modules/delivery/core/constant/color.dart';

Future<bool> alertExitApp() async {
  bool? result = await Get.defaultDialog<bool>(
    title: "warning".tr,
    titleStyle: const TextStyle(
      color: AppColor.primaryColor,
      fontWeight: FontWeight.bold,
    ),
    middleText: "do_you_want_to_exit".tr,
    actions: [
      ElevatedButton(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.all(AppColor.primaryColor),
        ),
        onPressed: () {
          Get.back(result: true);
        },
        child: Text("dialog_confirm".tr),
      ),
      ElevatedButton(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.all(AppColor.primaryColor),
        ),
        onPressed: () {
          Get.back(result: false);
        },
        child: Text("dialog_cancel".tr),
      ),
    ],
  );

  return result ?? false;
}
