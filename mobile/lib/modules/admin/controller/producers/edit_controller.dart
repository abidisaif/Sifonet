import 'dart:io';

import 'package:sifonet/modules/admin/controller/producers/view_controller.dart';
import 'package:sifonet/modules/admin/core/class/statusrequest.dart';
import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:sifonet/modules/admin/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/admin/core/functions/uploadfile.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/producers_data.dart';
import 'package:sifonet/modules/admin/data/model/producersmodel.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class ProducersEditController extends GetxController {
  ProducersData producersData = ProducersData(Get.find());

  GlobalKey<FormState> formState = GlobalKey<FormState>();

  late TextEditingController name;
  late TextEditingController nameAr;
  late TextEditingController description;
  late TextEditingController descriptionAr;

  ProducersModel? producersModel;

  StatusRequest? statusRequest = StatusRequest.none;
  File? file;

  chooseImage() async {
    file = await fileUploadGallery(false);
    update();
  }

  Future<void> editData() async {
    if (formState.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();

      Map<String, dynamic> data = {
        "name": name.text,
        "namear": nameAr.text,
        "description": description.text,
        "descar": descriptionAr.text,
        "imageold": producersModel?.producersImage ?? "",
        "id": producersModel?.producersId.toString() ?? "",
      };

      try {
        var response = await producersData.edit(data, file);
        statusRequest = handlingData(response);
        if (StatusRequest.success == statusRequest) {
          if (response['status'] == "success") {
            Get.offNamed(AppRoute.producersview);
            ProducersController c = Get.find();
            c.getData();
          } else {
            statusRequest = StatusRequest.failure;
            Get.snackbar(
              "error".tr,
              response['message'] ?? "delivery_generic_error".tr,
            );
          }
        }
      } catch (e) {
        statusRequest = StatusRequest.failure;
        Get.snackbar("error".tr, e.toString());
      }

      update();
    }
  }

  @override
  void onInit() {
    producersModel = Get.arguments['producersModel'];
    name = TextEditingController();
    nameAr = TextEditingController();
    description = TextEditingController();
    descriptionAr = TextEditingController();
    name.text = producersModel?.producersName ?? "";
    nameAr.text = producersModel?.producersNameAr ?? "";
    description.text = producersModel?.producersDescription ?? "";
    descriptionAr.text = producersModel?.producersDescriptionAr ?? "";
    super.onInit();
  }
}
