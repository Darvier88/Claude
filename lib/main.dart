import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:token_app/bloc/auth/auth_bloc.dart';
import 'package:token_app/bloc/auth/auth_event.dart';
import 'package:token_app/bloc/auth/auth_state.dart';
import 'package:token_app/bloc/balance_check/bloc.dart';
import 'package:token_app/bloc/buy_ticket/buy_ticket_bloc.dart';
import 'package:token_app/bloc/check_event_user/check_event_user_bloc.dart';
import 'package:token_app/bloc/check_payment/check_payment_bloc.dart';
import 'package:token_app/bloc/create_order/bloc.dart';
import 'package:token_app/bloc/event_all/bloc.dart';
import 'package:token_app/bloc/event_info/event_info_bloc.dart';
import 'package:token_app/bloc/forgot_password/forgot_password_bloc.dart';
import 'package:token_app/bloc/last_orders/bloc.dart';
import 'package:token_app/bloc/last_orders_from_admin/bloc.dart';
import 'package:token_app/bloc/last_transactions/bloc.dart';
import 'package:token_app/bloc/login/bloc.dart';
import 'package:token_app/bloc/logout/logout_bloc.dart';
import 'package:token_app/bloc/payment_url/payment_url_bloc.dart';
import 'package:token_app/bloc/pdf_report/bloc.dart';
import 'package:token_app/bloc/purchase_ticket/purchase_ticket_bloc.dart';
import 'package:token_app/bloc/register_token/bloc.dart';
import 'package:token_app/bloc/reports/bloc.dart';
import 'package:token_app/bloc/scan_pay/bloc.dart';
import 'package:token_app/bloc/selling_point/bloc.dart';
import 'package:token_app/bloc/ticket_all/ticket_all_bloc.dart';
import 'package:token_app/bloc/token_attender/token_attender_bloc.dart';
import 'package:token_app/bloc/user_info/user_info_bloc.dart';
import 'package:token_app/constants/roles.dart';
import 'package:token_app/providers/event_provider.dart';
import 'package:token_app/providers/store_provider.dart';
import 'package:token_app/providers/user_provider.dart';
import 'package:token_app/repository/api_repository.dart';
import 'package:token_app/repository/secure_storage_repository.dart';
import 'package:token_app/repository/token_repository.dart';
import 'package:token_app/screens/admin_home_page_screen.dart';
import 'package:token_app/screens/main_page_screen.dart';
import 'package:token_app/screens/store_screen.dart';
import 'package:token_app/styles/themes/admin_theme.dart';
import 'package:token_app/styles/themes/sales_theme.dart';
import 'package:token_app/styles/themes/theme_provider.dart';
import 'package:token_app/widgets/basic_screens/basic_loading_screen.dart';
import 'bloc/update_balance_bloc/bloc.dart';
import 'package:intl/date_symbol_data_local.dart'; // Import this to initialize locale data

void main() async {
  const tokenRepository = TokenRepository();
  SecureStorageRepository secureStorageRepository = SecureStorageRepository();
  ApiRepository apiRepository = ApiRepository(secureStorageRepository);

  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  initializeDateFormatting('es_ES', null).then(
    (_) => runApp(
      App(
        tokenRepository: tokenRepository,
        apiRepository: apiRepository,
        secureStorageRepository: secureStorageRepository,
      ),
    ),
  );
}

