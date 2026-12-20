// ignore_for_file: prefer_const_literals_to_create_immutables, prefer_const_constructors

import 'package:sifonet/controller/orders/details_controller.dart';
import 'package:sifonet/core/functions/localized_text.dart';
import 'package:sifonet/core/class/handlingdataview.dart';
import 'package:sifonet/core/constant/color.dart';
import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class OrdersDetails extends StatelessWidget {
  const OrdersDetails({super.key});

  @override
  Widget build(BuildContext context) {
    OrdersDetailsController controller = Get.put(OrdersDetailsController());
    return Scaffold(
      appBar: AppBar(title: Text("orders_details".tr)),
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
                                  "item".tr,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColor.primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "qty".tr,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColor.primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "price".tr,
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
                            "${"order_price".tr} : ${controller.ordersModel.ordersPrice ?? '0'} ${"currency_tnd".tr}",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColor.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(height: 6),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            "${"delivery_price".tr} : ${controller.ordersModel.ordersPricedelivery ?? '0'} ${"currency_tnd".tr}",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColor.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(height: 6),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            "${"coupon_discount".tr} : ${controller.couponDiscount}%",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColor.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(height: 6),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            "${"total_price".tr} : ${controller.ordersModel.ordersTotalprice} ${"currency_tnd".tr}",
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
                          "shipping_address".tr,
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
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              "delivery_agent".tr,
                              style: TextStyle(
                                color: AppColor.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (controller.ordersModel.ordersDelivery !=
                                    null)
                                  Text(
                                    "${"delivery_id".tr}: ${controller.ordersModel.ordersDelivery}",
                                  ),
                                if (controller.ordersModel.deliveryName != null)
                                  Text(
                                    "${"name".tr}: ${controller.ordersModel.deliveryName}",
                                  ),
                                if (controller.ordersModel.deliveryPhone !=
                                    null)
                                  Text(
                                    "${"delivery_phone".tr}: ${controller.ordersModel.deliveryPhone}",
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox.shrink(),
                          if (controller.ordersModel.ordersDelivery == null)
                            const SizedBox(height: 8),
                          if (controller.ordersModel.ordersDelivery == null)
                            const Text(
                              'Informations du livreur affichées quand un livreur est assigné.',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox.shrink(),
                if (controller.ordersModel.ordersType == "0")
                  Card(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 300,
                            width: double.infinity,
                            child: controller.cameraPosition == null
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const SizedBox(height: 16),
                                      Text(
                                        'location_unavailable'.tr,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.black54,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      SizedBox(
                                        height: 180,
                                        child: GoogleMap(
                                          mapType: MapType.normal,
                                          initialCameraPosition: CameraPosition(
                                            target: LatLng(36.8065, 10.1815),
                                            zoom: 6,
                                          ),
                                          myLocationEnabled: false,
                                          zoomControlsEnabled: false,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      ElevatedButton(
                                        onPressed: () {
                                          controller.intialData();
                                          controller.update();
                                        },
                                        child: Text('Réessayer'),
                                      ),
                                    ],
                                  )
                                : GoogleMap(
                                    mapType: MapType.normal,
                                    markers: controller.markers.toSet(),
                                    initialCameraPosition:
                                        controller.cameraPosition!,
                                    onMapCreated:
                                        (GoogleMapController controllermap) {
                                          controller.completercontroller
                                              ?.complete(controllermap);
                                        },
                                  ),
                          ),
                        ],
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
