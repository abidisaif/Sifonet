typedef RolePickerCallback = Future<void> Function();

class RoleSwitcher {
  static RolePickerCallback? onBackToRolePicker;

  static Future<void> backToRolePicker() async {
    final callback = onBackToRolePicker;
    if (callback != null) {
      await callback();
    }
  }
}
