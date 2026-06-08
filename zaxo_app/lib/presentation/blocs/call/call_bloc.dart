import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:zaxo/domain/entities/call_types.dart';
import 'package:zaxo/domain/entities/user.dart';
import 'package:zaxo/domain/repositories/call_repository.dart';
import 'package:zaxo/domain/repositories/user_repository.dart';
import 'package:zaxo/presentation/blocs/call/call_event.dart';
import 'package:zaxo/presentation/blocs/call/call_state.dart';

class CallBloc extends Bloc<CallEvent, CallState> {
  final CallRepository _callRepository;
  final UserRepository _userRepository;

  /// Timer that ticks every second during an ongoing call.
  Timer? _durationTimer;

  /// Tracks the elapsed seconds of the current call.
  int _currentDuration = 0;

  /// ID of the call currently in progress.
  String? _activeCallId;

  CallBloc({
    required CallRepository callRepository,
    required UserRepository userRepository,
  })  : _callRepository = callRepository,
        _userRepository = userRepository,
        super(const CallInitial()) {
    on<CallInitiated>(_onCallInitiated);
    on<CallAccepted>(_onCallAccepted);
    on<CallRejected>(_onCallRejected);
    on<CallEnded>(_onCallEnded);
    on<CallHistoryLoaded>(_onCallHistoryLoaded);
    on<CallFilterChanged>(_onCallFilterChanged);
    on<_CallDurationTick>(_onCallDurationTick);
  }

  // ─── CallInitiated ────────────────────────────────────────────

  Future<void> _onCallInitiated(
    CallInitiated event,
    Emitter<CallState> emit,
  ) async {
    try {
      // Fetch the receiver's user data.
      final receiver = await _userRepository.getUserById(event.receiverId);

      // Emit outgoing state immediately.
      emit(CallOutgoing(
        receiver: receiver,
        type: event.type,
      ));

      // Create the call record in the backend.
      final call = await _callRepository.createCall(
        receiverId: event.receiverId,
        type: event.type,
      );

      _activeCallId = call.id;
    } catch (e) {
      emit(CallError(e.toString()));
    }
  }

  // ─── CallAccepted ─────────────────────────────────────────────

  Future<void> _onCallAccepted(
    CallAccepted event,
    Emitter<CallState> emit,
  ) async {
    try {
      await _callRepository.acceptCall(callId: event.callId);

      _activeCallId = event.callId;
      _currentDuration = 0;

      // Determine the call type from the current state.
      CallType callType = CallType.audio;
      if (state is CallIncoming) {
        callType = (state as CallIncoming).type;
      }

      // Start the duration timer.
      _startDurationTimer();

      emit(CallOngoing(
        callId: event.callId,
        type: callType,
        duration: 0,
      ));
    } catch (e) {
      emit(CallError(e.toString()));
    }
  }

  // ─── CallRejected ─────────────────────────────────────────────

  Future<void> _onCallRejected(
    CallRejected event,
    Emitter<CallState> emit,
  ) async {
    try {
      await _callRepository.rejectCall(callId: event.callId);

      _stopDurationTimer();
      _activeCallId = null;
      _currentDuration = 0;

      // Return to call history or initial state.
      emit(const CallInitial());
    } catch (e) {
      emit(CallError(e.toString()));
    }
  }

  // ─── CallEnded ────────────────────────────────────────────────

  Future<void> _onCallEnded(
    CallEnded event,
    Emitter<CallState> emit,
  ) async {
    try {
      final duration = _currentDuration;

      await _callRepository.endCall(
        callId: event.callId,
        duration: duration,
      );

      _stopDurationTimer();
      _activeCallId = null;

      emit(CallEndedState(
        callId: event.callId,
        duration: duration,
      ));

      _currentDuration = 0;
    } catch (e) {
      emit(CallError(e.toString()));
    }
  }

  // ─── CallHistoryLoaded ────────────────────────────────────────

  Future<void> _onCallHistoryLoaded(
    CallHistoryLoaded event,
    Emitter<CallState> emit,
  ) async {
    try {
      final calls = await _callRepository.getCallHistory();

      final currentFilter = state is CallHistoryLoadedState
          ? (state as CallHistoryLoadedState).filter
          : CallFilter.all;

      emit(CallHistoryLoadedState(
        calls: calls,
        filter: currentFilter,
      ));
    } catch (e) {
      emit(CallError(e.toString()));
    }
  }

  // ─── CallFilterChanged ────────────────────────────────────────

  void _onCallFilterChanged(
    CallFilterChanged event,
    Emitter<CallState> emit,
  ) {
    final currentState = state;
    if (currentState is CallHistoryLoadedState) {
      emit(currentState.copyWith(filter: event.filter));
    } else {
      // If history isn't loaded yet, load it with the requested filter.
      add(const CallHistoryLoaded());
    }
  }

  // ─── Duration tick (internal) ─────────────────────────────────

  void _onCallDurationTick(
    _CallDurationTick event,
    Emitter<CallState> emit,
  ) {
    _currentDuration++;
    final currentState = state;
    if (currentState is CallOngoing) {
      emit(currentState.copyWith(duration: _currentDuration));
    }
  }

  // ─── Timer management ─────────────────────────────────────────

  void _startDurationTimer() {
    _stopDurationTimer();
    _durationTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) {
        if (!isClosed) {
          add(const _CallDurationTick());
        }
      },
    );
  }

  void _stopDurationTimer() {
    _durationTimer?.cancel();
    _durationTimer = null;
  }

  @override
  Future<void> close() {
    _stopDurationTimer();
    return super.close();
  }
}

/// Internal event for the duration timer.
class _CallDurationTick extends CallEvent {
  const _CallDurationTick();
}
