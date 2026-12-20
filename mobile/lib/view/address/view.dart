import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/controller/address/view_controller.dart';
import 'package:sifonet/core/class/handlingdataview.dart';
import 'package:sifonet/core/constant/routes.dart';
import 'package:sifonet/data/model/addressmodel.dart';

class AddressView extends StatelessWidget {
  const AddressView({super.key});

  @override
  Widget build(BuildContext context) {
    AddressViewController controller = Get.put(AddressViewController());
    return Scaffold(
      appBar: AppBar(title: Text("address".tr)),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.toNamed(AppRoute.addressadd);
        },
        child: Icon(Icons.add),
      ),

      body: GetBuilder<AddressViewController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: Container(
            child: ListView.builder(
              itemCount: controller.data.length,
              itemBuilder: (context, i) {
                return CardAddress(
                  addressModel: controller.data[i],
                  onEdit: () {
                    Get.toNamed(
                      AppRoute.addressedit,
                      arguments: {"addressModel": controller.data[i]},
                    );
                  },
                  onDelete: () {
                    controller.deleteAddress(controller.data[i].addressId!);
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class CardAddress extends StatelessWidget {
  final AddressModel addressModel;
  final void Function()? onEdit;
  final void Function()? onDelete;
  const CardAddress({
    Key? key,
    required this.addressModel,
    this.onEdit,
    this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        padding: EdgeInsets.all(10),
        child: ListTile(
          title: Text(addressModel.addressName!),
          subtitle: Text(
            "${addressModel.addressCity!} ${addressModel.addressStreet}",
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(onPressed: onEdit, icon: Icon(Icons.edit_outlined)),
              IconButton(onPressed: onDelete, icon: Icon(Icons.delete_outline)),
            ],
          ),
        ),
      ),
    );
  }
}
