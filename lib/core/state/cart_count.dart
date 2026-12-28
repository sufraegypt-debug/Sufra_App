import 'package:material_ui/material_ui.dart';

/// Live cart badge count, updated by the cart API layer (task 8).
class CartCountController extends InheritedNotifier<ValueNotifier<int>> {
  const CartCountController({
    super.key,
    required ValueNotifier<int> notifier,
    required super.child,
  }) : super(notifier: notifier);

  static ValueNotifier<int>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CartCountController>()?.notifier;

  static ValueNotifier<int> of(BuildContext context) => maybeOf(context)!;
}
