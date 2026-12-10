import 'package:flutter/foundation.dart';
import 'package:cms/utils/exception/generic_exception.dart';

enum ViewState { idle, busy, success, secondarySuccess, error, secondaryLoader }

/// Outcome of a user action (save, update, export…) so screens can show a
/// toast without knowing how the view model got there.
class ActionResult {
  const ActionResult.ok([this.message = '']) : ok = true;
  const ActionResult.fail(this.message) : ok = false;

  final bool ok;
  final String message;
}

class BaseViewModel extends ChangeNotifier {
  ViewState _viewState = ViewState.idle;
  bool _disposed = false;
  String errorMsg = '';

  ViewState get state => _viewState;

  bool get isBusy => _viewState == ViewState.busy;
  bool get isActionBusy => _viewState == ViewState.secondaryLoader;

  void setState(ViewState viewState) {
    _viewState = viewState;
    notify();
  }

  void notify() => notifyListeners();

  /// Friendly message for any error thrown by the data layer.
  String messageOf(Object e) =>
      e is AppException ? e.message : 'Something went wrong. Please try again.';

  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
