import 'package:sifonet/controller/notification_controller.dart';
import 'package:sifonet/core/class/handlingdataview.dart';
import 'package:sifonet/core/constant/color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jiffy/jiffy.dart';

class NotificationView extends StatelessWidget {
  const NotificationView({super.key});

  @override
  Widget build(BuildContext context) {
    NotificationController controller = Get.put(NotificationController());
    return Container(
      child: GetBuilder<NotificationController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: Container(
            padding: const EdgeInsets.all(10),
            child: ListView(
              children: [
                Center(
                  child: Text(
                    "notification".tr,
                    style: TextStyle(
                      fontSize: 18,
                      color: AppColor.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ...List.generate(
                  controller.data.length,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    child: Stack(
                      children: [
                        ListTile(
                          title: Text(
                            controller.translateNotification(
                              controller.data[index]['notification_title']
                                  ?.toString(),
                            ),
                          ),
                          subtitle: Text(
                            controller.translateNotification(
                              controller.data[index]['notification_body']
                                  ?.toString(),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 5,
                          child: Text(
                            Jiffy.parse(
                              controller.data[index]['notification_datetime'],
                              pattern: "yyyy-MM-dd",
                            ).fromNow(),

                            style: const TextStyle(
                              color: AppColor.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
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
