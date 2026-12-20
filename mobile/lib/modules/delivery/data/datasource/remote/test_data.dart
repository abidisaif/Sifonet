import 'package:sifonet/modules/delivery/core/class/crud.dart';
import 'package:sifonet/modules/delivery/linkapi.dart';

class TestData {
  Crud crud;

  TestData(this.crud);

  getData() async {
    var response = await crud.postData(AppLink.test, {});
    return response.fold((l) => l, (r) => r);
  }
}

