import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/controller/profile_controller.dart';
import 'package:sifonet/core/class/handlingdataview.dart';
import 'package:sifonet/core/functions/validinput.dart';
import 'package:sifonet/core/shared/custombutton.dart';
import 'package:sifonet/view/widget/auth/customtextformauth.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ProfileController>()) {
      Get.put(ProfileController());
    }

    return Scaffold(
      appBar: AppBar(title: Text('profile'.tr)),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: GetBuilder<ProfileController>(
          builder: (controller) => HandlingDataView(
            statusRequest: controller.statusRequest,
            widget: Form(
              key: controller.formState,
              child: ListView(
                children: [
                  Text(
                    'edit_profile'.tr,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomTextFormAuth(
                    hinttext: 'username'.tr,
                    labeltext: 'username'.tr,
                    iconData: Icons.person,
                    mycontroller: controller.username,
                    valid: (val) => validInput(val!, 3, 40, 'username'),
                    isNumber: false,
                  ),
                  CustomTextFormAuth(
                    hinttext: 'email'.tr,
                    labeltext: 'email'.tr,
                    iconData: Icons.email_outlined,
                    mycontroller: controller.email,
                    valid: (val) => validInput(val!, 5, 100, 'email'),
                    isNumber: false,
                  ),
                  CustomTextFormAuth(
                    hinttext: 'phone'.tr,
                    labeltext: 'phone'.tr,
                    iconData: Icons.phone_outlined,
                    mycontroller: controller.phone,
                    valid: (val) => validInput(val!, 8, 20, 'phone'),
                    isNumber: false,
                  ),
                  CustomButton(
                    text: 'save_profile'.tr,
                    onPressed: controller.saveProfile,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
