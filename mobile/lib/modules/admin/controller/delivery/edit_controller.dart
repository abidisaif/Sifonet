import 'package:sifonet/modules/admin/core/class/statusrequest.dart';
import 'package:sifonet/modules/admin/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/delivery_data.dart';
import 'package:sifonet/modules/admin/data/model/deliverymodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DeliveryEditController extends GetxController {
  DeliveryData deliveryData = DeliveryData(Get.find());

  late DeliveryModel deliveryModel;
  StatusRequest statusRequest = StatusRequest.none;

  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController passwordController;

  Future<void> editDelivery() async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await deliveryData.edit({
      "id": deliveryModel.deliveryId,
      "name": nameController.text,
      "email": emailController.text,
      "phone": phoneController.text,
      "password": passwordController.text,
    });

    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success) {
      if (response['status'] == "success") {
        final deliveryName = response['delivery_name'] ?? nameController.text;
        final deliveryEmail =
            response['delivery_email'] ?? emailController.text;
        final deliveryPhone =
            response['delivery_phone'] ?? phoneController.text;
        final deliveryPassword =
            response['delivery_password'] ?? "delivery_password_unchanged".tr;
        final verifyCode = response['delivery_verifycode'] ?? "";
        final mailStatus = response['mail_status'] ?? "fail";

        final mailLine = mailStatus == "success"
            ? "delivery_mail_sent_success".tr
            : "delivery_mail_sent_fail".tr;

        Get.defaultDialog(
          title: "delivery_credentials_title".tr,
          middleText:
              "${"delivery_name".tr}: $deliveryName\n"
              "${"delivery_email".tr}: $deliveryEmail\n"
              "${"delivery_phone".tr}: $deliveryPhone\n"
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
        "delivery_edit_failed".tr,
      );
    }
    update();
  }

  @override
  void onInit() {
    deliveryModel = Get.arguments['deliveryModel'];
    nameController = TextEditingController(text: deliveryModel.deliveryName);
    emailController = TextEditingController(text: deliveryModel.deliveryEmail);
    phoneController = TextEditingController(text: deliveryModel.deliveryPhone);
    passwordController = TextEditingController();
    super.onInit();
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

