import 'package:sifonet/modules/admin/core/class/statusrequest.dart';
import 'package:sifonet/modules/admin/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/delivery_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DeliveryAddController extends GetxController {
  DeliveryData deliveryData = DeliveryData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> addDelivery() async {
    if (nameController.text.isEmpty ||
        emailController.text.isEmpty ||
        phoneController.text.isEmpty ||
        passwordController.text.isEmpty) {
      Get.snackbar(
        "delivery_snackbar_error_title".tr,
        "delivery_fill_all_fields".tr,
      );
      return;
    }

    statusRequest = StatusRequest.loading;
    update();

    var response = await deliveryData.add({
      "name": nameController.text,
      "email": emailController.text,
      "phone": phoneController.text,
      "password": passwordController.text,
    });

    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success) {
      if (response['status'] == "success") {
        final deliveryEmail =
            response['delivery_email'] ?? emailController.text;
        final deliveryPassword =
            response['delivery_password'] ?? passwordController.text;
        final verifyCode = response['delivery_verifycode'] ?? "";
        final mailStatus = response['mail_status'] ?? "fail";

        final mailLine = mailStatus == "success"
            ? "delivery_mail_sent_success".tr
            : "delivery_mail_sent_fail".tr;

        Get.defaultDialog(
          title: "delivery_credentials_title".tr,
          middleText:
              "${"delivery_email".tr}: $deliveryEmail\n"
              "${"delivery_password".tr}: $deliveryPassword\n"
              "${"delivery_code".tr}: $verifyCode\n\n"
              "$mailLine",
          textConfirm: "dialog_confirm".tr,
          onConfirm: () {
            Get.back();
            Get.back();
          },
        );
      } else {
        Get.snackbar(
          "delivery_snackbar_error_title".tr,
          response['message'] ?? "delivery_generic_error".tr,
        );
      }
    } else {
      Get.snackbar(
        "delivery_snackbar_error_title".tr,
        "delivery_add_failed".tr,
      );
    }
    update();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}

