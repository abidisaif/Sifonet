import 'package:get/get.dart';
import 'package:sifonet/controller/cart_controller.dart';
import 'package:sifonet/core/class/handlingdataview.dart';
import 'package:sifonet/core/functions/localized_text.dart';
import 'package:sifonet/view/widget/cart/custom_bottom_navgationbar_cart.dart';
import 'package:sifonet/view/widget/cart/customitemscartlist.dart';
import 'package:sifonet/view/widget/cart/topcardCart.dart';
import 'package:flutter/material.dart';

class Cart extends StatelessWidget {
  const Cart({super.key});

  @override
  Widget build(BuildContext context) {
    CartController cartController = Get.put(CartController());
    return Scaffold(
      appBar: AppBar(title: Text("my_cart".tr)),

      bottomNavigationBar: GetBuilder<CartController>(
        builder: (controller) => BottomNavgationBarCart(
          shipping: "10",
          controllercoupon: controller.controllercoupon!,
          onApplyCoupon: () {
            controller.checkcoupon();
          },

          price: "${cartController.priceorders}",
          discount: "${cartController.discountcoupon}%",
          totalprice: "${controller.getTotalPrice()}",
        ),
      ),

      body: GetBuilder<CartController>(
        builder: ((controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: ListView(
            children: [
              SizedBox(height: 10),
              TopCardCart(
                message: "items_in_your_list".trParams({
                  "count": "${cartController.totalcountitems}",
                }),
              ),
              Container(
                padding: EdgeInsets.all(10),
                child: Column(
                  children: [
                    ...List.generate(
                      cartController.data.length,
                      (index) => CustomItemsCartList(
                        onAdd: () async {
                          await cartController.add(
                            cartController.data[index].itemsId!,
                          );
                          cartController.refreshPage();
                        },
                        onRemove: () async {
                          await cartController.delete(
                            cartController.data[index].itemsId!,
                          );
                          cartController.refreshPage();
                        },
                        imagename: "${cartController.data[index].itemsImage}",
                        name: localizedText(
                          cartController.data[index].itemsName,
                          cartController.data[index].itemsNameAr,
                        ),
                        price:
                            "${cartController.data[index].itemsprice} ${"currency_tnd".tr}",
                        count: "${cartController.data[index].countitems}",
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )),
      ),
    );
  }
}
