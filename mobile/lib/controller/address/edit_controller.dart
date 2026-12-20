import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:sifonet/controller/address/view_controller.dart';
import 'package:sifonet/core/class/statusrequest.dart';
import 'package:sifonet/core/functions/handingdatacontroller.dart';
import 'package:sifonet/core/services/services.dart';
import 'package:sifonet/data/datasource/remote/address_data.dart';
import 'package:sifonet/data/model/addressmodel.dart';

class AddressEditController extends GetxController {
  final AddressData addressData = AddressData(Get.find());
  final MyServices myServices = Get.find();

  final GlobalKey<FormState> formState = GlobalKey<FormState>();

  late TextEditingController name;
  late TextEditingController city;
  late TextEditingController street;

  AddressModel? addressModel;
  String? lat;
  String? long;

  StatusRequest statusRequest = StatusRequest.none;

  void initData() {
    addressModel = Get.arguments['addressModel'] as AddressModel?;
    name = TextEditingController(text: addressModel?.addressName ?? '');
    city = TextEditingController(text: addressModel?.addressCity ?? '');
    street = TextEditingController(text: addressModel?.addressStreet ?? '');
    lat = addressModel?.addressLat;
    long = addressModel?.addressLong;
  }

  Future<void> editAddress() async {
    if (!(formState.currentState?.validate() ?? false)) {
      return;
    }

    statusRequest = StatusRequest.loading;
    update();

    final response = await addressData.editData(
      addressModel?.addressId ?? '',
      name.text,
      city.text,
      street.text,
      lat ?? '',
      long ?? '',
    );

    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success &&
        response['status'] == 'success') {
      if (Get.isRegistered<AddressViewController>()) {
        final controller = Get.find<AddressViewController>();
        controller.data.clear();
        await controller.getData();
      }
      Get.back();
      Get.snackbar('success'.tr, 'now_you_can_order_to_this_address'.tr);
      return;
    }

    if (statusRequest == StatusRequest.success) {
      statusRequest = StatusRequest.failure;
    }

    update();
  }

  @override
  void onInit() {
    initData();
    super.onInit();
  }
}
