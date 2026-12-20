import 'package:firebase_core/firebase_core.dart';
import 'package:sifonet/core/localization/translation.dart';
import 'package:sifonet/core/services/services.dart';
import 'package:sifonet/modules/admin/core/services/services.dart'
    as admin_services;
import 'package:sifonet/modules/admin/main.dart' as admin_app;
import 'package:sifonet/modules/delivery/core/services/services.dart'
    as delivery_services;
import 'package:sifonet/modules/delivery/main.dart' as delivery_app;
import 'package:sifonet/routes.dart';
import 'package:sifonet/core/navigation/role_switcher.dart';
import 'package:sifonet/controller/address/add_controller.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'core/localization/changelocal.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const UnifiedAppBootstrap());
}

enum AppRole { admin, delivery, user }

class UnifiedAppBootstrap extends StatefulWidget {
  const UnifiedAppBootstrap({super.key});

  @override
  State<UnifiedAppBootstrap> createState() => _UnifiedAppBootstrapState();
}

class _UnifiedAppBootstrapState extends State<UnifiedAppBootstrap> {
  AppRole? _selectedRole;
  bool _loading = false;
  final Set<AppRole> _initializedRoles = {};

  @override
  void initState() {
    super.initState();
    RoleSwitcher.onBackToRolePicker = _goBackToRolePicker;
  }

  @override
  void dispose() {
    RoleSwitcher.onBackToRolePicker = null;
    super.dispose();
  }

  void _setStateSafely(VoidCallback fn) {
    if (!mounted) return;

    final phase = SchedulerBinding.instance.schedulerPhase;
    final isFrameBuilding =
        phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.midFrameMicrotasks;

    if (isFrameBuilding) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(fn);
      });
      return;
    }

    setState(fn);
  }

  Future<void> _cleanupPreviousRole() async {
    // Fully reset GetX container (including GetxService singletons).
    try {
      Get.reset();
    } catch (e) {
      // Ignore if services aren't registered
    }
    _initializedRoles.clear();
  }

  Future<void> _ensureRoleServices(AppRole role) async {
    if (_initializedRoles.contains(role)) {
      return;
    }

    switch (role) {
      case AppRole.admin:
        await admin_services.initialServices();
        break;
      case AppRole.delivery:
        await delivery_services.initialServices();
        break;
      case AppRole.user:
        await initialServices();
        break;
    }

    _initializedRoles.add(role);
  }

  Future<void> _selectRole(AppRole role) async {
    _setStateSafely(() {
      _loading = true;
    });

    // Clean up previous role's services before initializing new role
    await _cleanupPreviousRole();

    // Add a small delay to ensure old widget tree is garbage collected
    await Future.delayed(const Duration(milliseconds: 200));

    await _ensureRoleServices(role);

    _setStateSafely(() {
      _selectedRole = role;
      _loading = false;
    });
  }

  Future<void> _goBackToRolePicker() async {
    _setStateSafely(() {
      _loading = true;
    });

    await _cleanupPreviousRole();

    _setStateSafely(() {
      _selectedRole = null;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    switch (_selectedRole) {
      case AppRole.admin:
        return const admin_app.MyApp();
      case AppRole.delivery:
        return const delivery_app.MyApp();
      case AppRole.user:
        return const UserApp();
      default:
        return RolePicker(onRoleSelected: _selectRole);
    }
  }
}

class RolePicker extends StatelessWidget {
  const RolePicker({super.key, required this.onRoleSelected});

  final ValueChanged<AppRole> onRoleSelected;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text('Choisir le rôle de l’application')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton(
                  onPressed: () => onRoleSelected(AppRole.admin),
                  child: const Text('Administrateur'),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => onRoleSelected(AppRole.delivery),
                  child: const Text('Livreur'),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => onRoleSelected(AppRole.user),
                  child: const Text('Utilisateur'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class UserApp extends StatelessWidget {
  const UserApp({super.key});

  @override
  Widget build(BuildContext context) {
    final LocaleController controller = Get.isRegistered<LocaleController>()
        ? Get.find<LocaleController>()
        : Get.put(LocaleController());

    // Ensure location permission/service is requested when user app starts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(controller.requestPerLocation());
    });

    if (!Get.isRegistered<AddAddressController>()) {
      Get.put(AddAddressController(), permanent: true);
    }

    return GetMaterialApp(
      translations: MyTranslation(),
      locale: controller.language,
      fallbackLocale: const Locale('fr'),
      theme: controller.appTheme,
      getPages: routes,
      debugShowCheckedModeBanner: false,
    );
  }
}
