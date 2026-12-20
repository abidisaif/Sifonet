import 'dart:async';
import 'package:sifonet/core/class/statusrequest.dart';
import 'package:sifonet/core/functions/handingdatacontroller.dart';
import 'package:sifonet/data/datasource/remote/coupon_data.dart';
import 'package:sifonet/data/datasource/remote/orders/details_data.dart';
import 'package:sifonet/data/model/couponmodel.dart';
import 'package:sifonet/data/model/cartmodel.dart';
import 'package:sifonet/data/model/ordersmodel.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class OrdersDetailsController extends GetxController {
  OrdersDetailsData ordersDetailsData = OrdersDetailsData(Get.find());
  CouponData couponData = CouponData(Get.find());

  List<CartModel> data = [];

  late StatusRequest statusRequest;

  late OrdersModel ordersModel;

  Completer<GoogleMapController>? completercontroller;

  List<Marker> markers = [];

  double? lat;
  double? long;

  CameraPosition? cameraPosition;
  int couponDiscount = 0;

  intialData() {
    if (ordersModel.ordersType == "0") {
      final String? latStr = ordersModel.addressLat;
      final String? lngStr = ordersModel.addressLong;

      if (latStr == null || lngStr == null) return;

      final double? latVal = double.tryParse(latStr);
      final double? lngVal = double.tryParse(lngStr);

      if (latVal == null || lngVal == null) return;

      cameraPosition = CameraPosition(
        target: LatLng(latVal, lngVal),
        zoom: 12.4746,
      );
      markers.add(
        Marker(markerId: const MarkerId("1"), position: LatLng(latVal, lngVal)),
      );
    }
  }

  Future<void> loadCouponDiscount() async {
    couponDiscount = 0;

    final String? couponId = ordersModel.ordersCoupon;
    if (couponId == null || couponId.isEmpty || couponId == "0") {
      update();
      return;
    }

    final response = await couponData.getData();
    final status = handlingData(response);

    if (StatusRequest.success == status && response['status'] == 'success') {
      final List couponList = response['data'] ?? [];
      for (final item in couponList) {
        final coupon = CouponModel.fromJson(item);
        if (coupon.couponId == couponId) {
          couponDiscount = int.tryParse(coupon.couponDiscount ?? '0') ?? 0;
          break;
        }
      }
    }

    update();
  }

  @override
  void onInit() {
    ordersModel = Get.arguments['ordersmodel'];
    // Debug: log address values to help diagnose missing map coordinates
    print(
      'OrdersDetailsController.onInit - addressLat: ${ordersModel.addressLat}, addressLong: ${ordersModel.addressLong}',
    );
    print(
      'OrdersDetailsController.onInit - addressCity: ${ordersModel.addressCity}, addressStreet: ${ordersModel.addressStreet}',
    );
    intialData();
    loadCouponDiscount();
    getData();
    super.onInit();
  }

  getData() async {
    statusRequest = StatusRequest.loading;

    var response = await ordersDetailsData.getData(ordersModel.ordersId!);

    print("=============================== Controller $response ");

    statusRequest = handlingData(response);

    if (StatusRequest.success == statusRequest) {
      // Start backend
      if (response['status'] == "success") {
        List listdata = response['data'];
        data.addAll(listdata.map((e) => CartModel.fromJson(e)));
      } else {
        statusRequest = StatusRequest.failure;
      }
      // End
    }
    update();
  }
}
