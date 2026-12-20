// view/screen/auth/forgetpassword/success_resetpassword.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/modules/admin/controller/auth/successresetpassword_controller.dart';
import 'package:sifonet/modules/admin/view/widget/auth/custombuttomauth.dart';
import 'package:sifonet/modules/admin/core/constant/color.dart';

class SuccessResetPassword extends StatelessWidget {
  const SuccessResetPassword({super.key});

  @override
  Widget build(BuildContext context) {
    final SuccessResetPasswordControllerImp controller = Get.put(
      SuccessResetPasswordControllerImp(),
    );

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle_outline,
                size: 100,
                color: AppColor.primaryColor,
              ),
              const SizedBox(height: 20),
              Text(
                "Password Reset Successfully",
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              CustomButtomAuth(
                text: "Go to Login",
                onPressed: controller.goToLogin,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

