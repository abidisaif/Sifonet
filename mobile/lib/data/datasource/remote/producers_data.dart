import 'package:sifonet/core/class/crud.dart';
import 'package:sifonet/linkapi.dart';

class ProducersData {
  Crud crud;
  ProducersData(this.crud);

  getData() async {
    var response = await crud.postData(AppLink.producersview, {});
    return response.fold((l) => l, (r) => r);
  }
}
