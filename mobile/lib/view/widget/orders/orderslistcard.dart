import 'package:jiffy/jiffy.dart' show Jiffy;
import 'package:sifonet/controller/orders/pending_controller.dart';
import 'package:sifonet/core/constant/color.dart';
import 'package:sifonet/core/constant/routes.dart';
import 'package:sifonet/data/model/ordersmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CardOrdersList extends GetView<OrdersPendingController> {
  final OrdersModel listdata;
  const CardOrdersList({super.key, required this.listdata});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '${"order_number".tr} ',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        TextSpan(
                          text: '#${listdata.ordersId}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  Jiffy.parse(
                    listdata.ordersDatetime!,
                    pattern: "yyyy-MM-dd HH:mm:ss",
                  ).fromNow(),
                  style: const TextStyle(
                    color: AppColor.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Text(listdata.ordersDatetime!)
              ],
            ),
            Divider(),
            Text(
              "${"order_type".tr} : ${controller.printOrderType(listdata.ordersType!)}",
            ),
            Text(
              "${"order_price".tr} : ${listdata.ordersPrice} ${"currency_tnd".tr}",
            ),
            Text(
              "${"delivery_price".tr} : ${listdata.ordersPricedelivery} ${"currency_tnd".tr} ",
            ),
            Text(
              "${"payment_method".tr} : ${controller.printPaymentMethod(listdata.ordersPaymentmethod!)} ",
            ),
            Text(
              "${"order_status".tr} : ${controller.printOrderStatus(listdata.ordersStatus!)} ",
            ),
            const Divider(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${"total_price".tr} : ${listdata.ordersTotalprice} ${"currency_tnd".tr} ",
                  style: const TextStyle(
                    color: AppColor.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    MaterialButton(
                      onPressed: () {
                        Get.toNamed(
                          AppRoute.ordersdetails,
                          arguments: {"ordersmodel": listdata},
                        );
                      },
                      color: AppColor.thirdColor,
                      textColor: AppColor.secondColor,
                      child: Text("details".tr),
                    ),
                    if (listdata.ordersStatus! == "0")
                      MaterialButton(
                        onPressed: () {
                          controller.deleteOrder(listdata.ordersId!);
                        },
                        color: AppColor.thirdColor,
                        textColor: AppColor.secondColor,
                        child: Text("delete".tr),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
