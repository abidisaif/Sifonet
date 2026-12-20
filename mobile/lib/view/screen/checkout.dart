import 'package:sifonet/controller/checkout_controller.dart';
import 'package:sifonet/core/class/handlingdataview.dart';
import 'package:sifonet/core/constant/color.dart';
import 'package:sifonet/core/constant/imgaeasset.dart';
import 'package:sifonet/core/constant/routes.dart';
import 'package:sifonet/view/widget/checkout/carddeliveerytype.dart';
import 'package:sifonet/view/widget/checkout/cardpaymentmethod.dart';
import 'package:sifonet/view/widget/checkout/cardshippingaddress.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Checkout extends StatelessWidget {
  const Checkout({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    CheckoutController controller = Get.put(CheckoutController());
    return Scaffold(
      appBar: AppBar(title: Text("checkout".tr)),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: MaterialButton(
          color: AppColor.secondColor,
          textColor: Colors.white,
          onPressed: () {
            controller.checkout();
          },
          child: Text(
            "checkout".tr,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
      ),
      body: GetBuilder<CheckoutController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: Container(
            padding: const EdgeInsets.all(20),
            child: ListView(
              children: [
                Text(
                  "choose_payment_method".tr,
                  style: TextStyle(
                    color: AppColor.secondColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () {
                    controller.choosePaymentMethod("0");
                  },
                  child: CardPaymentMethodCheckout(
                    title: "cash_on_delivery".tr,
                    isActive: controller.paymentMethod == "0" ? true : false,
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () {
                    controller.choosePaymentMethod("1");
                  },
                  child: CardPaymentMethodCheckout(
                    title: "payment_cards".tr,
                    isActive: controller.paymentMethod == "1" ? true : false,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "choose_delivery_type".tr,
                  style: TextStyle(
                    color: AppColor.secondColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        controller.chooseDeliveryType("0");
                      },
                      child: CardDeliveryTypeCheckout(
                        imagename: AppImageAsset.deliveryImage2,
                        title: "delivery".tr,
                        active: controller.deliveryType == "0" ? true : false,
                      ),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: () {
                        controller.chooseDeliveryType("1");
                      },
                      child: CardDeliveryTypeCheckout(
                        imagename: AppImageAsset.drivethruImage,
                        title: "receive".tr,
                        active: controller.deliveryType == "1" ? true : false,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (controller.deliveryType == "0")
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (controller.dataaddress.isNotEmpty)
                        Text(
                          "shipping_address".tr,
                          style: TextStyle(
                            color: AppColor.secondColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),

                      if (controller.dataaddress.isEmpty)
                        InkWell(
                          onTap: () {
                            Get.toNamed(AppRoute.addressadd);
                          },
                          child: Container(
                            child: Center(
                              child: Text(
                                "shipping_address_required_add_here".tr,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColor.primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),

                      const SizedBox(height: 10),
                      ...List.generate(
                        controller.dataaddress.length,
                        (index) => InkWell(
                          onTap: () {
                            controller.chooseShippingAddress(
                              controller.dataaddress[index].addressId!,
                            );
                          },
                          child: CardShppingAddressCheckout(
                            title:
                                "${controller.dataaddress[index].addressName}",
                            body:
                                "${controller.dataaddress[index].addressCity} ${controller.dataaddress[index].addressStreet}",
                            isactive:
                                controller.addressid ==
                                    controller.dataaddress[index].addressId
                                ? true
                                : false,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
