import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/controller/address/edit_controller.dart';
import 'package:sifonet/core/class/handlingdataview.dart';
import 'package:sifonet/core/functions/validinput.dart';
import 'package:sifonet/core/shared/custombutton.dart';
import 'package:sifonet/view/widget/auth/customtextformauth.dart';

class AddressEdit extends StatelessWidget {
  const AddressEdit({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AddressEditController>()) {
      Get.put(AddressEditController());
    }

    return Scaffold(
      appBar: AppBar(title: Text('edit'.tr)),
      body: Container(
        padding: const EdgeInsets.all(15),
        child: GetBuilder<AddressEditController>(
          builder: (controller) => HandlingDataView(
            statusRequest: controller.statusRequest,
            widget: Form(
              key: controller.formState,
              child: ListView(
                children: [
                  CustomTextFormAuth(
                    hinttext: 'city'.tr,
                    labeltext: 'city'.tr,
                    iconData: Icons.location_city,
                    mycontroller: controller.city,
                    valid: (val) => validInput(val!, 1, 50, ''),
                    isNumber: false,
                  ),
                  CustomTextFormAuth(
                    hinttext: 'street'.tr,
                    labeltext: 'street'.tr,
                    iconData: Icons.streetview,
                    mycontroller: controller.street,
                    valid: (val) => validInput(val!, 1, 80, ''),
                    isNumber: false,
                  ),
                  CustomTextFormAuth(
                    hinttext: 'name'.tr,
                    labeltext: 'name'.tr,
                    iconData: Icons.near_me,
                    mycontroller: controller.name,
                    valid: (val) => validInput(val!, 1, 50, ''),
                    isNumber: false,
                  ),
                  CustomButton(
                    text: 'edit'.tr,
                    onPressed: () {
                      controller.editAddress();
                    },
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
