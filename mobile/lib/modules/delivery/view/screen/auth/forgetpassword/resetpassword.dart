import 'package:sifonet/modules/delivery/controller/forgetpassword/resetpassword_controller.dart';
import 'package:sifonet/modules/delivery/core/class/statusrequest.dart';
import 'package:sifonet/modules/delivery/core/constant/color.dart';
import 'package:sifonet/modules/delivery/core/functions/validinput.dart';
import 'package:sifonet/modules/delivery/view/widget/auth/custombuttomauth.dart';
import 'package:sifonet/modules/delivery/view/widget/auth/customtextbodyauth.dart';
import 'package:sifonet/modules/delivery/view/widget/auth/customtextformauth.dart';
import 'package:sifonet/modules/delivery/view/widget/auth/customtexttitleauth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ResetPassword extends StatelessWidget {
  const ResetPassword({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ResetPasswordControllerImp>(
      init: ResetPasswordControllerImp(),
      builder: (controller) => Scaffold(
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: AppColor.backgroundcolor,
          elevation: 0.0,
          title: Text(
            'reset_your_password'.tr,
            style: Theme.of(
              context,
            ).textTheme.displayLarge!.copyWith(color: AppColor.grey),
          ),
        ),
        body: controller.statusRequest == StatusRequest.loading
            ? Center(child: Text("loading".tr))
            : Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 15,
                  horizontal: 30,
                ),
                child: Form(
                  key: controller.formstate,
                  child: ListView(
                    children: [
                      const SizedBox(height: 20),
                      CustomTextTitleAuth(text: "reset_your_password".tr),
                      const SizedBox(height: 10),
                      CustomTextBodyAuth(
                        text: "please_enter_your_new_password".tr,
                      ),
                      const SizedBox(height: 15),
                      CustomTextFormAuth(
                        isNumber: false,
                        valid: (val) {
                          return validInput(val!, 3, 40, "password");
                        },
                        mycontroller: controller.password,
                        hinttext: "35".tr,
                        iconData: Icons.lock_outline,
                        labeltext: "19".tr,
                      ),
                      CustomTextFormAuth(
                        isNumber: false,
                        valid: (val) {
                          return validInput(val!, 3, 40, "password");
                        },
                        mycontroller: controller.repassword,
                        hinttext: "re_enter_password".tr,
                        iconData: Icons.lock_outline,
                        labeltext: "confirm_password".tr,
                      ),
                      CustomButtomAuth(
                        text: "submit".tr,
                        onPressed: () {
                          controller.goToSuccessResetPassword();
                        },
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
