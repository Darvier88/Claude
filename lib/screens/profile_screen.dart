import 'package:flutter/material.dart';
import 'package:token_app/constants/policy_texts.dart';
import 'package:token_app/helpers/logout_helper.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/screens/account_settings_screen.dart';
import 'package:token_app/screens/terms_screen.dart';

class ProfileScreen extends StatelessWidget {
  final AttenderProfile attender;

  const ProfileScreen({super.key, required this.attender});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi Perfil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.account_circle, size: 80, color: Colors.blueGrey),
                const SizedBox(height: 16),
                Text(attender.fullName, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(Icons.badge),
                  title: const Text('Cédula de Identidad'),
                  subtitle: Text(attender.idDocument ?? 'No vinculada'),
                  // trailing:
                  //     attender.idDocument == null
                  //         ? ElevatedButton(
                  //           style: ElevatedButton.styleFrom(
                  //             backgroundColor: Theme.of(context).primaryColor,
                  //             foregroundColor: Colors.white,
                  //           ),
                  //           onPressed: () {
                  //             Navigator.push(
                  //               context,
                  //               MaterialPageRoute(
                  //                 builder:
                  //                     (context) => LinkDocumentScreen(
                  //                       attender: attender,
                  //                       onDocumentLinked: () {
                  //                         ScaffoldMessenger.of(context).showSnackBar(
                  //                           const SnackBar(
                  //                             content: Text(
                  //                               'Cédula vinculada exitosamente',
                  //                             ),
                  //                             backgroundColor: Colors.green,
                  //                           ),
                  //                         );
                  //                       },
                  //                     ),
                  //               ),
                  //             );
                  //           },
                  //           child: const Text('Vincular'),
                  //         )
                  //         : null,
                ),
                ListTile(
                  leading: const Icon(Icons.email),
                  title: const Text('Correo Electrónico'),
                  subtitle: Text(attender.email),
                ),
                ListTile(
                  leading: const Icon(Icons.phone),
                  title: const Text('Teléfono'),
                  subtitle: Text(attender.phoneNumber ?? 'No registrado'),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon: const Icon(Icons.settings),
                  label: const Text('Configuración de Cuenta'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AccountSettingsScreen(attender: attender),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  label: const Text('Cerrar sesión'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    await LogoutHelper.performLogout(context);
                  },
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => TermsScreen(
                              title: 'Términos y Condiciones',
                              content: PolicyTexts.termsAndConditions,
                            ),
                      ),
                    );
                  },
                  child: const Text('Términos y Condiciones'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => TermsScreen(
                              title: 'Política de Uso de Datos',
                              content: PolicyTexts.dataUsagePolicy,
                            ),
                      ),
                    );
                  },
                  child: const Text('Política de Uso de Datos'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => TermsScreen(
                              title: 'Política de Recargas',
                              content: PolicyTexts.rechargePolicy,
                            ),
                      ),
                    );
                  },
                  child: const Text('Política de Recargas '),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
