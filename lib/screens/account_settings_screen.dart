import 'package:flutter/material.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/screens/change_password_screen.dart';
import 'package:token_app/screens/delete_account_screen.dart';
import 'package:token_app/screens/logout_all_sessions_screen.dart';

class AccountSettingsScreen extends StatelessWidget {
  final AttenderProfile attender;

  const AccountSettingsScreen({super.key, required this.attender});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración de Cuenta'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.lock, color: Colors.orange),
                    title: const Text('Cambiar Contraseña'),
                    subtitle: const Text('Actualiza tu contraseña de acceso'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChangePasswordScreen(attender: attender),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.security, color: Colors.green),
                    title: const Text('Cerrar Todas las Sesiones'),
                    subtitle: const Text('Cierra sesión en todos los dispositivos'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => LogoutAllSessionsScreen(attender: attender),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 8),
            Divider(),
            SizedBox(height: 8),
            Card(
              color: Colors.red.shade50,
              child: ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.red),
                title: const Text(
                  'Eliminar Cuenta Permanentemente',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'Esta acción no se puede deshacer',
                  style: TextStyle(color: Colors.red),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.red),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DeleteAccountScreen(attender: attender),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
