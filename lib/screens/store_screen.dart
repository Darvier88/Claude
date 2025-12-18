import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:token_app/bloc/auth/auth_bloc.dart';
import 'package:token_app/bloc/auth/auth_event.dart';
import 'package:token_app/bloc/logout/bloc.dart';
import 'package:token_app/bloc/selling_point/bloc.dart';
import 'package:token_app/providers/store_provider.dart';
import 'package:token_app/widgets/basic_screens/basic_error_screen.dart';
import 'package:token_app/widgets/basic_screens/basic_loading_screen.dart';
import 'package:token_app/widgets/create_order/create_order_widget.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(builder: (_) => const StoreScreen());
  }

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  @override
  void initState() {
    BlocProvider.of<StoreBloc>(context).add(const LoadStore());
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
        return BlocConsumer<StoreBloc, StoreState>(
          listener: (context, state) {
            if (state is Loaded) {
              Provider.of<StoreProvider>(context, listen: false).setStore(state.store);
            }
          },
          builder: (context, state) {
            if (state is Loading) {
              return const BasicLoadingScreen(message: "Cargando el punto de venta");
            } else if (state is Loaded) {
              return const CreateOrderScreen();
            } else if (state is Error) {
              return BasicErrorScreen(
                error: state.error,
                title: "Punto de venta",
                errorButtonText: "Reintentar",
                onError: () {
                  BlocProvider.of<StoreBloc>(context).add(const LoadStore());
                },
              );
            } else {
              return BasicErrorScreen(
                error: "Estado desconocido en StoreState",
                title: "Punto de venta",
                errorButtonText: "Reintentar",
                onError: () {
                  BlocProvider.of<StoreBloc>(context).add(const LoadStore());
                },
              );
            }
          },
        );
      },
    );
  }
}
