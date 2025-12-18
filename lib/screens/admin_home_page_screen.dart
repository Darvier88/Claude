import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:token_app/bloc/auth/auth_bloc.dart';
import 'package:token_app/bloc/auth/auth_event.dart';
import 'package:token_app/bloc/event_info/bloc.dart';
import 'package:token_app/bloc/logout/bloc.dart';
import 'package:token_app/providers/event_provider.dart';
import 'package:token_app/widgets/admin_event/admin_event_loaded.dart';
import 'package:token_app/widgets/basic_screens/basic_error_screen.dart';
import 'package:token_app/widgets/basic_screens/basic_loading_screen.dart';

class AdminHomePage extends StatefulWidget {
  final String role;
  const AdminHomePage({super.key, required this.role});

  static Route<void> route(String role) {
    return MaterialPageRoute<void>(builder: (_) => AdminHomePage(role: role));
  }

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  @override
  void initState() {
    BlocProvider.of<EventInfoBloc>(context).add(const LoadEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LogoutBloc, LogoutState>(
      listener: (context, state) {
        if (state is LogedOut) {
          BlocProvider.of<AuthBloc>(context).add(LoggedOut());
        }
      },
      builder: (context, state) {
        return BlocConsumer<EventInfoBloc, EventInfoState>(
          listener: (context, state) {
            if (state is Loaded) {
              EventProvider eventProvider = Provider.of<EventProvider>(
                context,
                listen: false,
              );
              eventProvider.setEvent(state.event);
            }
          },
          builder: (context, state) {
            if (state is Loaded) {
              return AdminEventLoadedWidget(event: state.event, role: widget.role);
            } else if (state is Loading) {
              return const BasicLoadingScreen(
                message: "Cargando",
                title: "Administrador de tokens",
              );
            } else if (state is Error) {
              return BasicErrorScreen(
                error: state.error,
                title: "Administrador de tokens",
                errorButtonText: "Reintentar",
                onError: () {
                  BlocProvider.of<EventInfoBloc>(context).add(const LoadEvent());
                },
              );
            } else {
              return BasicErrorScreen(
                error: "Error: EventInfoState desconocido",
                title: "Administrador de tokens",
                errorButtonText: "Reintentar",
                onError: () {
                  BlocProvider.of<EventInfoBloc>(context).add(const LoadEvent());
                },
              );
            }
          },
        );
      },
    );
  }
}
