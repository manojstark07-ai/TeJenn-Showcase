import 'package:flutter/widgets.dart';

import 'store_controller.dart';

class StoreScope extends InheritedNotifier<StoreController> {
  const StoreScope({
    super.key,
    required StoreController controller,
    required super.child,
  }) : super(notifier: controller);

  static StoreController watch(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<StoreScope>();
    assert(
      scope != null,
      'StoreScope.watch called with no StoreScope in context.',
    );
    return scope!.notifier!;
  }

  static StoreController read(BuildContext context) {
    final element = context
        .getElementForInheritedWidgetOfExactType<StoreScope>();
    final scope = element?.widget as StoreScope?;
    assert(
      scope != null,
      'StoreScope.read called with no StoreScope in context.',
    );
    return scope!.notifier!;
  }
}
