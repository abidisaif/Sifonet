import 'package:sifonet/modules/admin/core/class/crud.dart';
import 'package:sifonet/modules/admin/linkapi.dart';

class UsersData {
  Crud crud;

  UsersData(this.crud);

  getData() async {
    var response = await crud.postData(AppLink.usersview, {});
    return response.fold((l) => l, (r) => r);
  }

  delete(Map data) async {
    var response = await crud.postData(AppLink.usersdelete, data);
    return response.fold((l) => l, (r) => r);
  }
}

