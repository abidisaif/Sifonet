import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/modules/admin/core/constant/routes.dart';
import 'package:sifonet/modules/admin/controller/producers/view_controller.dart';
import 'package:sifonet/modules/admin/core/class/handlingdataview.dart';
import 'package:sifonet/modules/admin/core/constant/imgaeasset.dart';
import 'package:sifonet/modules/admin/data/model/producersmodel.dart';
import 'package:sifonet/linkapi.dart';

class ProducersView extends StatelessWidget {
  const ProducersView({super.key});

  bool _hasValidImage(String? imageName) {
    return imageName != null &&
        imageName.isNotEmpty &&
        imageName.toLowerCase() != 'fail';
  }

  bool _isArabic() {
    return Get.locale?.languageCode == 'ar';
  }

  String _textOrFallback(String? fr, String? ar) {
    if (_isArabic()) {
      return (ar != null && ar.isNotEmpty) ? ar : (fr ?? '');
    }
    return (fr != null && fr.isNotEmpty) ? fr : (ar ?? '');
  }

  @override
  Widget build(BuildContext context) {
    Get.put(ProducersController());
    return Scaffold(
      appBar: AppBar(title: Text('producers_local_title'.tr)),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.toNamed(AppRoute.producersadd);
        },
        child: const Icon(Icons.add),
      ),
      body: GetBuilder<ProducersController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: WillPopScope(
            onWillPop: () => controller.myback(),
            child: ListView.builder(
              itemCount: controller.data.length,
              itemBuilder: (context, index) {
                ProducersModel p = controller.data[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: _hasValidImage(p.producersImage)
                        ? Image.network(
                            "${AppLink.imagestProducers}${p.producersImage}",
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Image.asset(
                                AppImageAsset.avatar,
                                width: 60,
                                height: 60,
                              );
                            },
                          )
                        : Image.asset(
                            AppImageAsset.avatar,
                            width: 60,
                            height: 60,
                          ),
                    title: Text(
                      _textOrFallback(p.producersName, p.producersNameAr),
                    ),
                    subtitle: Text(
                      _textOrFallback(
                        p.producersDescription,
                        p.producersDescriptionAr,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () {
                            controller.goToPageEdit(p);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () {
                            Get.defaultDialog(
                              title: '63'.tr,
                              middleText: '64'.tr,
                              onCancel: () {},
                              onConfirm: () {
                                controller.deleteProducer(
                                  p.producersId!,
                                  p.producersImage ?? '',
                                );
                                Get.back();
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
