import 'package:bloc/bloc.dart';
import 'package:zaxo/domain/entities/call.dart';
import 'package:zaxo/domain/entities/call_types.dart';

import 'call_event.dart';
import 'call_state.dart';

class CallBloc extends Bloc<CallEvent, CallState> {
  CallBloc() : super(const CallInitial()) {
    on<CallHistoryLoaded>(_onHistoryLoaded);
    on<CallInitiated>(_onCallInitiated);
    on<CallAccepted>(_onCallAccepted);
    on<CallRejected>(_onCallRejected);
    on<CallEnded>(_onCallEnded);
    on<CallFilterChanged>(_onFilterChanged);
  }

  Future<void> _onHistoryLoaded(CallHistoryLoaded event, Emitter<CallState> emit) async {
    emit(const CallHistoryLoadedState(calls: [], filter: CallFilter.all));
  }

  Future<void> _onCallInitiated(CallInitiated event, Emitter<CallState> emit) async {}

  Future<void> _onCallAccepted(CallAccepted event, Emitter<CallState> emit) async {}

  Future<void> _onCallRejected(CallRejected event, Emitter<CallState> emit) async {
    emit(const CallHistoryLoadedState(calls: [], filter: CallFilter.all));
  }

  Future<void> _onCallEnded(CallEnded event, Emitter<CallState> emit) async {
    emit(const CallHistoryLoadedState(calls: [], filter: CallFilter.all));
  }

  Future<void> _onFilterChanged(CallFilterChanged event, Emitter<CallState> emit) async {
    final currentState = state;
    if (currentState is CallHistoryLoadedState) {
      emit(currentState.copyWith(filter: event.filter));
    }
  }
}
