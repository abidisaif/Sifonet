import 'package:sifonet/modules/admin/core/class/crud.dart';
import 'package:sifonet/modules/admin/linkapi.dart';

class NotificationData {
  Crud crud;
  NotificationData(this.crud);
  getData(String id) async {
    var response = await crud.postData(AppLink.notification, {"id": id});
    return response.fold((l) => l, (r) => r);
  }
}

