import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/modules/admin/controller/producers/edit_controller.dart';

class ProducersEdit extends StatelessWidget {
  const ProducersEdit({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(ProducersEditController());
    return GetBuilder<ProducersEditController>(
      builder: (controller) => Scaffold(
        appBar: AppBar(title: Text('producers_edit_title'.tr)),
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
                      label: Text('change_image'.tr),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: controller.file == null
                          ? Text(
                              controller.producersModel?.producersImage ??
                                  'no_image_available'.tr,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            )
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
                  onPressed: controller.editData,
                  child: Text('79'.tr),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
