import 'package:bloc/bloc.dart';

import 'status_event.dart';
import 'status_state.dart';

class StatusBloc extends Bloc<StatusEvent, StatusState> {
  StatusBloc() : super(const StatusInitial()) {
    on<StatusLoadRequested>(_onLoadRequested);
    on<StatusCreated>(_onCreated);
    on<StatusViewed>(_onViewed);
    on<StatusSelected>(_onSelected);
    on<StatusDismissed>(_onDismissed);
  }

  Future<void> _onLoadRequested(StatusLoadRequested event, Emitter<StatusState> emit) async {
    emit(const StatusLoading());
    emit(const StatusLoaded(statuses: []));
  }

  Future<void> _onCreated(StatusCreated event, Emitter<StatusState> emit) async {}

  Future<void> _onViewed(StatusViewed event, Emitter<StatusState> emit) async {}

  Future<void> _onSelected(StatusSelected event, Emitter<StatusState> emit) async {}

  Future<void> _onDismissed(StatusDismissed event, Emitter<StatusState> emit) async {
    final currentState = state;
    if (currentState is StatusLoaded) {
      emit(currentState.copyWith(clearSelectedUserId: true));
    }
  }
}
