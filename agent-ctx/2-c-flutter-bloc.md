# Task 2-c: Flutter BLoC Agent Work Record

## Summary
Created all 15 Flutter BLoC files for the Zaxo WhatsApp clone app, covering Auth, Chat, Message, Call, and Status feature domains.

## Files Created (15 BLoC files)

### Auth BLoC
1. `lib/presentation/blocs/auth/auth_event.dart` — 7 events (AuthStarted, AuthSignInRequested, AuthSignUpRequested, AuthGoogleSignInRequested, AuthSignOutRequested, AuthOtpRequested, AuthOtpVerified)
2. `lib/presentation/blocs/auth/auth_state.dart` — 7 states (AuthInitial, AuthLoading, AuthAuthenticated, AuthUnauthenticated, AuthError, AuthOtpSent, AuthOtpVerification)
3. `lib/presentation/blocs/auth/auth_bloc.dart` — Full BLoC with Firebase Auth integration, Google Sign-In, phone OTP, error mapping

### Chat BLoC
4. `lib/presentation/blocs/chat/chat_event.dart` — 11 events including CRUD, search, selection
5. `lib/presentation/blocs/chat/chat_state.dart` — ChatLoaded with filtered/selected state, convenience getters
6. `lib/presentation/blocs/chat/chat_bloc.dart` — Real-time subscription, search filtering, selection mode

### Message BLoC
7. `lib/presentation/blocs/message/message_event.dart` — 5 events using entity enums
8. `lib/presentation/blocs/message/message_state.dart` — 5 states including optimistic MessageSending
9. `lib/presentation/blocs/message/message_bloc.dart` — Optimistic UI with UUID temp IDs, merge strategy, revert on error

### Call BLoC
10. `lib/presentation/blocs/call/call_event.dart` — 7 events with shared CallType/CallFilter/CallStatus enums
11. `lib/presentation/blocs/call/call_state.dart` — 7 states including CallOngoing with duration
12. `lib/presentation/blocs/call/call_bloc.dart` — Duration timer, call lifecycle, history with filters

### Status BLoC
13. `lib/presentation/blocs/status/status_event.dart` — 5 events with StatusType enum
14. `lib/presentation/blocs/status/status_state.dart` — StatusViewing with index tracking, navigation helpers
15. `lib/presentation/blocs/status/status_bloc.dart` — 5-second auto-advance timer, first-unviewed start

## Supporting Files Updated
- `lib/domain/entities/call_types.dart` — New shared enum file to avoid circular imports
- `lib/domain/entities/user.dart` — Aligned with UserModel (avatarUrl, about, publicKey, fcmToken)
- `lib/domain/entities/chat.dart` — Aligned with ChatModel (participants, lastMessage, groupAvatar)
- `lib/domain/entities/message.dart` — Aligned with MessageModel (MessageType with voice, MessageStatus with sending/failed)
- `lib/domain/entities/call.dart` — Aligned with CallModel (startTime, endTime, duration)
- `lib/domain/entities/status.dart` — Expanded with userName, userPhotoUrl, caption, text, viewers
- All 5 domain repository interfaces — Updated method signatures
- `lib/data/datasources/remote/firebase_datasource.dart` — Expanded with all methods needed by impls
- `lib/data/models/call_model.dart` — Fixed import to use call_types.dart

## Key Decisions
- Used shared `call_types.dart` to break circular dependency between Call entity and Call BLoC events
- Named call ended state `CallEndedState` to avoid conflict with `CallEnded` event
- Message BLoC uses optimistic UI with UUID-based temporary IDs for instant feedback
- Status BLoC auto-advances every 5 seconds, starts at first unviewed status
- Call BLoC tracks duration with internal `_CallDurationTick` timer event
- All BLoCs properly clean up subscriptions/timers on close
- All entity types aligned with existing data models for consistent toEntity/fromEntity conversion
