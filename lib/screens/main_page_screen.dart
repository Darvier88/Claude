import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/event_all/bloc.dart';
import 'package:token_app/bloc/user_info/user_info_bloc.dart';
import 'package:token_app/repository/api_repository.dart';
import 'package:token_app/repository/secure_storage_repository.dart';
import 'package:token_app/screens/attender_login_screen.dart';
import 'package:token_app/screens/events_screen.dart';
import 'package:token_app/screens/explore_screen.dart';
import 'package:token_app/screens/profile_screen.dart';
import 'package:token_app/screens/purchase_tickets_screen.dart';
import 'package:token_app/screens/register_screen.dart';
import 'package:token_app/screens/login_screen.dart';
import 'package:token_app/models/api_responses.dart';

class MainPageScreen extends StatefulWidget {
  const MainPageScreen({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(builder: (_) => const MainPageScreen());
  }

  @override
  State<MainPageScreen> createState() => _MainPageScreenState();
}

class _MainPageScreenState extends State<MainPageScreen> with TickerProviderStateMixin {
  final currentTab = ValueNotifier(0);
  late final tabController = TabController(length: 1, vsync: this, initialIndex: 0);
  late final loggedTabController = TabController(length: 3, vsync: this, initialIndex: 0);
  List<Event> _allEvents = [];

  String getFirstName(String fullName) {
    return fullName.split(' ').first;
  }

  Widget buildDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              const Center(
                child: Text(
                  'Mi cuenta',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Divider(
                color: Colors.black26,
                thickness: 1,
                height: 20,
                indent: 16,
                endIndent: 16,
              ),
              ListTile(
                leading: const Icon(Icons.login, color: Colors.black),
                title: const Text(
                  'Iniciar Sesión',
                  style: TextStyle(color: Colors.black),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AttenderLoginScreen()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.person_add_alt_1, color: Colors.black),
                title: const Text('Registrarse', style: TextStyle(color: Colors.black)),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const RegisterScreen()),
                  );
                },
              ),
              const Divider(
                color: Colors.black26,
                thickness: 1,
                height: 20,
                indent: 16,
                endIndent: 16,
              ),
              ListTile(
                leading: const Icon(Icons.event_available, color: Colors.black),
                title: const Text('Administrador', style: TextStyle(color: Colors.black)),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                  );
                },
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Image.asset('assets/logo.png', height: 50),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) =>
              EventAllBloc(ApiRepository(SecureStorageRepository()))
                ..add(LoadAllEvents()),
      child: FutureBuilder(
        future: SecureStorageRepository().getUserId(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            if (snapshot.hasData) {
              context.read<UserInfoBloc>().add(LoadUserInfo(snapshot.data.toString()));

              return BlocBuilder<EventAllBloc, EventAllState>(
                builder: (context, eventState) {
                  if (eventState is LoadedEvents) {
                    _allEvents = eventState.events;
                  }

                  return BlocBuilder<UserInfoBloc, UserInfoState>(
                    builder: (context, userState) {
                      return Scaffold(
                        appBar: AppBar(
                          title: const Text(
                            'MACAK Eventos',
                            style: TextStyle(color: Colors.white),
                          ),
                          backgroundColor: const Color(0xFF0051D2),
                          centerTitle: false,
                          iconTheme: const IconThemeData(color: Colors.white),
                          actions: [
                            if (userState is UserLoaded)
                              Row(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                                    child: Center(
                                      child: Text(
                                        getFirstName(userState.user.fullName),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontFamily: 'Lato',
                                        ),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.account_circle),
                                    color: Colors.white,
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (context) =>
                                                  ProfileScreen(attender: userState.user),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                          ],
                        ),
                        body:
                            eventState is Loading
                                ? const Center(child: CircularProgressIndicator())
                                : TabBarView(
                                  controller: loggedTabController,
                                  children: [
                                    EventsScreen(
                                      events: _allEvents,
                                      userId: snapshot.data.toString(),
                                    ),
                                    ExploreScreen(events: _allEvents),
                                    PurchaseTicketsScreen(
                                      userId: snapshot.data.toString(),
                                    ),
                                  ],
                                ),
                        bottomNavigationBar: BottomAppBar(
                          child: TabBar(
                            controller: loggedTabController,
                            tabs: const [
                              Tab(icon: Icon(Icons.event), text: 'Eventos'),
                              Tab(icon: Icon(Icons.search), text: 'Explorar'),
                              Tab(
                                icon: Icon(Icons.shopping_cart_checkout),
                                text: 'Entradas',
                              ),
                              // Tab(icon: Icon(Icons.topic), text: 'Recargar'),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            } else {
              return BlocBuilder<EventAllBloc, EventAllState>(
                builder: (context, eventState) {
                  if (eventState is LoadedEvents) {
                    _allEvents = eventState.events;
                  }

                  return Scaffold(
                    drawer: buildDrawer(),
                    appBar: AppBar(
                      title: const Text(
                        'MACAK Eventos',
                        style: TextStyle(color: Colors.white),
                      ),
                      backgroundColor: const Color(0xFF0051D2),
                      centerTitle: false,
                      iconTheme: const IconThemeData(color: Colors.white),
                    ),
                    body:
                        eventState is Loading
                            ? const Center(child: CircularProgressIndicator())
                            : TabBarView(
                              controller: tabController,
                              children: [EventsScreen(events: _allEvents)],
                            ),
                    bottomNavigationBar: BottomAppBar(
                      child: TabBar(
                        controller: tabController,
                        tabs: const [Tab(icon: Icon(Icons.event), text: 'Eventos')],
                      ),
                    ),
                  );
                },
              );
            }
          } else {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
        },
      ),
    );
  }
}
