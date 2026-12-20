import 'package:sifonet/core/class/crud.dart';
import 'package:sifonet/linkapi.dart';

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
