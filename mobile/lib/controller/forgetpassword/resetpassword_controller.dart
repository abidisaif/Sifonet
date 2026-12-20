import 'package:sifonet/core/class/statusrequest.dart';
import 'package:sifonet/core/constant/routes.dart';
import 'package:sifonet/core/functions/handingdatacontroller.dart';
import 'package:sifonet/data/datasource/remote/forgetpassword/resetpassword.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

abstract class ResetPasswordController extends GetxController {
  resetpassword();
  goToSuccessResetPassword();
}

class ResetPasswordControllerImp extends ResetPasswordController {
  GlobalKey<FormState> formstate = GlobalKey<FormState>();

  ResetPasswordData resetPasswordData = ResetPasswordData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;

  late TextEditingController password;
  late TextEditingController repassword;

  String? email;

  @override
  resetpassword() {
    // يمكن إضافة تحقق مباشر هنا عند الكتابة إذا أردت
  }

  @override
  goToSuccessResetPassword() async {
    String pass = password.text.trim();
    String rePass = repassword.text.trim();

    // تحقق من صحة النموذج
    if (!formstate.currentState!.validate()) {
      Get.defaultDialog(
        title: "warning".tr,
        middleText: "please_fill_all_fields".tr,
      );
      return;
    }

    // تحقق من تطابق كلمات المرور
    if (pass != rePass) {
      Get.defaultDialog(
        title: "warning".tr,
        middleText: "passwords_do_not_match".tr,
      );
      return;
    }

    // التحقق من عدم إرسال كلمة مرور فارغة
    if (pass.isEmpty) {
      Get.defaultDialog(
        title: "warning".tr,
        middleText: "password_cannot_be_empty".tr,
      );
      return;
    }

    statusRequest = StatusRequest.loading;
    update();

    var response = await resetPasswordData.postdata(email!, pass);
    print("================ ResetPassword Controller Response: $response");
    statusRequest = handlingData(response);

    if (StatusRequest.success == statusRequest) {
      if (response['status'] == "success") {
        Get.offNamed(AppRoute.successResetpassword);
      } else {
        Get.defaultDialog(
          title: "warning".tr,
          middleText: "failed_to_reset_password_try_again".tr,
        );
        statusRequest = StatusRequest.failure;
      }
    } else {
      // فشل في الاتصال أو خطأ في السيرفر
      Get.defaultDialog(
        title: "warning".tr,
        middleText: "network_or_server_error".tr,
      );
    }

    update();
  }

  @override
  void onInit() {
    email = Get.arguments['email'];
    password = TextEditingController();
    repassword = TextEditingController();
    super.onInit();
  }

  @override
  void dispose() {
    password.dispose();
    repassword.dispose();
    super.dispose();
  }
}
