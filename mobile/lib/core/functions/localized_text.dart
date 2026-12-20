import 'package:get/get.dart';

String localizedText(String? french, String? arabic) {
  if (Get.locale?.languageCode == 'ar') {
    return (arabic != null && arabic.trim().isNotEmpty)
        ? arabic
        : (french ?? '');
  }

  return (french != null && french.trim().isNotEmpty) ? french : (arabic ?? '');
}
