import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:token_app/bloc/last_orders/bloc.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/basic_screens/basic_error_screen.dart';
import 'package:token_app/widgets/basic_screens/basic_loading_screen.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';

class LastOrdersScreen extends StatefulWidget {
  const LastOrdersScreen({super.key});

  @override
  State<LastOrdersScreen> createState() => _LastOrdersScreenState();
}

class _LastOrdersScreenState extends State<LastOrdersScreen> {
  @override
  void initState() {
    BlocProvider.of<LastOrdersBloc>(context).add(const LoadLastOrders(25));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LastOrdersBloc, LastOrdersState>(
      builder: (context, state) {
        if (state is Loading) {
          return const BasicLoadingScreen(message: "Cargando ordenes anteriores...");
        } else if (state is Error) {
          return BasicErrorScreen(error: state.error);
        } else if (state is Loaded) {
          return RefreshIndicator(
            onRefresh: () {
              BlocProvider.of<LastOrdersBloc>(context).add(const LoadLastOrders(25));
              return Future.delayed(Duration.zero);
            },
            child: BasicScafold(
              title: "Últimas ordenes creadas",
              children: [
                // Text(
                //   "Mostrando las ultimas ordenes",
                //   textAlign: TextAlign.center,
                //   style: StyleConstants.largeTS,
                // ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: state.orders.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      return TransactionLiteWidget(transaction: state.orders[index]);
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

class TransactionLiteWidget extends StatelessWidget {
  final LiteTransaction transaction;

  const TransactionLiteWidget({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    double amount = (transaction.tokenLastBalance - transaction.tokenNewBalance).abs();
    bool isSuccess = transaction.status.toLowerCase() == 'success';
    String statusText = isSuccess ? 'Aprobado' : 'Rechazado';
    Color statusColor = isSuccess ? Colors.green : Colors.red;

    return ListTile(
      title: Text(
        "Token: ${transaction.tokenCode ?? transaction.tokenId}",
        style: StyleConstants.smallBoldTS,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Creado: ${DateFormat('HH:mm:ss dd-MM-yyyy').format(transaction.createdTime)}",
            style: StyleConstants.smallRegularTS,
          ),
          Text(
            "Estado: $statusText",
            style: StyleConstants.smallRegularTS.copyWith(
              color: statusColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      trailing: Text("\$${amount.toStringAsFixed(2)}", style: StyleConstants.smallBoldTS),
    );
  }
}
