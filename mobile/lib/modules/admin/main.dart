import 'package:firebase_core/firebase_core.dart';
import 'package:sifonet/modules/admin/core/localization/translation.dart'
    as admin_trans;
import 'package:sifonet/core/localization/translation.dart' as core_trans;
import 'package:sifonet/modules/admin/core/services/services.dart';
import 'package:sifonet/modules/admin/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
      supportedLocales: const [Locale('ar'), Locale('en'), Locale('fr')],
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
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
    final admin = admin_trans.MyTranslation().keys;
    final out = <String, Map<String, String>>{};
    // union of languages
    final langs = <String>{}
      ..addAll(core.keys)
      ..addAll(admin.keys);
    for (final l in langs) {
      final coreMap = core[l] ?? <String, String>{};
      final adminMap = admin[l] ?? <String, String>{};
      // admin overrides core when duplicate
      out[l] = {...coreMap, ...adminMap};
    }
    return out;
  }

  @override
  Map<String, Map<String, String>> get keys => _merged;
}
