import 'package:auto_route/auto_route.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

enum AppDialogType {
  confirm,
  ok,
  retry,
  none;
}

abstract class AppNavigator {
  set tabsRouter(TabsRouter? value);

  Future<T?> displayDialog<T extends Object?>(
    AppDialogType type, {
    bool barrierDismissible = true,
    bool useSafeArea = false,
    String? title,
    required dynamic message,
    Widget? icon,
  });
}
