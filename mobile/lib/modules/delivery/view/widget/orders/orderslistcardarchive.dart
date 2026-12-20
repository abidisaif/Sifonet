import 'package:sifonet/modules/delivery/controller/orders/archive_controller.dart';
import 'package:sifonet/modules/delivery/core/constant/color.dart';
import 'package:sifonet/modules/delivery/core/constant/routes.dart';
import 'package:sifonet/modules/delivery/data/model/ordersmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jiffy/jiffy.dart';

class CardOrdersListArchive extends GetView<OrdersArchiveController> {
  final OrdersModel listdata;

  const CardOrdersListArchive({super.key, required this.listdata});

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
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                // Text(listdata.ordersDatetime!)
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
              ],
            ),
            const Divider(),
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
