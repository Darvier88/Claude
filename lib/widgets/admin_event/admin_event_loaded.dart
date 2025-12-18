import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:geocoding/geocoding.dart';
import 'package:intl/intl.dart';
import 'package:maps_launcher/maps_launcher.dart';
import 'package:token_app/bloc/event_info/bloc.dart';
import 'package:token_app/bloc/logout/bloc.dart';
import 'package:token_app/constants/roles.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/screens/access_control_screen.dart';
import 'package:token_app/screens/balance_check_screen.dart';
import 'package:token_app/screens/last_orders_admin_screen.dart';
import 'package:token_app/screens/last_transactions_screen.dart';
import 'package:token_app/screens/precharge_id_scan.dart';
import 'package:token_app/screens/register_token_screen.dart';
import 'package:token_app/styles/app_color.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/screens/admin_qr_scanner_page.dart';

class AdminEventLoadedWidget extends StatelessWidget {
  final Event event;
  final String role;
  const AdminEventLoadedWidget(
      {super.key, required this.event, required this.role});

  String formatDate(DateTime dateTime) {
    // Define the desired date format
    final DateFormat formatter = DateFormat.yMMMMd('es').add_jm();

    // Format the DateTime to a string
    String formattedDate = formatter.format(dateTime);

    return formattedDate;
  }

  Future<String> getAddress(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        Placemark placemark = placemarks.first;
        // Access various properties such as placemark.name, placemark.locality, etc.
        // You can customize the returned address based on your preference.
        return '${placemark.name}, ${placemark.locality}, ${placemark.country}';
      } else {
        return 'No se encontró ninguna dirección';
      }
    } catch (e) {
      return "Error al obtener la dirección";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(event.name),
        actions: [
          IconButton(
              onPressed: () {
                BlocProvider.of<LogoutBloc>(context)
                    .add(const LogoutButtonPressed());
              },
              icon: const Icon(Icons.logout))
        ],
      ),
      floatingActionButton: SpeedDial(
          backgroundColor: AppColor.adminColor(),
          foregroundColor: Colors.white,
          icon: Icons.nfc_outlined,
          childMargin: const EdgeInsets.all(20),
          spacing: 20,
          children: [
            if (role == Role.superAdminRole)
              SpeedDialChild(
                  child: const Icon(Icons.app_registration),
                  label: 'Recargas',
                  labelStyle: StyleConstants.smallRegularTS,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const LastTransactionsScreen(),
                      ),
                    );
                  }),
            if (role == Role.superAdminRole)
              SpeedDialChild(
                  child: const Icon(Icons.food_bank),
                  label: 'Ordenes',
                  labelStyle: StyleConstants.smallRegularTS,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const LastOrdersFromAdminScreen(),
                      ),
                    );
                  }),
            if (role == Role.superAdminRole)
              SpeedDialChild(
                  child: const Icon(Icons.settings_accessibility),
                  label: 'Control de acceso',
                  labelStyle: StyleConstants.smallRegularTS,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const AccessControlScreen(
                          isAdmin: true,
                        ),
                      ),
                    );
                  }),
            if (role == Role.adminRole)
              SpeedDialChild(
                child: const Icon(Icons.attach_money),
                label: 'Consultar saldo',
                labelStyle: StyleConstants.smallRegularTS,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const BalanceCheckScreen(
                        isAdmin: true,
                      ),
                    ),
                  );
                },
              ),
            if (role == Role.adminRole)
              SpeedDialChild(
                child: const Icon(Icons.add),
                label: 'Registrar token',
                labelStyle: StyleConstants.smallRegularTS,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => RegisterTokenMainScreen(
                        flag: false,
                      ),
                    ),
                  );
                },
              ),
            if (role == Role.adminRole)
              SpeedDialChild(
                child: const Icon(Icons.qr_code_scanner),
                label: 'Lector QR',
                labelStyle: StyleConstants.smallRegularTS,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const QrScannerPage(),
                    ),
                  );
                },
              ),
            if (role == Role.adminRole)
              SpeedDialChild(
                child: const Icon(Icons.supervised_user_circle),
                label: 'Asistentes',
                labelStyle: StyleConstants.smallRegularTS,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => PrechargeIdScan(
                        eventId: event.id,
                      ),
                    ),
                  );
                },
              ),
          ]),
      body: RefreshIndicator(
        color: AppColor.adminColor(),
        onRefresh: () {
          BlocProvider.of<EventInfoBloc>(context).add(const LoadEvent());
          return Future<void>.delayed(Duration.zero);
        },
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: ListView(
              children: [
                ListTile(
                  title: Text(
                    "Usuario:",
                    style: StyleConstants.smallRegularTS,
                  ),
                  subtitle: Text(
                    Role.parseRole(role),
                    style: StyleConstants.smallRegularTS,
                  ),
                  leading: const Icon(Icons.verified_user),
                ),
                ListTile(
                  title: Text(
                    "Fecha de inicio:",
                    style: StyleConstants.smallRegularTS,
                  ),
                  subtitle: Text(
                    formatDate(event.startDate).toString(),
                    style: StyleConstants.smallRegularTS,
                  ),
                  leading: const Icon(Icons.calendar_month),
                ),
                ListTile(
                  title: Text(
                    "Fecha de culminación:",
                    style: StyleConstants.smallRegularTS,
                  ),
                  subtitle: Text(
                    formatDate(event.endDate).toString(),
                    style: StyleConstants.smallRegularTS,
                  ),
                  leading: const Icon(Icons.calendar_month),
                ),
                ListTile(
                  title: Text(
                    "Dirección:",
                    style: StyleConstants.smallRegularTS,
                  ),
                  subtitle: FutureBuilder(
                    future: getAddress(event.latitude, event.longitude),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Text(
                          "Cargando dirección",
                          style: StyleConstants.smallRegularTS,
                        );
                      } else if (snapshot.hasError) {
                        return Text(
                          "Error al cargar la dirección",
                          style: StyleConstants.smallRegularTS,
                        );
                      } else {
                        return Text(
                          snapshot.data ?? "Error al cargar la dirección",
                          style: StyleConstants.smallRegularTS,
                        );
                      }
                    },
                  ),
                  leading: const Icon(Icons.location_on_sharp),
                  trailing: IconButton(
                    icon: const Icon(Icons.open_in_new),
                    onPressed: () {
                      MapsLauncher.launchCoordinates(
                          event.latitude, event.longitude);
                    },
                  ),
                ),
                ListTile(
                  title: Text(
                    "${event.stores.length} puntos de venta activos",
                    style: StyleConstants.smallRegularTS,
                  ),
                  leading: const Icon(Icons.store),
                ),
                ListTile(
                  title: Text(
                    "${event.amountTokenForRegister} tokens por activar",
                    style: StyleConstants.smallRegularTS,
                  ),
                  leading: const Icon(Icons.nfc_rounded),
                ),
                ListTile(
                  title: Text(
                    "${event.amountTokenRegistered} tokens activados",
                    style: StyleConstants.smallRegularTS,
                  ),
                  leading: Icon(
                    Icons.check_circle_outline_rounded,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
