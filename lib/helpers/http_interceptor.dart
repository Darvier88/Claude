import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:token_app/repository/secure_storage_repository.dart';

class HttpInterceptor {
  static Future<http.Response> handleResponse(
    http.Response response,
    SecureStorageRepository secureStorage,
    Function() onLogoutRequired,
  ) async {
    if (response.statusCode == 401) {
      try {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['error'] ?? '';

        if (errorMessage == 'Token invalido - sesión caducada' ||
            errorMessage == 'Cuenta no válida') {
          await secureStorage.deleteCredentials();
          onLogoutRequired();
        }

        if (errorBody['logout'] == true) {
          await secureStorage.deleteCredentials();
          onLogoutRequired();
        }
      } catch (e) {
        await secureStorage.deleteCredentials();
        onLogoutRequired();
      }
    }

    return response;
  }
}

class ApiError {
  final String message;
  final int statusCode;
  final bool requiresLogout;

  ApiError({
    required this.message,
    required this.statusCode,
    this.requiresLogout = false,
  });

  factory ApiError.fromResponse(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      final message = body['message'] ?? body['error'] ?? 'Error desconocido';
      final requiresLogout =
          body['logout'] == true ||
          message == 'Token invalido - sesión caducada' ||
          message == 'Cuenta no válida';

      return ApiError(
        message: message,
        statusCode: response.statusCode,
        requiresLogout: requiresLogout,
      );
    } catch (e) {
      return ApiError(message: 'Error de conexión', statusCode: response.statusCode);
    }
  }
}
