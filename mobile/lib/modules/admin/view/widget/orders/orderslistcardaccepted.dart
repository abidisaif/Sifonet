import 'package:sifonet/modules/admin/controller/orders/accepted_controller.dart';
import 'package:jiffy/jiffy.dart' show Jiffy;
import 'package:sifonet/modules/admin/core/constant/color.dart';
import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:sifonet/modules/admin/data/model/ordersmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CardOrdersListAccepted extends GetView<OrdersAcceptedController> {
  final OrdersModel listdata;
  const CardOrdersListAccepted({super.key, required this.listdata});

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
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  "103".tr.replaceFirst("{price}", "${listdata.ordersId}"),
                  style: const TextStyle(
                    color: AppColor.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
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
                MaterialButton(
                  onPressed: listdata.ordersDelivery != null
                      ? () {
                          Get.toNamed(
                            AppRoute.tracking,
                            arguments: {
                              "ordersmodel": listdata,
                              "trackingMode": "admin",
                            },
                          );
                        }
                      : null,
                  color: AppColor.primaryColor,
                  textColor: Colors.white,
                  disabledColor: Colors.grey.shade400,
                  disabledTextColor: Colors.white,
                  child: Text("tracking".tr),
                ),
                if (listdata.ordersStatus == "1")
                  MaterialButton(
                    onPressed: () {
                      controller.donePrepare(
                        listdata.ordersId!,
                        listdata.ordersUsersid!,
                        listdata.ordersType!,
                      );
                    },
                    color: AppColor.thirdColor,
                    textColor: AppColor.secondColor,
                    child: Text("106".tr),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
