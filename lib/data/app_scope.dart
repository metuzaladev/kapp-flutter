import 'package:flutter/widgets.dart';

import 'app_state.dart';

/// Makes the one [AppState] available to every screen below it in the widget tree.
///
/// `AppScope.of(context)` returns the state and also subscribes the widget to changes:
/// when the state calls `notifyListeners()`, the widget is rebuilt.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Reads the state without subscribing — for button handlers that only call a method.
  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
