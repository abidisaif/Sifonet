import 'package:sifonet/modules/admin/controller/delivery/add_controller.dart';
import 'package:sifonet/modules/admin/core/class/statusrequest.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DeliveryAdd extends StatelessWidget {
  const DeliveryAdd({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(DeliveryAddController());
    return Scaffold(
      appBar: AppBar(title: Text("delivery_add_title".tr)),
      body: GetBuilder<DeliveryAddController>(
        builder: (controller) => SingleChildScrollView(
          child: Container(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "delivery_add_section_title".tr,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 20),
                TextField(
                  controller: controller.nameController,
                  decoration: InputDecoration(
                    labelText: "delivery_name".tr,
                    hintText: "delivery_name_hint".tr,
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                SizedBox(height: 15),
                TextField(
                  controller: controller.emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: "delivery_email".tr,
                    hintText: "delivery_email_hint".tr,
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                SizedBox(height: 15),
                TextField(
                  controller: controller.phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: "delivery_phone".tr,
                    hintText: "delivery_phone_hint".tr,
                    prefixIcon: Icon(Icons.phone),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                SizedBox(height: 15),
                TextField(
                  controller: controller.passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "delivery_password".tr,
                    hintText: "delivery_password_hint".tr,
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                SizedBox(height: 30),
                controller.statusRequest == StatusRequest.loading
                    ? Center(child: CircularProgressIndicator())
                    : SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            controller.addDelivery();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            "delivery_add_button".tr,
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

