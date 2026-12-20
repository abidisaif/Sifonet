import 'package:sifonet/modules/delivery/controller/forgetpassword/verifycode_controller.dart';
import 'package:sifonet/modules/delivery/core/class/statusrequest.dart';
import 'package:sifonet/modules/delivery/core/constant/color.dart';
import 'package:sifonet/modules/delivery/view/widget/auth/customtextbodyauth.dart';
import 'package:sifonet/modules/delivery/view/widget/auth/customtexttitleauth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:get/get.dart';

class VerifyCode extends StatelessWidget {
  const VerifyCode({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<VerifyCodeControllerImp>(
      init: VerifyCodeControllerImp(),
      builder: (controller) => Scaffold(
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: AppColor.backgroundcolor,
          elevation: 0.0,
          title: Text(
            'verification_code'.tr,
            style: Theme.of(
              context,
            ).textTheme.displayLarge!.copyWith(color: AppColor.grey),
          ),
        ),
        body: Container(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
          child: ListView(
            children: [
              const SizedBox(height: 20),
              CustomTextTitleAuth(text: "check_code".tr),
              const SizedBox(height: 10),
              CustomTextBodyAuth(
                text: "${"please_enter_code_sent_to".tr} ${controller.email}",
              ),
              const SizedBox(height: 15),
              OtpTextField(
                fieldWidth: 50.0,
                borderRadius: BorderRadius.circular(20),
                numberOfFields: 5,
                borderColor: const Color(0xFF512DA8),
                showFieldAsBox: true,
                onSubmit: (String verificationCode) {
                  controller.goToResetPassword(verificationCode);
                },
              ),
              const SizedBox(height: 20),

              TextButton(
                onPressed: controller.statusRequest == StatusRequest.loading
                    ? null
                    : controller.resendCode,
                child: Text(
                  "resend_code".tr,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColor.primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
