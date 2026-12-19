import 'dart:async';

import 'package:flutter/foundation.dart';

/// Unidirectional MVI controller: Intent → reduce → State (+ one-shot Effects).
///
/// Views call [dispatch]; they never mutate state directly.
abstract class MviController<State, Intent, Effect> extends ChangeNotifier {
  MviController(this._state);

  State _state;
  final _effects = StreamController<Effect>.broadcast();

  State get state => _state;

  /// One-shot side effects (navigation, snackbars). Listen from the View.
  Stream<Effect> get effects => _effects.stream;

  @protected
  void emit(State next) {
    if (identical(_state, next) || _state == next) return;
    _state = next;
    notifyListeners();
  }

  @protected
  void emitEffect(Effect effect) {
    if (!_effects.isClosed) {
      _effects.add(effect);
    }
  }

  /// Entry point for user/system intents.
  Future<void> dispatch(Intent intent);

  @override
  void dispose() {
    unawaited(_effects.close());
    super.dispose();
  }
}
