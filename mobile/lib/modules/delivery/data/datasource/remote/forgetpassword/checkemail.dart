import 'package:sifonet/modules/delivery/core/class/crud.dart';
import 'package:sifonet/modules/delivery/linkapi.dart';

class CheckEmailData {
  Crud crud;
  CheckEmailData(this.crud);

  Future postData(String email) async {
    var response = await crud.postData(AppLink.checkmail, {"email": email});
    return response.fold((l) => l, (r) => r);
  }
}

