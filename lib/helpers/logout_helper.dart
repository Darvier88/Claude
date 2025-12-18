import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/auth/auth_bloc.dart';
import 'package:token_app/bloc/auth/auth_event.dart';
import 'package:token_app/repository/secure_storage_repository.dart';
import 'package:token_app/screens/main_page_screen.dart';

class LogoutHelper {
  static Future<void> performLogout(BuildContext context, {String? message}) async {
    try {
      final secureStorage = context.read<SecureStorageRepository>();

      if (context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return const AlertDialog(
              content: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: 16),
                  Text("Cerrando sesión..."),
                ],
              ),
            );
          },
        );
      }

      await _clearStorageWithRetry(secureStorage);

      if (context.mounted) {
        context.read<AuthBloc>().add(LoggedOut());

        Navigator.of(context).pop();

        if (message != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 3),
            ),
          );
        }

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const MainPageScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      debugPrint("LogoutHelper: Error during logout: $e");
      if (context.mounted) {
        Navigator.of(context).pop();

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const MainPageScreen()),
          (route) => false,
        );
      }
    }
  }

  static Future<void> _clearStorageWithRetry(
    SecureStorageRepository secureStorage,
  ) async {
    const maxRetries = 3;

    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        debugPrint("LogoutHelper: Storage clear attempt $attempt");

        await secureStorage.deleteCredentials();

        final cleared = await secureStorage.areCredentialsCleared();

        if (cleared) {
          return;
        } else {
          if (attempt < maxRetries) {
            await Future.delayed(Duration(milliseconds: 100 * attempt));
          }
        }
      } catch (e) {
        if (attempt == maxRetries) {
          rethrow;
        }
        await Future.delayed(Duration(milliseconds: 100 * attempt));
      }
    }
  }

  static Future<void> performSilentLogout(BuildContext context) async {
    try {
      final secureStorage = context.read<SecureStorageRepository>();
      await _clearStorageWithRetry(secureStorage);

      if (context.mounted) {
        context.read<AuthBloc>().add(LoggedOut());
      }
    } catch (e) {
      if (context.mounted) {
        context.read<AuthBloc>().add(LoggedOut());
      }
    }
  }
}
