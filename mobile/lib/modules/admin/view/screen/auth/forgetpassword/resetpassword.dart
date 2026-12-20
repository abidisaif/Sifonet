import 'package:sifonet/modules/admin/controller/forgetpassword/resetpassword_controller.dart';
import 'package:sifonet/modules/admin/core/class/statusrequest.dart';
import 'package:sifonet/modules/admin/core/constant/color.dart';
import 'package:sifonet/modules/admin/core/functions/validinput.dart';
import 'package:sifonet/modules/admin/view/widget/auth/custombuttomauth.dart';
import 'package:sifonet/modules/admin/view/widget/auth/customtextbodyauth.dart';
import 'package:sifonet/modules/admin/view/widget/auth/customtextformauth.dart';
import 'package:sifonet/modules/admin/view/widget/auth/customtexttitleauth.dart';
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
            '111'.tr,
            style: Theme.of(
              context,
            ).textTheme.displayLarge!.copyWith(color: AppColor.grey),
          ),
        ),
        body: controller.statusRequest == StatusRequest.loading
            ? Center(child: Text("118".tr))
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
                      CustomTextTitleAuth(text: "120".tr),
                      const SizedBox(height: 10),
                      CustomTextBodyAuth(text: "112".tr),
                      const SizedBox(height: 15),
                      CustomTextFormAuth(
                        isNumber: false,
                        valid: (val) {
                          return validInput(val!, 3, 40, "password");
                        },
                        mycontroller: controller.password,
                        hinttext: "112".tr,
                        iconData: Icons.lock_outline,
                        labeltext: "19".tr,
                      ),
                      CustomTextFormAuth(
                        isNumber: false,
                        valid: (val) {
                          return validInput(val!, 3, 40, "password");
                        },
                        mycontroller: controller.repassword,
                        hinttext: "113".tr,
                        iconData: Icons.lock_outline,
                        labeltext: "113".tr,
                      ),
                      CustomButtomAuth(
                        text: "114".tr,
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

