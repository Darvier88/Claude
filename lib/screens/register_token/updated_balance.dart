import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:token_app/bloc/balance_check/bloc.dart' as balance_check;
import 'package:token_app/bloc/register_token/bloc.dart' as register_token;
import 'package:token_app/providers/event_provider.dart';
import 'package:token_app/screens/register_token/register_token_id.dart';
import 'package:token_app/styles/app_color.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/admin_event/admin_event_loaded.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';
import 'package:token_app/widgets/button_widget.dart';

import '../../bloc/check_event_user/bloc.dart';

class UpdatedBalanceScreen extends StatelessWidget {
  final String token;
  final int tokensLeft;
  final String attenderId;
  final double updatedBalance;
  final double remainingBalance;
  const UpdatedBalanceScreen({
    super.key,
    required this.token,
    required this.updatedBalance,
    required this.tokensLeft,
    required this.attenderId,
    required this.remainingBalance,
  });

  @override
  Widget build(BuildContext context) {
    return BasicScafold(
      title: "Carga de saldo",
      canPop: false,
      automaticallyImplyLeading: false,
      bottom:
          (tokensLeft <= 0)
              ? [
                ButtonWidget(
                  text: "REGRESAR",
                  isBackButton: true,
                  onPressed: () {
                    BlocProvider.of<register_token.RegisterTokenBloc>(
                      context,
                    ).add(const register_token.ScanToken("admin"));
                    BlocProvider.of<balance_check.BalanceCheckBloc>(
                      context,
                    ).add(const balance_check.ScanToken("admin"));
                    BlocProvider.of<CheckEventUserBloc>(
                      context,
                    ).add(const ResetCheckUser());
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder:
                            (context) => AdminEventLoadedWidget(
                              event:
                                  Provider.of<EventProvider>(
                                    context,
                                    listen: false,
                                  ).event!,
                              role: 'event_admin',
                            ),
                      ),
                      (route) => false,
                    );
                  },
                ),
              ]
              : [
                ButtonWidget(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (context) => RegisterTokenMainScreen(
                              balance: remainingBalance,
                              attenderId: attenderId,
                              tokenLeft: tokensLeft,
                            ),
                      ),
                    );
                  },
                  text: 'Registrar',
                ),
              ],
      children: [
        Text(
          "Carga exitosa",
          textAlign: TextAlign.center,
          style: StyleConstants.midBoldTS,
        ),
        Text(token, textAlign: TextAlign.center, style: StyleConstants.midRegularTS),
        const SizedBox(height: 20),
        FaIcon(
          FontAwesomeIcons.solidCircleCheck,
          size: 120,
          color: AppColor.secondaryColor(),
        ),
        const SizedBox(height: 20),
        Text(
          "Evento registrado",
          textAlign: TextAlign.center,
          style: StyleConstants.midBoldTS,
        ),
        Text(
          Provider.of<EventProvider>(context, listen: false).event != null
              ? Provider.of<EventProvider>(context, listen: false).event!.name
              : "",
          textAlign: TextAlign.center,
          style: StyleConstants.midRegularTS,
        ),
        const SizedBox(height: 20),
        Text(
          "Nuevo saldo disponible",
          textAlign: TextAlign.center,
          style: StyleConstants.midBoldTS,
        ),
        Text(
          "\$${updatedBalance.toStringAsFixed(2)}",
          textAlign: TextAlign.center,
          style: StyleConstants.midRegularTS,
        ),
      ],
    );
  }
}
