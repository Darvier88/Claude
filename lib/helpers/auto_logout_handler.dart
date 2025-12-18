import 'package:flutter/material.dart';
import 'package:token_app/helpers/logout_helper.dart';

class AutoLogoutHandler {
  static void handleLogout(BuildContext context, {String? message}) async {
    await LogoutHelper.performLogout(context, message: message);
  }

  static void handleApiError(BuildContext context, dynamic error) {
    String errorMessage = error.toString().replaceFirst('Exception: ', '');

    if (errorMessage.contains('LOGOUT_REQUIRED:') ||
        errorMessage.contains('Token invalido - sesión caducada') ||
        errorMessage.contains('Cuenta no válida')) {
      final cleanMessage = errorMessage
          .replaceFirst('LOGOUT_REQUIRED: ', '')
          .replaceFirst('Exception: ', '');

      handleLogout(context, message: cleanMessage);
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(errorMessage), backgroundColor: Colors.red));
  }
}
