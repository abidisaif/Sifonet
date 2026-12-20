import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/modules/admin/controller/producers/add_controller.dart';

class ProducersAdd extends StatelessWidget {
  const ProducersAdd({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(ProducersAddController());
    return GetBuilder<ProducersAddController>(
      builder: (controller) => Scaffold(
        appBar: AppBar(title: Text('producers_add_title'.tr)),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: controller.formState,
            child: Column(
              children: [
                TextFormField(
                  controller: controller.name,
                  decoration: InputDecoration(
                    labelText: 'producer_name_fr_label'.tr,
                  ),
                  validator: (val) =>
                      val == null || val.isEmpty ? 'required_field'.tr : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: controller.nameAr,
                  decoration: InputDecoration(
                    labelText: 'producer_name_ar_label'.tr,
                  ),
                  validator: (val) =>
                      val == null || val.isEmpty ? 'required_field'.tr : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: controller.description,
                  decoration: InputDecoration(
                    labelText: 'producer_description_fr_label'.tr,
                  ),
                  validator: (val) =>
                      val == null || val.isEmpty ? 'required_field'.tr : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: controller.descriptionAr,
                  decoration: InputDecoration(
                    labelText: 'producer_description_ar_label'.tr,
                  ),
                  validator: (val) =>
                      val == null || val.isEmpty ? 'required_field'.tr : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: controller.chooseImage,
                      icon: const Icon(Icons.image),
                      label: Text('choose_image'.tr),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: controller.file == null
                          ? Text('no_image_selected'.tr)
                          : Text(
                              controller.file!.path.split('/').last,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: controller.addData,
                  child: Text('33'.tr),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
