import 'package:material_ui/material_ui.dart';

import 'api_client.dart';

/// Makes the shared [ApiClient] available to repositories and screens.
class ApiScope extends InheritedWidget {
  const ApiScope({
    super.key,
    required this.api,
    required super.child,
  });

  final ApiClient api;

  static ApiClient of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ApiScope>()!.api;

  @override
  bool updateShouldNotify(ApiScope oldWidget) => oldWidget.api != api;
}
