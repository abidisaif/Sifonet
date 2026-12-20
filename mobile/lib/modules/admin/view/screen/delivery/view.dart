import 'package:sifonet/modules/admin/controller/delivery/view_controller.dart';
import 'package:sifonet/modules/admin/core/class/handlingdataview.dart';
// removed unused routes import
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DeliveryView extends StatelessWidget {
  const DeliveryView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(DeliveryViewController());
    return Scaffold(
      appBar: AppBar(title: Text("delivery_list_title".tr)),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.toNamed("/deliveryadd");
        },
        child: Icon(Icons.add),
      ),
      body: GetBuilder<DeliveryViewController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: WillPopScope(
            onWillPop: () {
              return controller.myback();
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: ListView.builder(
                itemCount: controller.data.length,
                itemBuilder: (context, index) {
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 8),
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "${"delivery_name".tr}: ${controller.data[index].deliveryName}",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    SizedBox(height: 5),
                                    Text(
                                      "${"delivery_email".tr}: ${controller.data[index].deliveryEmail}",
                                      style: TextStyle(fontSize: 14),
                                    ),
                                    SizedBox(height: 5),
                                    Text(
                                      "${"delivery_phone".tr}: ${controller.data[index].deliveryPhone}",
                                      style: TextStyle(fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      controller.data[index].deliveryApprove ==
                                          "1"
                                      ? Colors.green.withOpacity(0.2)
                                      : Colors.orange.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  controller.data[index].deliveryApprove == "1"
                                      ? "delivery_status_approved".tr
                                      : "delivery_status_pending".tr,
                                  style: TextStyle(
                                    color:
                                        controller
                                                .data[index]
                                                .deliveryApprove ==
                                            "1"
                                        ? Colors.green
                                        : Colors.orange,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10),
                          Text(
                            "${"delivery_created_at".tr}: ${controller.data[index].deliveryCreate}",
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              ElevatedButton.icon(
                                icon: Icon(Icons.edit),
                                label: Text("delivery_edit_action".tr),
                                onPressed: () {
                                  controller.goToPageEdit(
                                    controller.data[index],
                                  );
                                },
                              ),
                              if (controller.data[index].deliveryApprove != "1")
                                ElevatedButton.icon(
                                  icon: Icon(Icons.check),
                                  label: Text("delivery_approve_action".tr),
                                  onPressed: () {
                                    Get.defaultDialog(
                                      title: "delivery_confirm_title".tr,
                                      middleText:
                                          "delivery_approve_confirm_message".tr,
                                      textConfirm: "dialog_confirm".tr,
                                      textCancel: "dialog_cancel".tr,
                                      onCancel: () {},
                                      onConfirm: () {
                                        controller.approveDelivery(
                                          controller.data[index].deliveryId!,
                                        );
                                        Get.back();
                                      },
                                    );
                                  },
                                ),
                              ElevatedButton.icon(
                                icon: Icon(Icons.delete_outline),
                                label: Text("delivery_delete_action".tr),
                                onPressed: () {
                                  Get.defaultDialog(
                                    title: "delivery_delete_confirm_title".tr,
                                    middleText:
                                        "delivery_delete_confirm_message".tr,
                                    textConfirm: "dialog_confirm".tr,
                                    textCancel: "dialog_cancel".tr,
                                    onCancel: () {},
                                    onConfirm: () {
                                      controller.deleteDelivery(
                                        controller.data[index].deliveryId!,
                                      );
                                      Get.back();
                                    },
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
