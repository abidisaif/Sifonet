import 'package:get/get.dart';

String? validInput(String val, int min, int max, String type) {
  if (type == "username") {
    if (!GetUtils.isUsername(val)) {
      return "invalid_username".tr;
    }
  }
  if (type == "email") {
    if (!GetUtils.isEmail(val)) {
      return "invalid_email".tr;
    }
  }

  if (type == "phone") {
    if (!GetUtils.isPhoneNumber(val)) {
      return "invalid_phone".tr;
    }
  }

  if (val.isEmpty) {
    return "field_required".tr;
  }

  if (val.length < min) {
    return "field_too_short".trParams({"min": "$min"});
  }

  if (val.length > max) {
    return "field_too_long".trParams({"max": "$max"});
  }
  return null;
}
