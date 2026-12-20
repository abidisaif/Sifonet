import 'package:sifonet/modules/delivery/core/class/crud.dart';
import 'package:sifonet/modules/delivery/linkapi.dart';

class LoginData {
  final Crud crud;
  LoginData(this.crud);

  // Ø¥Ø±Ø³Ø§Ù„ Ø§Ù„Ø¨Ø±ÙŠØ¯ Ø§Ù„Ø¥Ù„ÙƒØªØ±ÙˆÙ†ÙŠ ÙˆÙƒÙ„Ù…Ø© Ø§Ù„Ù…Ø±ÙˆØ± Ø¥Ù„Ù‰ login.php ÙˆÙ„ÙŠØ³ signUp.php
  Future<Object> postData(String email, String password) async {
    var response = await crud.postData(AppLink.login, {
      "email": email,
      "password": password,
    });

    // Ù†Ø±Ø¬Ø¹ Ø§Ù„Ø§Ø³ØªØ¬Ø§Ø¨Ø© Ø³ÙˆØ§Ø¡ ÙƒØ§Ù†Øª Ø®Ø·Ø£ Ø£Ùˆ Ù†Ø¬Ø§Ø­
    return response.fold((l) => l, (r) => r);
  }
}

