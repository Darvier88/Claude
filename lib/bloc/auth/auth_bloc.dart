import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:token_app/bloc/auth/auth_event.dart';
import 'package:token_app/bloc/auth/auth_state.dart';
import 'package:token_app/constants/roles.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/repository/api_repository.dart';
import 'package:token_app/repository/secure_storage_repository.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final ApiRepository apiRepository;
  final SecureStorageRepository secureStorageRepository;

  static const Duration _stateTransitionDelay = Duration(milliseconds: 100);

  AuthBloc(this.apiRepository, this.secureStorageRepository)
    : super(AuthenticationLoading()) {
    on<AppStarted>(_handleAppStarted);
    on<LoggedIn>(_handleLoggedIn);
    on<LoggedInAttender>(_handleLoggedInAttender);
    on<LoggedOut>(_handleLoggedOut);
    on<AccountDeleted>(_handleAccountDeleted);
    on<LogoutAllSessions>(_handleLogoutAllSessions);
  }

  Future<void> _clearCredentials() async {
    try {
      debugPrint('AuthBloc: Starting credential cleanup...');
      await secureStorageRepository.deleteCredentials();
      debugPrint('AuthBloc: Credentials cleared successfully');
    } catch (e) {
      debugPrint('AuthBloc: Failed to clear credentials: $e');
    }
  }

  void _emitRoleBasedState(String userRole, Emitter<AuthState> emit) {
    switch (userRole) {
      case Role.adminRole:
        emit(AdminAuthenticated());
        break;
      case Role.superAdminRole:
        emit(SuperAdminAuthenticated());
        break;
      case Role.vendorRole:
        emit(SalesAuthenticated());
        break;
      default:
        emit(Unauthenticated());
    }
  }

  void _handleAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    try {
      final token = await secureStorageRepository.getSessionToken();
      final userType = await secureStorageRepository.getUserType();

      if (token == null || userType == null) {
        debugPrint('AuthBloc: No session token or user type found. User is logged out.');
        emit(Unauthenticated());
        return;
      }

      debugPrint('AuthBloc: Found token. Validating session for user type: $userType');

      if (userType == 'attender') {
        await apiRepository.isValidSessionAttender(token);
        debugPrint('AuthBloc: Attender session validation successful');
        emit(AttenderAuthenticated());
      } else {
        LoginResponse loginResponse = await apiRepository.isValidSession(token);
        debugPrint(
          'AuthBloc: User session validation successful for role: ${loginResponse.userRole}',
        );
        _emitRoleBasedState(loginResponse.userRole, emit);
      }
    } catch (e) {
      debugPrint('AuthBloc: A critical error occurred during session validation: $e');
      await _clearCredentials();
      emit(Unauthenticated());
    }
  }

  void _handleLoggedIn(LoggedIn event, Emitter<AuthState> emit) async {
    try {
      emit(AuthenticationLoading());
      await secureStorageRepository.saveSessionToken(event.loginResponse.jwt);
      await secureStorageRepository.saveUserId(event.loginResponse.userId);
      await secureStorageRepository.saveUserType('user');

      if (event.loginResponse.userRole == Role.adminRole &&
          event.loginResponse.eventId != null) {
        await secureStorageRepository.saveEventId(event.loginResponse.eventId!);
      } else if (event.loginResponse.userRole == Role.superAdminRole &&
          event.loginResponse.eventId != null) {
        await secureStorageRepository.saveEventId(event.loginResponse.eventId!);
      } else if (event.loginResponse.userRole == Role.vendorRole &&
          event.loginResponse.storeId != null) {
        await secureStorageRepository.saveStoreId(event.loginResponse.storeId!);
      }

      _emitRoleBasedState(event.loginResponse.userRole, emit);
    } catch (e) {
      debugPrint('AuthBloc: Failed to save session in _handleLoggedIn: $e');
      emit(Unauthenticated());
    }
  }

  void _handleLoggedInAttender(LoggedInAttender event, Emitter<AuthState> emit) async {
    try {
      emit(AuthenticationLoading());
      await secureStorageRepository.saveSessionToken(event.loginResponse.jwt);
      await secureStorageRepository.saveUserId(event.loginResponse.userId);
      await secureStorageRepository.saveUserType('attender');
      emit(AttenderAuthenticated());
    } catch (e) {
      debugPrint('AuthBloc: Failed to save session in _handleLoggedInAttender: $e');
      emit(Unauthenticated());
    }
  }

  Future<void> _handleLogoutEvents(Emitter<AuthState> emit) async {
    try {
      emit(AuthenticationLoading());
      await _clearCredentials();
      await Future.delayed(_stateTransitionDelay);
      emit(Unauthenticated());
    } catch (e) {
      emit(Unauthenticated());
    }
  }

  void _handleLoggedOut(LoggedOut event, Emitter<AuthState> emit) async {
    await _handleLogoutEvents(emit);
  }

  void _handleAccountDeleted(AccountDeleted event, Emitter<AuthState> emit) async {
    await _handleLogoutEvents(emit);
  }

  void _handleLogoutAllSessions(LogoutAllSessions event, Emitter<AuthState> emit) async {
    await _handleLogoutEvents(emit);
  }
}
