import 'package:sifonet/modules/admin/controller/items/edit_controller.dart';
import 'package:sifonet/modules/admin/core/class/handlingdataview.dart';
import 'package:sifonet/modules/admin/core/constant/color.dart';
import 'package:sifonet/modules/admin/core/functions/validinput.dart';
import 'package:sifonet/modules/admin/core/shared/custombutton.dart';
import 'package:sifonet/modules/admin/core/shared/customdropdownsearch.dart';
import 'package:sifonet/modules/admin/core/shared/customtextformglobal.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ItemsEdit extends StatelessWidget {
  const ItemsEdit({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(ItemsEditController());

    return Scaffold(
      appBar: AppBar(title: Text('67'.tr)),
      body: GetBuilder<ItemsEditController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest!,
          widget: Container(
            padding: const EdgeInsets.all(10),
            child: Form(
              key: controller.formState,
              child: ListView(
                children: [
                  // ================= NAME =================
                  CustomTextFormGlobal(
                    hinttext: "68".tr,
                    labeltext: "68".tr,
                    iconData: Icons.category,
                    mycontroller: controller.name,
                    valid: (val) {
                      return validInput(val!, 1, 30, "");
                    },
                    isNumber: false,
                  ),

                  // ================= NAME AR =================
                  CustomTextFormGlobal(
                    hinttext: "69".tr,
                    labeltext: "69".tr,
                    iconData: Icons.category,
                    mycontroller: controller.namear,
                    valid: (val) {
                      return validInput(val!, 1, 30, "");
                    },
                    isNumber: false,
                  ),

                  // ================= DESC =================
                  CustomTextFormGlobal(
                    hinttext: "70".tr,
                    labeltext: "70".tr,
                    iconData: Icons.description,
                    mycontroller: controller.desc,
                    valid: (val) {
                      return validInput(val!, 1, 200, "");
                    },
                    isNumber: false,
                  ),

                  // ================= DESC AR =================
                  CustomTextFormGlobal(
                    hinttext: "71".tr,
                    labeltext: "71".tr,
                    iconData: Icons.description,
                    mycontroller: controller.descar,
                    valid: (val) {
                      return validInput(val!, 1, 200, "");
                    },
                    isNumber: false,
                  ),

                  // ================= COUNT =================
                  CustomTextFormGlobal(
                    hinttext: "72".tr,
                    labeltext: "72".tr,
                    iconData: Icons.numbers,
                    mycontroller: controller.count,
                    valid: (val) {
                      return validInput(val!, 1, 10, "");
                    },
                    isNumber: true,
                  ),

                  // ================= PRICE =================
                  CustomTextFormGlobal(
                    hinttext: "73".tr,
                    labeltext: "73".tr,
                    iconData: Icons.attach_money,
                    mycontroller: controller.price,
                    valid: (val) {
                      return validInput(val!, 1, 10, "");
                    },
                    isNumber: true,
                  ),

                  // ================= DISCOUNT =================
                  CustomTextFormGlobal(
                    hinttext: "74".tr,
                    labeltext: "74".tr,
                    iconData: Icons.percent,
                    mycontroller: controller.discount,
                    valid: (val) {
                      return validInput(val!, 1, 10, "");
                    },
                    isNumber: true,
                  ),

                  // ================= CATEGORY =================
                  GestureDetector(
                    onTap: () {
                      controller.showDropdown(context);
                    },
                    child: AbsorbPointer(
                      child: CustomDropdownSearch(
                        title: "75".tr,
                        listdata: controller.dropdownlist,
                        dropdownSelectedName: controller.catname!,
                        dropdownSelectedId: controller.catid!,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ================= IMAGE BUTTON =================
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: MaterialButton(
                      color: AppColor.thirdColor,
                      textColor: AppColor.secondColor,
                      onPressed: () {
                        controller.showoptionImage();
                      },
                      child: Text("77".tr),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ================= SHOW IMAGE =================
                  if (controller.file != null)
                    SizedBox(
                      height: 100,
                      child: Image.file(controller.file!, fit: BoxFit.cover),
                    )
                  else
                    Container(
                      height: 100,
                      alignment: Alignment.center,
                      child: Text("78".tr),
                    ),

                  const SizedBox(height: 20),

                  // ================= BUTTON =================
                  CustomButton(
                    text: "79".tr,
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

