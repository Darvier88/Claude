import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:token_app/bloc/last_orders_from_admin/bloc.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/styles/app_color.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/basic_screens/basic_error_screen.dart';
import 'package:token_app/widgets/basic_screens/basic_loading_screen.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';
import 'package:token_app/widgets/scanning_widgets/scanning_token_widget.dart';

class LastOrdersFromAdminScreen extends StatefulWidget {
  const LastOrdersFromAdminScreen({super.key});

  @override
  State<LastOrdersFromAdminScreen> createState() => _LastOrdersFromAdminScreenState();
}

class _LastOrdersFromAdminScreenState extends State<LastOrdersFromAdminScreen> {
  @override
  void initState() {
    BlocProvider.of<LastOrdersFromAdminBloc>(context).add(const ScanToken());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LastOrdersFromAdminBloc, LastOrdersFromAdminState>(
      builder: (context, state) {
        if (state is Scanning) {
          return const ScanningTokenScreen(scafoldTitle: "Ultimas transacciones");
        } else if (state is Loading) {
          return const BasicLoadingScreen(
            message: "Cargando transacciones anteriores...",
          );
        } else if (state is ScanningError) {
          return BasicErrorScreen(error: state.error);
        } else if (state is Error) {
          return BasicErrorScreen(error: state.error);
        } else if (state is Loaded) {
          List<LiteTransaction> sorted = [...state.transactions];

          sorted.sort((a, b) => b.createdTime.compareTo(a.createdTime));

          LiteTransaction lastTransaction = sorted[0];
          bool canDelete = lastTransaction.annulled == false;
          return RefreshIndicator(
            onRefresh: () {
              BlocProvider.of<LastOrdersFromAdminBloc>(
                context,
              ).add(Reload(state.token.code));
              return Future.delayed(Duration.zero);
            },
            child: BasicScafold(
              title: "Ultimas compras",
              children: [
                const SizedBox(height: 20),
                Text("Token ${state.token.code}", style: StyleConstants.midBoldTS),
                Text("\$ ${state.token.balance}", style: StyleConstants.midBoldTS),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: state.transactions.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      return TransactionsLiteWidget(
                        tokenCode: state.token.code,
                        transaction: state.transactions[index],
                        canDelete:
                            ((canDelete) &&
                                (state.transactions[index].id == lastTransaction.id)),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        } else {
          return const BasicErrorScreen(error: "Error desconocido");
        }
      },
    );
  }
}

class TransactionsLiteWidget extends StatelessWidget {
  final String tokenCode;
  final bool canDelete;
  final LiteTransaction transaction;

  const TransactionsLiteWidget({
    super.key,
    required this.transaction,
    required this.canDelete,
    required this.tokenCode,
  });

  Icon getIcon() {
    if (transaction.annulled) {
      return const Icon(Icons.cancel, color: Colors.red);
    } else {
      return Icon(Icons.check, color: AppColor.secondaryColor());
    }
  }

  Future<void> _showMyDialog(context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Advertencia'),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Se eliminará esta compra.'),
                Text('¿Está seguro que desea continuar?'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Atras'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Eliminar compra'),
              onPressed: () {
                BlocProvider.of<LastOrdersFromAdminBloc>(
                  context,
                ).add(DeleteLastOrder(tokenCode));
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: getIcon(),
      title: Text(
        "${transaction.description}  [\$${transaction.tokenNewBalance - transaction.tokenLastBalance}]",
        style: StyleConstants.smallBoldTS,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Text(
          //   "Nuevo saldo: \$${transaction.tokenNewBalance}",
          //   style: StyleConstants.smallRegularTS,
          // ),
          Text(
            "Creado: ${DateFormat('HH:mm:ss dd-MM-yyyy').format(transaction.createdTime)}\n",
            style: StyleConstants.smallRegularTS,
          ),
        ],
      ),
      trailing:
          canDelete
              ? IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  _showMyDialog(context);
                },
              )
              : null,
    );
  }
}
