import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/controller/address/adddetails_controller.dart';
import 'package:sifonet/core/class/handlingdataview.dart';
import 'package:sifonet/core/shared/custombutton.dart';
import 'package:sifonet/view/widget/auth/customtextformauth.dart';

class AddressAddDetails extends StatelessWidget {
  const AddressAddDetails({super.key});

  @override
  Widget build(BuildContext context) {
    AddAddressDetailsController controller = Get.put(
      AddAddressDetailsController(),
    );
    return Scaffold(
      appBar: AppBar(title: Text("add_details_address".tr)),

      body: Container(
        padding: EdgeInsets.all(15),
        child: GetBuilder<AddAddressDetailsController>(
          builder: (controller) => HandlingDataView(
            statusRequest: controller.statusRequest,
            widget: ListView(
              children: [
                CustomTextFormAuth(
                  hinttext: "city".tr,
                  labeltext: "city".tr,
                  iconData: Icons.location_city,
                  mycontroller: controller.city,
                  valid: (val) {},
                  isNumber: false,
                ),
                CustomTextFormAuth(
                  hinttext: "street".tr,
                  labeltext: "street".tr,
                  iconData: Icons.streetview,
                  mycontroller: controller.street,
                  valid: (val) {},
                  isNumber: false,
                ),
                CustomTextFormAuth(
                  hinttext: "name".tr,
                  labeltext: "name".tr,
                  iconData: Icons.near_me,
                  mycontroller: controller.name,
                  valid: (val) {},
                  isNumber: false,
                ),
                CustomButton(
                  text: "add".tr,
                  onPressed: () {
                    controller.addAddress();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
