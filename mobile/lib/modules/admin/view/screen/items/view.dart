import 'package:sifonet/modules/admin/controller/items/view_controller.dart';
import 'package:sifonet/modules/admin/core/class/handlingdataview.dart';
import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:sifonet/modules/admin/linkapi.dart';
import 'package:sifonet/core/functions/localized_text.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:flutter/material.dart';

import 'package:get/get.dart';

class ItemsView extends StatelessWidget {
  const ItemsView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(ItemsController());
    return Scaffold(
      appBar: AppBar(title: Text('81'.tr)),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.toNamed(AppRoute.itemsadd);
        },
        child: Icon(Icons.add),
      ),

      body: GetBuilder<ItemsController>(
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
                  return InkWell(
                    onTap: () {
                      controller.goToPageEdit(controller.data[index]);
                    },
                    child: Card(
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Container(
                              padding: EdgeInsets.all(4),
                              child: CachedNetworkImage(
                                height: 80,
                                imageUrl:
                                    "${AppLink.imagestItems}/${controller.data[index].itemsImage}",
                              ),
                            ),
                          ),

                          Expanded(
                            flex: 3,
                            child: ListTile(
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.delete_outline),
                                    onPressed: () {
                                      Get.defaultDialog(
                                        title: "63".tr,
                                        middleText: "107".tr,
                                        onCancel: () {},
                                        onConfirm: () {
                                          controller.deleteItems(
                                            controller.data[index].itemsId!,
                                            controller.data[index].itemsImage!,
                                          );
                                          Get.back();
                                        },
                                      );
                                    },
                                  ),
                                ],
                              ),
                              subtitle: Text(
                                localizedText(
                                  controller.data[index].categoriesName,
                                  controller.data[index].categoriesNameAr,
                                ),
                              ),
                              title: Text(
                                localizedText(
                                  controller.data[index].itemsName,
                                  controller.data[index].itemsNameAr,
                                ),
                              ),
                            ),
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
