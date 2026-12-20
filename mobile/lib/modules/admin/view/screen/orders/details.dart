// ignore_for_file: prefer_const_literals_to_create_immutables, prefer_const_constructors

import 'package:sifonet/modules/admin/controller/orders/details_controller.dart';
import 'package:sifonet/core/functions/localized_text.dart';
import 'package:sifonet/modules/admin/core/class/handlingdataview.dart';
import 'package:sifonet/modules/admin/core/constant/color.dart';
import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class OrdersDetails extends StatelessWidget {
  const OrdersDetails({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(OrdersDetailsController());
    return Scaffold(
      appBar: AppBar(title: Text('82'.tr)),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: GetBuilder<OrdersDetailsController>(
          builder: ((controller) => HandlingDataView(
            statusRequest: controller.statusRequest,
            widget: ListView(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Column(
                      children: [
                        Table(
                          children: [
                            TableRow(
                              children: [
                                Text(
                                  "92".tr,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColor.primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "93".tr,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColor.primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "94".tr,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColor.primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            // TableRow(children: [
                            //   Text("Macbook m1", textAlign: TextAlign.center),
                            //   Text("2", textAlign: TextAlign.center),
                            //   Text("1200", textAlign: TextAlign.center),
                            // ]),
                            ...List.generate(
                              controller.data.length,
                              (index) => TableRow(
                                children: [
                                  Text(
                                    localizedText(
                                      controller.data[index].itemsName,
                                      controller.data[index].itemsNameAr,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  Text(
                                    "${controller.data[index].countitems}",
                                    textAlign: TextAlign.center,
                                  ),
                                  Text(
                                    "${controller.data[index].itemsprice}",
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            "96".tr.replaceFirst(
                              "{price}",
                              "${controller.ordersModel.ordersTotalprice}",
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColor.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (controller.ordersModel.ordersType == "0")
                  Card(
                    child: Container(
                      child: ListTile(
                        title: Text(
                          "95".tr,
                          style: TextStyle(
                            color: AppColor.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          "${controller.ordersModel.addressCity} ${controller.ordersModel.addressStreet}",
                        ),
                      ),
                    ),
                  ),
                if (controller.ordersModel.ordersDelivery != null ||
                    controller.ordersModel.deliveryName != null ||
                    controller.ordersModel.deliveryPhone != null)
                  Card(
                    child: ListTile(
                      title: Text(
                        "delivery_agent".tr,
                        style: TextStyle(
                          color: AppColor.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (controller.ordersModel.deliveryName != null)
                            Text(
                              "${"name".tr}: ${controller.ordersModel.deliveryName}",
                            ),
                          if (controller.ordersModel.deliveryPhone != null)
                            Text(
                              "${"delivery_phone".tr}: ${controller.ordersModel.deliveryPhone}",
                            ),
                          if (controller.ordersModel.ordersDelivery != null)
                            Text(
                              "${"delivery_id".tr}: ${controller.ordersModel.ordersDelivery}",
                            ),
                        ],
                      ),
                    ),
                  ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'tracking'.tr,
                          style: TextStyle(
                            color: AppColor.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed:
                                controller.ordersModel.ordersDelivery != null
                                ? () {
                                    Get.toNamed(
                                      AppRoute.tracking,
                                      arguments: {
                                        'ordersmodel': controller.ordersModel,
                                        'trackingMode': 'admin',
                                      },
                                    );
                                  }
                                : null,
                            icon: const Icon(Icons.my_location_outlined),
                            label: Text('orders_tracking'.tr),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColor.primaryColor,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: Colors.grey.shade400,
                              disabledForegroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                        if (controller.ordersModel.ordersDelivery == null) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Le tracking s\'affichera après l\'assignation du livreur.',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (controller.ordersModel.ordersType == "0")
                  Card(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      height: 300,
                      width: double.infinity,
                      child: GoogleMap(
                        mapType: MapType.normal,
                        markers: controller.markers.toSet(),
                        initialCameraPosition: controller.cameraPosition!,
                        onMapCreated: (GoogleMapController controllermap) {
                          controller.completercontroller?.complete(
                            controllermap,
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          )),
        ),
      ),
    );
  }
}
