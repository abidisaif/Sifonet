import 'package:sifonet/modules/delivery/controller/auth/verfiycodesignup_controller.dart';
import 'package:sifonet/modules/delivery/core/class/statusrequest.dart';
import 'package:sifonet/modules/delivery/core/constant/color.dart';
import 'package:sifonet/modules/delivery/view/widget/auth/customtextbodyauth.dart';
import 'package:sifonet/modules/delivery/view/widget/auth/customtexttitleauth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:get/get.dart';

class VerfiyCodeSignUp extends StatelessWidget {
  const VerfiyCodeSignUp({super.key});

  @override
  Widget build(BuildContext context) {
    // Ø§Ù„Ø­ØµÙˆÙ„ Ø¹Ù„Ù‰ Ø§Ù„Ø¨Ø±ÙŠØ¯ Ø§Ù„Ø¥Ù„ÙƒØªØ±ÙˆÙ†ÙŠ Ù…Ù† Get.arguments
    final email = Get.arguments['email'] ?? '';

    // Ø¥Ù†Ø´Ø§Ø¡ Controller ÙˆØªÙ…Ø±ÙŠØ± Ø§Ù„Ø¨Ø±ÙŠØ¯ Ø§Ù„Ø¥Ù„ÙƒØªØ±ÙˆÙ†ÙŠ
    final controller = Get.put(
      VerifyCodeSignUpControllerImp(),
      permanent: true,
    );
    controller.email = email;

    return Scaffold(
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
      body: GetBuilder<VerifyCodeSignUpControllerImp>(
        builder: (_) {
          return Stack(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 15,
                  horizontal: 30,
                ),
                child: ListView(
                  children: [
                    const SizedBox(height: 20),
                    CustomTextTitleAuth(text: "check_code".tr),
                    const SizedBox(height: 10),
                    CustomTextBodyAuth(
                      text: "${"please_enter_code_sent_to".tr} $email",
                    ),
                    const SizedBox(height: 15),
                    OtpTextField(
                      fieldWidth: 50.0,
                      borderRadius: BorderRadius.circular(20),
                      numberOfFields: 5,
                      borderColor: const Color(0xFF512DA8),
                      showFieldAsBox: true,
                      onSubmit: (String verificationCode) {
                        controller.checkCode(verificationCode);
                      },
                    ),
                    const SizedBox(height: 20),

                    GetBuilder<VerifyCodeSignUpControllerImp>(
                      builder: (controller) => TextButton(
                        onPressed:
                            controller.statusRequest == StatusRequest.loading
                            ? null
                            : () {
                                controller.resendCode();
                              },
                        child: Text(
                          "resend_code".tr,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (controller.statusRequest == StatusRequest.loading)
                Container(
                  color: Colors.black.withOpacity(0.3),
                  child: const Center(child: CircularProgressIndicator()),
                ),
            ],
          );
        },
      ),
    );
  }
}
