import 'package:jiffy/jiffy.dart' show Jiffy;
import 'package:sifonet/modules/admin/controller/orders/pending_controller.dart';
import 'package:sifonet/modules/admin/core/constant/color.dart';
import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:sifonet/modules/admin/data/model/ordersmodel.dart';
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
                          text: '${"97".tr.replaceFirst("#{id}", "")} ',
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
                  overflow: TextOverflow.ellipsis,
                ),

                // Text(listdata.ordersDatetime!)
              ],
            ),
            Divider(),
            // Text(
            //   "Order Type : ${controller.printOrderType(listdata.ordersType!)}",
            // ),
            Text("98".tr.replaceFirst("{price}", "${listdata.ordersPrice}")),
            Text(
              "99".tr.replaceFirst(
                "{price}",
                "${listdata.ordersPricedelivery}",
              ),
            ),
            Text(
              "100".tr.replaceFirst(
                "{method}",
                controller.printPaymentMethod(listdata.ordersPaymentmethod!),
              ),
            ),
            // Text(
            //   "Order Status : ${controller.printOrderStatus(listdata.ordersStatus!)} ",
            // ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    "103".tr.replaceFirst(
                      "{price}",
                      "${listdata.ordersTotalprice}",
                    ),
                    style: const TextStyle(
                      color: AppColor.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                MaterialButton(
                  onPressed: () {
                    Get.toNamed(
                      AppRoute.ordersdetails,
                      arguments: {"ordersmodel": listdata},
                    );
                  },
                  color: AppColor.thirdColor,
                  textColor: AppColor.secondColor,
                  child: Text("104".tr),
                ),
                SizedBox(width: 10),
                if (listdata.ordersStatus == "0")
                  MaterialButton(
                    onPressed: () {
                      controller.approveOrders(
                        listdata.ordersUsersid!,
                        listdata.ordersId!,
                      );
                    },
                    color: AppColor.thirdColor,
                    textColor: AppColor.secondColor,
                    child: Text("105".tr),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
