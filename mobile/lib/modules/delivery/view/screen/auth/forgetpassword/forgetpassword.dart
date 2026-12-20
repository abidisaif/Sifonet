import 'package:sifonet/modules/delivery/controller/forgetpassword/forgetpassword_controller.dart';
import 'package:sifonet/modules/delivery/core/class/statusrequest.dart';
import 'package:sifonet/modules/delivery/core/constant/color.dart';
import 'package:sifonet/modules/delivery/view/widget/auth/custombuttomauth.dart';
import 'package:sifonet/modules/delivery/view/widget/auth/customtextbodyauth.dart';
import 'package:sifonet/modules/delivery/view/widget/auth/customtextformauth.dart';
import 'package:sifonet/modules/delivery/view/widget/auth/customtexttitleauth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgetPassword extends StatelessWidget {
  const ForgetPassword({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: AppColor.backgroundcolor,
        elevation: 0.0,
        title: Text(
          '14'.tr,
          style: Theme.of(
            context,
          ).textTheme.displayLarge!.copyWith(color: AppColor.grey),
        ),
      ),
      body: GetBuilder<ForgetPasswordControllerImp>(
        init: ForgetPasswordControllerImp(),
        builder: (controller) =>
            controller.statusRequest == StatusRequest.loading
            ? const Center(child: CircularProgressIndicator())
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
                      CustomTextTitleAuth(text: "27".tr),
                      const SizedBox(height: 10),
                      CustomTextBodyAuth(text: "29".tr),
                      const SizedBox(height: 15),
                      CustomTextFormAuth(
                        isNumber: false,
                        mycontroller: controller.email,
                        hinttext: "12".tr,
                        labeltext: "18".tr,
                        iconData: Icons.email_outlined,
                        valid: (val) {
                          if (val == null || val.isEmpty) {
                            return "email_required".tr;
                          }
                          if (!GetUtils.isEmail(val)) {
                            return "email_invalid".tr;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      CustomButtomAuth(
                        text: "30".tr,
                        onPressed: () {
                          controller.checkemail();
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
