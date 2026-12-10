import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// What the device call log says about a call we started.
enum CallOutcome { connected, notConnected, notFound }

class CallCheck {
  const CallCheck(this.outcome, {this.duration = Duration.zero});
  final CallOutcome outcome;
  final Duration duration;
}

/// Reads the Android call log (READ_CALL_LOG) through a small native channel.
/// On other platforms nothing can be read, so [supported] is false.
class CallLogService {
  CallLogService();

  static const _channel = MethodChannel('cms/call_log');

  bool get supported => defaultTargetPlatform == TargetPlatform.android;

  Future<bool> hasPermission() async =>
      supported &&
      (await _channel.invokeMethod<bool>('hasPermission') ?? false);

  Future<bool> requestPermission() async =>
      supported &&
      (await _channel.invokeMethod<bool>('requestPermission') ?? false);

  /// False once Android stops showing the permission popup ("don't ask again").
  Future<bool> canAskAgain() async =>
      await _channel.invokeMethod<bool>('canAskAgain') ?? true;

  Future<void> openSettings() => _channel.invokeMethod('openSettings');

  /// Completes when the app comes back to the foreground after the user left
  /// it (e.g. for the dialer). Gives up after 30 minutes.
  Future<void> waitUntilAppResumed() {
    final done = Completer<void>();
    late final _ResumeObserver obs;
    obs = _ResumeObserver(() {
      WidgetsBinding.instance.removeObserver(obs);
      if (!done.isCompleted) done.complete();
    });
    WidgetsBinding.instance.addObserver(obs);
    return done.future.timeout(
      const Duration(minutes: 30),
      onTimeout: () => WidgetsBinding.instance.removeObserver(obs),
    );
  }

  /// Looks for a call to [phone] made at or after [since].
  Future<CallCheck> check(String phone, DateTime since) async {
    final rows =
        await _channel.invokeListMethod<Map>('findCalls', {
          'number': phone,
          // A little slack for clock rounding.
          'since': since
              .subtract(const Duration(seconds: 5))
              .millisecondsSinceEpoch,
        }) ??
        const [];
    if (rows.isEmpty) return const CallCheck(CallOutcome.notFound);
    // A connected call has a duration above zero; missed / rejected / unanswered
    // calls are logged with zero seconds.
    for (final r in rows) {
      final seconds = (r['duration'] as num?)?.toInt() ?? 0;
      if (seconds > 0) {
        return CallCheck(
          CallOutcome.connected,
          duration: Duration(seconds: seconds),
        );
      }
    }
    return const CallCheck(CallOutcome.notConnected);
  }
}

class _ResumeObserver with WidgetsBindingObserver {
  _ResumeObserver(this.onResume);
  final VoidCallback onResume;
  bool _left = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _left = true;
    } else if (state == AppLifecycleState.resumed && _left) {
      onResume();
    }
  }
}
