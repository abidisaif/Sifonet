import 'package:sifonet/modules/delivery/core/class/crud.dart';
import 'package:sifonet/modules/delivery/linkapi.dart';

class ResendVerifyCodeData {
  Crud crud;
  ResendVerifyCodeData(this.crud);

  postData(String email) async {
    var response = await crud.postData(AppLink.resendVerifyCode, {
      "email": email,
    });
    return response.fold((l) => l, (r) => r);
  }
}

