import 'package:sifonet/core/class/crud.dart';
import 'package:sifonet/linkapi.dart';

class LoginData {
  final Crud crud;
  LoginData(this.crud);

  // إرسال البريد الإلكتروني وكلمة المرور إلى login.php وليس signUp.php
  Future<Object> postData(String email, String password) async {
    var response = await crud.postData(AppLink.login, {
      "email": email,
      "password": password,
    });

    // نرجع الاستجابة سواء كانت خطأ أو نجاح
    return response.fold((l) => l, (r) => r);
  }
}
