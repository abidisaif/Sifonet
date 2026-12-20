import 'package:sifonet/modules/admin/controller/categories/edit_controller.dart';
import 'package:sifonet/modules/admin/core/class/handlingdataview.dart';
import 'package:sifonet/modules/admin/core/constant/color.dart';

import 'package:sifonet/modules/admin/core/functions/validinput.dart';
import 'package:sifonet/modules/admin/core/shared/custombutton.dart';
import 'package:sifonet/modules/admin/core/shared/customtextformglobal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

class CategoriesEdit extends StatelessWidget {
  const CategoriesEdit({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(CategoriesEditController());
    return Scaffold(
      appBar: AppBar(title: Text('57'.tr)),
      body: GetBuilder<CategoriesEditController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest!,
          widget: Container(
            padding: EdgeInsets.all(10),
            child: Form(
              key: controller.formState,
              child: ListView(
                children: [
                  CustomTextFormGlobal(
                    hinttext: "58".tr,
                    labeltext: "58".tr,
                    iconData: Icons.category,
                    mycontroller: controller.name,
                    valid: (val) {
                      return validInput(val!, 1, 30, "");
                    },
                    isNumber: false,
                  ),
                  CustomTextFormGlobal(
                    hinttext: "59".tr,
                    labeltext: "59".tr,
                    iconData: Icons.category,
                    mycontroller: controller.namear,
                    valid: (val) {
                      return validInput(val!, 1, 30, "");
                    },
                    isNumber: false,
                  ),

                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: MaterialButton(
                      color: AppColor.thirdColor,
                      textColor: AppColor.secondColor,
                      onPressed: () {
                        controller.chooseImage();
                      },
                      child: Text("60".tr),
                    ),
                  ),

                  if (controller.file != null)
                    SvgPicture.file(controller.file!),
                  CustomButton(
                    text: "62".tr,
                    onPressed: () {
                      controller.editData();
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