class App extends StatelessWidget {
  final TokenRepository tokenRepository;
  final ApiRepository apiRepository;
  final SecureStorageRepository secureStorageRepository;
  const App({
    super.key,
    required this.tokenRepository,
    required this.apiRepository,
    required this.secureStorageRepository,
  });

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [RepositoryProvider(create: (context) => tokenRepository)],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create:
                (context) =>
                    AuthBloc(apiRepository, secureStorageRepository)..add(AppStarted()),
          ),
          BlocProvider(create: (context) => LoginBloc(apiRepository)),
          BlocProvider(create: (context) => LogoutBloc(apiRepository)),
          BlocProvider(create: (context) => UpdateBalanceBloc(apiRepository)),
          BlocProvider(create: (context) => PDFReportBloc()),
          BlocProvider(create: (context) => EventAllBloc(apiRepository)),
          BlocProvider(create: (context) => TicketAllBloc(apiRepository)),
          BlocProvider(create: (context) => BuyTicketBloc(apiRepository)),
          BlocProvider(
            create:
                (context) => PaymentUrlBloc(
                  apiRepository: apiRepository,
                  secureStorage: secureStorageRepository,
                ),
          ),
          BlocProvider(
            create: (context) => ForgotPasswordBloc(apiRepository: apiRepository),
          ),
          BlocProvider(
            create:
                (context) => CheckPaymentBloc(
                  apiRepository: apiRepository,
                  secureStorage: secureStorageRepository,
                ),
          ),
          BlocProvider(create: (context) => CheckEventUserBloc(apiRepository)),
          BlocProvider(create: (context) => TokenAttenderBloc(apiRepository)),
          BlocProvider(create: (context) => PurchaseTicketBloc(apiRepository)),
          BlocProvider(
            create: (context) => CreateOrderBloc(apiRepository, secureStorageRepository),
          ),
          BlocProvider(
            create: (context) => LastOrdersBloc(apiRepository, secureStorageRepository),
          ),
          BlocProvider(
            create: (context) => LastTransactionsBloc(apiRepository, tokenRepository),
          ),
          BlocProvider(
            create: (context) => LastOrdersFromAdminBloc(apiRepository, tokenRepository),
          ),
          BlocProvider(
            create: (context) => EventInfoBloc(apiRepository, secureStorageRepository),
          ),
          BlocProvider(
            create: (context) => ReportsBloc(apiRepository, secureStorageRepository),
          ),
          BlocProvider(
            create: (context) => StoreBloc(apiRepository, secureStorageRepository),
          ),
          BlocProvider(
            create: (context) => UserInfoBloc(apiRepository, secureStorageRepository),
          ),
          BlocProvider(
            create:
                (context) => RegisterTokenBloc(
                  tokenRepository,
                  apiRepository,
                  secureStorageRepository,
                ),
          ),
          BlocProvider(
            create:
                (context) => BalanceCheckBloc(
                  tokenRepository,
                  apiRepository,
                  secureStorageRepository,
                ),
          ),
          BlocProvider(
            create:
                (context) =>
                    ScanPayBloc(tokenRepository, apiRepository, secureStorageRepository),
          ),
        ],
        child: MultiProvider(
          providers: [
            Provider<ApiRepository>.value(value: apiRepository),
            Provider<SecureStorageRepository>.value(value: secureStorageRepository),
            ChangeNotifierProvider(create: (context) => StoreProvider()),
            ChangeNotifierProvider(create: (context) => EventProvider()),
            ChangeNotifierProvider(create: (context) => ThemeProvider(adminTheme)),
            ChangeNotifierProvider(create: (context) => UserProvider()),
          ],
          child: const AppView(),
        ),
      ),
    );
  }
}

class AppView extends StatefulWidget {
  const AppView({super.key});

  @override
  State<AppView> createState() => _AppViewState();
}

class _AppViewState extends State<AppView> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  NavigatorState get _navigator => _navigatorKey.currentState!;
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return MaterialApp(
      title: 'Macak',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.currentTheme,
      // .copyWith(
      //     textSelectionTheme: TextSelectionThemeData(
      //         selectionHandleColor: Colors.blue,
      //         cursorColor: Colors.blue,
      //         selectionColor: Colors.blue[100]))
      navigatorKey: _navigatorKey,
      // theme: ThemeData(
      //   primaryColor: Colors.blue,
      //   colorScheme: ColorScheme.fromSwatch(
      //       primarySwatch: Colors.blue, backgroundColor: Colors.white),
      //   useMaterial3: true,
      // ),
      // home: const LoginScreen(),
      builder: (context, child) {
        return BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AdminAuthenticated) {
              Provider.of<ThemeProvider>(context, listen: false).setTheme(adminTheme);
              _navigator.pushAndRemoveUntil<void>(
                AdminHomePage.route(Role.adminRole),
                (route) => false,
              );
            } else if (state is SuperAdminAuthenticated) {
              Provider.of<ThemeProvider>(context, listen: false).setTheme(adminTheme);
              _navigator.pushAndRemoveUntil<void>(
                AdminHomePage.route(Role.superAdminRole),
                (route) => false,
              );
            } else if (state is SalesAuthenticated) {
              Provider.of<ThemeProvider>(context, listen: false).setTheme(salesTheme);
              _navigator.pushAndRemoveUntil<void>(StoreScreen.route(), (route) => false);
            } else if (state is Unauthenticated) {
              Provider.of<ThemeProvider>(context, listen: false).setTheme(adminTheme);
              _navigator.pushAndRemoveUntil<void>(
                MainPageScreen.route(),
                (route) => false,
              );
            } else if (state is AttenderAuthenticated) {
              _navigator.pushAndRemoveUntil<void>(
                MainPageScreen.route(),
                (route) => false,
              );
            }
          },
          child: child,
        );
      },
      onGenerateRoute:
          (_) => MaterialPageRoute<void>(
            builder: (_) => const BasicLoadingScreen(message: "Cargando..."),
          ),
    );
  }
}
