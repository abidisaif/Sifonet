import 'package:firebase_core/firebase_core.dart';
import 'package:sifonet/modules/delivery/core/localization/translation.dart'
    as delivery_trans;
import 'package:sifonet/core/localization/translation.dart' as core_trans;
import 'package:sifonet/modules/delivery/core/services/services.dart';
import 'package:sifonet/modules/delivery/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/localization/changelocal.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); //test
  await initialServices();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    final LocaleController controller = Get.isRegistered<LocaleController>()
        ? Get.find<LocaleController>()
        : Get.put(LocaleController());

    return GetMaterialApp(
      translations: _MergedTranslations(),
      locale: controller.language,
      fallbackLocale: const Locale('fr'),
      theme: controller.appTheme,
      getPages: routes,

      debugShowCheckedModeBanner: false,
    );
  }
}

class _MergedTranslations extends Translations {
  final Map<String, Map<String, String>> _merged = _merge();

  static Map<String, Map<String, String>> _merge() {
    final core = core_trans.MyTranslation().keys;
    final delivery = delivery_trans.MyTranslation().keys;
    final out = <String, Map<String, String>>{};
    final langs = <String>{}
      ..addAll(core.keys)
      ..addAll(delivery.keys);
    for (final l in langs) {
      final coreMap = core[l] ?? <String, String>{};
      final deliveryMap = delivery[l] ?? <String, String>{};
      out[l] = {...coreMap, ...deliveryMap};
    }
    return out;
  }

  @override
  Map<String, Map<String, String>> get keys => _merged;
}
