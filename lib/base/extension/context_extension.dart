import 'package:cupertino_ui/cupertino_ui.dart';

extension ContextExtension on BuildContext {
  void hideKeyboard() {
    final currentFocus = FocusScope.of(this);
    if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) FocusManager.instance.primaryFocus?.unfocus();
  }
}
