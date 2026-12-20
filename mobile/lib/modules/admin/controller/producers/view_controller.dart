import 'package:sifonet/modules/admin/core/class/statusrequest.dart';
import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:sifonet/modules/admin/core/functions/handingdatacontroller.dart';
import 'package:sifonet/modules/admin/data/datasource/remote/producers_data.dart';
import 'package:sifonet/modules/admin/data/model/producersmodel.dart';
import 'package:get/get.dart';

class ProducersController extends GetxController {
  ProducersData producersData = ProducersData(Get.find());

  List<ProducersModel> data = [];

  late StatusRequest statusRequest;

  Future<void> getData() async {
    data.clear();
    statusRequest = StatusRequest.loading;
    update();
    var response = await producersData.get();
    statusRequest = handlingData(response);
    if (StatusRequest.success == statusRequest) {
      if (response['status'] == "success") {
        List listdata = response['data'];
        data.addAll(listdata.map((e) => ProducersModel.fromJson(e)));
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  deleteProducer(String id, String imagename) {
    producersData.delete({"id": id, "imagename": imagename});
    data.removeWhere((element) => element.producersId == id);
    update();
  }

  goToPageEdit(ProducersModel producersModel) {
    Get.toNamed(
      AppRoute.producersedit,
      arguments: {"producersModel": producersModel},
    );
  }

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  myback() {
    Get.offAllNamed(AppRoute.homepage);
    return Future.value(false);
  }
}
