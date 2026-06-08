import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:zaxo/domain/entities/status.dart';
import 'package:zaxo/domain/repositories/status_repository.dart';
import 'package:zaxo/presentation/blocs/status/status_event.dart';
import 'package:zaxo/presentation/blocs/status/status_state.dart';

/// Duration a status item is displayed before auto-advancing.
const _statusDisplayDuration = Duration(seconds: 5);

class StatusBloc extends Bloc<StatusEvent, StatusState> {
  final StatusRepository _statusRepository;

  /// Timer for auto-advancing to the next status while viewing.
  Timer? _autoAdvanceTimer;

  StatusBloc({
    required StatusRepository statusRepository,
  })  : _statusRepository = statusRepository,
        super(const StatusInitial()) {
    on<StatusLoadRequested>(_onStatusLoadRequested);
    on<StatusCreated>(_onStatusCreated);
    on<StatusViewed>(_onStatusViewed);
    on<StatusSelected>(_onStatusSelected);
    on<StatusDismissed>(_onStatusDismissed);
    on<_StatusAutoAdvance>(_onStatusAutoAdvance);
  }

  // ─── StatusLoadRequested ──────────────────────────────────────

  Future<void> _onStatusLoadRequested(
    StatusLoadRequested event,
    Emitter<StatusState> emit,
  ) async {
    emit(const StatusLoading());
    try {
      final statuses = await _statusRepository.getStatuses();
      emit(StatusLoaded(statuses: statuses));
    } catch (e) {
      emit(StatusError(e.toString()));
    }
  }

  // ─── StatusCreated ────────────────────────────────────────────

  Future<void> _onStatusCreated(
    StatusCreated event,
    Emitter<StatusState> emit,
  ) async {
    try {
      await _statusRepository.createStatus(
        type: _mapStatusType(event.type),
        content: event.content,
        mediaUrl: event.mediaUrl,
        bgColor: event.bgColor,
      );

      // Reload statuses to include the new one.
      final statuses = await _statusRepository.getStatuses();

      final currentState = state;
      if (currentState is StatusLoaded) {
        emit(currentState.copyWith(statuses: statuses));
      } else {
        emit(StatusLoaded(statuses: statuses));
      }
    } catch (e) {
      emit(StatusError(e.toString()));
    }
  }

  // ─── StatusViewed ─────────────────────────────────────────────

  Future<void> _onStatusViewed(
    StatusViewed event,
    Emitter<StatusState> emit,
  ) async {
    // Fire-and-forget — mark the status as viewed.
    _statusRepository
        .markAsViewed(statusId: event.statusId)
        .catchError((_) {});
  }

  // ─── StatusSelected ───────────────────────────────────────────

  Future<void> _onStatusSelected(
    StatusSelected event,
    Emitter<StatusState> emit,
  ) async {
    try {
      // Fetch statuses for the selected user.
      final userStatuses =
          await _statusRepository.getStatusesByUserId(userId: event.userId);

      if (userStatuses.isEmpty) {
        return;
      }

      // Start viewing from the first unviewed status, or the first one.
      final firstUnviewedIndex =
          userStatuses.indexWhere((s) => !s.isViewedByMe);
      final startIndex = firstUnviewedIndex >= 0 ? firstUnviewedIndex : 0;

      emit(StatusViewing(
        statuses: userStatuses,
        currentIndex: startIndex,
      ));

      // Mark the first status as viewed.
      add(StatusViewed(statusId: userStatuses[startIndex].id));

      // Start the auto-advance timer.
      _startAutoAdvanceTimer();
    } catch (e) {
      emit(StatusError(e.toString()));
    }
  }

  // ─── StatusDismissed ──────────────────────────────────────────

  void _onStatusDismissed(
    StatusDismissed event,
    Emitter<StatusState> emit,
  ) {
    _stopAutoAdvanceTimer();

    // Return to the loaded state with the full status list.
    final currentState = state;
    if (currentState is StatusViewing) {
      // Reload to reflect any view count changes.
      add(const StatusLoadRequested());
    }
  }

  // ─── Auto-advance (internal) ──────────────────────────────────

  Future<void> _onStatusAutoAdvance(
    _StatusAutoAdvance event,
    Emitter<StatusState> emit,
  ) async {
    final currentState = state;
    if (currentState is! StatusViewing) return;

    if (currentState.hasNext) {
      final nextIndex = currentState.currentIndex + 1;

      emit(currentState.copyWith(currentIndex: nextIndex));

      // Mark the next status as viewed.
      add(StatusViewed(statusId: currentState.statuses[nextIndex].id));

      // Restart the timer for the next status.
      _startAutoAdvanceTimer();
    } else {
      // No more statuses for this user — dismiss.
      _stopAutoAdvanceTimer();
      add(const StatusDismissed());
    }
  }

  // ─── Timer management ─────────────────────────────────────────

  void _startAutoAdvanceTimer() {
    _stopAutoAdvanceTimer();
    _autoAdvanceTimer = Timer(_statusDisplayDuration, () {
      if (!isClosed) {
        add(const _StatusAutoAdvance());
      }
    });
  }

  void _stopAutoAdvanceTimer() {
    _autoAdvanceTimer?.cancel();
    _autoAdvanceTimer = null;
  }

  // ─── Helpers ──────────────────────────────────────────────────

  /// Maps the event-level [StatusType] to the entity-level [StatusMediaType].
  StatusMediaType _mapStatusType(StatusType type) {
    switch (type) {
      case StatusType.text:
        return StatusMediaType.text;
      case StatusType.image:
        return StatusMediaType.image;
      case StatusType.video:
        return StatusMediaType.video;
    }
  }

  @override
  Future<void> close() {
    _stopAutoAdvanceTimer();
    return super.close();
  }
}

/// Internal event for auto-advancing the status viewer.
class _StatusAutoAdvance extends StatusEvent {
  const _StatusAutoAdvance();
}
