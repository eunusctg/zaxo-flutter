import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';

import 'package:zaxo/data/datasources/remote/firebase_datasource.dart';
import 'package:zaxo/domain/entities/user.dart';

import 'auth_event.dart';
import 'auth_state.dart';

/// Converts a [firebase_auth.User] to our domain [User].
User _firebaseUserToDomain(firebase_auth.User fbUser) {
  return User(
    id: fbUser.uid,
    name: fbUser.displayName ?? '',
    email: fbUser.email ?? '',
    phone: fbUser.phoneNumber,
    avatarUrl: fbUser.photoURL,
    isOnline: true,
    lastSeen: DateTime.now(),
    createdAt: fbUser.metadata.creationTime ?? DateTime.now(),
  );
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final FirebaseDataSource _firebaseDataSource;
  final firebase_auth.FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  StreamSubscription<firebase_auth.User?>? _authStateSubscription;

  AuthBloc({
    required FirebaseDataSource firebaseDataSource,
    firebase_auth.FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _firebaseDataSource = firebaseDataSource,
        _firebaseAuth = firebaseAuth ?? firebase_auth.FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn(),
        super(const AuthInitial()) {
    on<AuthStarted>(_onAuthStarted);
    on<AuthSignInRequested>(_onSignInRequested);
    on<AuthSignUpRequested>(_onSignUpRequested);
    on<AuthGoogleSignInRequested>(_onGoogleSignInRequested);
    on<AuthSignOutRequested>(_onSignOutRequested);
    on<AuthOtpRequested>(_onOtpRequested);
    on<AuthOtpVerified>(_onOtpVerified);
    on<_AuthUserChanged>(_onAuthUserChanged);
  }

  // ─── AuthStarted ──────────────────────────────────────────────

  Future<void> _onAuthStarted(
    AuthStarted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    // Listen to Firebase auth state changes for the lifetime of the bloc.
    _authStateSubscription ??= _firebaseAuth.authStateChanges().listen(
      (firebase_auth.User? fbUser) {
        if (!isClosed) {
          if (fbUser != null) {
            add(_AuthUserChanged(_firebaseUserToDomain(fbUser)));
          } else {
            add(const _AuthUserChanged(null));
          }
        }
      },
    );

    // Emit the current state immediately.
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser != null) {
      emit(AuthAuthenticated(_firebaseUserToDomain(currentUser)));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  // ─── SignIn ───────────────────────────────────────────────────

  Future<void> _onSignInRequested(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: event.email.trim(),
        password: event.password,
      );
      if (credential.user != null) {
        // Update online status in Firestore.
        await _firebaseDataSource.updateUserOnlineStatus(
          credential.user!.uid,
          isOnline: true,
        );
        emit(AuthAuthenticated(_firebaseUserToDomain(credential.user!)));
      } else {
        emit(const AuthUnauthenticated());
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      emit(AuthError(_mapFirebaseAuthError(e.code)));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ─── SignUp ───────────────────────────────────────────────────

  Future<void> _onSignUpRequested(
    AuthSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: event.email.trim(),
        password: event.password,
      );

      if (credential.user != null) {
        // Update display name.
        await credential.user!.updateDisplayName(event.name.trim());

        // Create user document in Firestore.
        final user = User(
          id: credential.user!.uid,
          name: event.name.trim(),
          email: event.email.trim(),
          isOnline: true,
          lastSeen: DateTime.now(),
          createdAt: DateTime.now(),
        );
        await _firebaseDataSource.createUserDocument(user);

        emit(AuthAuthenticated(user));
      } else {
        emit(const AuthUnauthenticated());
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      emit(AuthError(_mapFirebaseAuthError(e.code)));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ─── Google Sign-In ───────────────────────────────────────────

  Future<void> _onGoogleSignInRequested(
    AuthGoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        // User cancelled the sign-in flow.
        emit(const AuthUnauthenticated());
        return;
      }

      final googleAuth = await googleUser.authentication;
      final credential = firebase_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);

      if (userCredential.user != null) {
        final fbUser = userCredential.user!;

        // If this is a new user, create a Firestore document.
        if (userCredential.additionalUserInfo?.isNewUser ?? false) {
          final user = User(
            id: fbUser.uid,
            name: fbUser.displayName ?? '',
            email: fbUser.email ?? '',
            phone: fbUser.phoneNumber,
            avatarUrl: fbUser.photoURL,
            isOnline: true,
            lastSeen: DateTime.now(),
            createdAt: DateTime.now(),
          );
          await _firebaseDataSource.createUserDocument(user);
          emit(AuthAuthenticated(user));
        } else {
          await _firebaseDataSource.updateUserOnlineStatus(
            fbUser.uid,
            isOnline: true,
          );
          emit(AuthAuthenticated(_firebaseUserToDomain(fbUser)));
        }
      } else {
        emit(const AuthUnauthenticated());
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      emit(AuthError(_mapFirebaseAuthError(e.code)));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ─── SignOut ──────────────────────────────────────────────────

  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser != null) {
        await _firebaseDataSource.updateUserOnlineStatus(
          currentUser.uid,
          isOnline: false,
        );
      }
      await _googleSignIn.signOut();
      await _firebaseAuth.signOut();
      emit(const AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ─── OTP Request ──────────────────────────────────────────────

  Future<void> _onOtpRequested(
    AuthOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _firebaseAuth.verifyPhoneNumber(
        phoneNumber: event.phone,
        verificationCompleted: (firebase_auth.PhoneAuthCredential credential) {
          // Auto-verification on Android — sign in immediately.
          _firebaseAuth.signInWithCredential(credential);
        },
        verificationFailed: (firebase_auth.FirebaseAuthException e) {
          if (!isClosed) {
            emit(AuthError(_mapFirebaseAuthError(e.code)));
          }
        },
        codeSent: (String verificationId, int? resendToken) {
          if (!isClosed) {
            emit(AuthOtpSent(verificationId));
          }
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          // Auto-retrieval timed out; the user must enter the code manually.
          if (!isClosed && state is! AuthOtpSent) {
            emit(AuthOtpSent(verificationId));
          }
        },
      );
    } on firebase_auth.FirebaseAuthException catch (e) {
      emit(AuthError(_mapFirebaseAuthError(e.code)));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ─── OTP Verify ───────────────────────────────────────────────

  Future<void> _onOtpVerified(
    AuthOtpVerified event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthOtpVerification());
    try {
      // The verificationId comes from the AuthOtpSent state.
      final verificationId = state is AuthOtpSent
          ? (state as AuthOtpSent).verificationId
          : '';

      if (verificationId.isEmpty) {
        emit(const AuthError(
            'Verification ID not found. Please request a new OTP.'));
        return;
      }

      final credential = firebase_auth.PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: event.code,
      );

      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);

      if (userCredential.user != null) {
        final fbUser = userCredential.user!;

        if (userCredential.additionalUserInfo?.isNewUser ?? false) {
          final user = User(
            id: fbUser.uid,
            name: fbUser.displayName ?? '',
            email: fbUser.email ?? '',
            phone: fbUser.phoneNumber,
            avatarUrl: fbUser.photoURL,
            isOnline: true,
            lastSeen: DateTime.now(),
            createdAt: DateTime.now(),
          );
          await _firebaseDataSource.createUserDocument(user);
          emit(AuthAuthenticated(user));
        } else {
          await _firebaseDataSource.updateUserOnlineStatus(
            fbUser.uid,
            isOnline: true,
          );
          emit(AuthAuthenticated(_firebaseUserToDomain(fbUser)));
        }
      } else {
        emit(const AuthUnauthenticated());
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      emit(AuthError(_mapFirebaseAuthError(e.code)));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ─── Internal: Auth user changed ──────────────────────────────

  Future<void> _onAuthUserChanged(
    _AuthUserChanged event,
    Emitter<AuthState> emit,
  ) async {
    if (event.user != null) {
      emit(AuthAuthenticated(event.user!));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  // ─── Error mapping ────────────────────────────────────────────

  String _mapFirebaseAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'The password is too weak. Use at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled.';
      case 'invalid-verification-code':
        return 'The verification code is invalid.';
      case 'invalid-verification-id':
        return 'The verification ID is invalid. Please request a new OTP.';
      case 'session-expired':
        return 'The OTP session has expired. Please request a new one.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method.';
      case 'invalid-credential':
        return 'The provided credentials are invalid.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return 'Authentication error. Please try again.';
    }
  }

  @override
  Future<void> close() {
    _authStateSubscription?.cancel();
    return super.close();
  }
}

/// Internal event used to pipe Firebase auth state changes into the bloc.
class _AuthUserChanged extends AuthEvent {
  final User? user;

  const _AuthUserChanged(this.user);

  @override
  List<Object?> get props => [user];
}
