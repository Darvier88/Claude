import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/check_event_user/bloc.dart';
import 'package:token_app/screens/register_token/register_token_id.dart';
import 'package:token_app/widgets/button_widget.dart';

class PrechargeIdScan extends StatefulWidget {
  final String eventId;

  const PrechargeIdScan({
    super.key,
    required this.eventId,
  });

  @override
  State<PrechargeIdScan> createState() => _PrechargeIdScanState();
}

class _PrechargeIdScanState extends State<PrechargeIdScan> {
  final TextEditingController _controller = TextEditingController();
  bool isValidCedula = false;
  bool isChecking = false;

  @override
  void initState() {
    super.initState();
    context.read<CheckEventUserBloc>().add(const ResetCheckUser());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onCedulaChanged(String value) {
    setState(() {
      isValidCedula = value.length == 10;
    });
  }

  void _onCheckUserPressed() {
    context.read<CheckEventUserBloc>().add(
          CheckUser(widget.eventId, _controller.text),
        );
    setState(() {
      isChecking = true;
    });
  }

  void _resetChecking() {
    if (isChecking) {
      setState(() {
        isChecking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(title: const Text('Consultar asistente')),
      body: BlocListener<CheckEventUserBloc, CheckEventUserState>(
        listener: (context, state) {
          if (state is UserChecked || state is ErrorCheckingUser) {
            _resetChecking();
          }
        },
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: <Widget>[
                const Text('Ingresar cédula'),
                const SizedBox(height: 16),
                _buildCedulaInput(),
                const SizedBox(height: 16),
                ButtonWidget(
                  onPressed: (!isValidCedula || isChecking) ? null : _onCheckUserPressed,
                  text: 'Consultar',
                ),
                const SizedBox(height: 16),
                BlocBuilder<CheckEventUserBloc, CheckEventUserState>(
                  builder: (context, state) {
                    if (state is InitialCheckEventUserState) {
                      return const SizedBox.shrink();
                    } else if (state is CheckingUser) {
                      return const CircularProgressIndicator();
                    } else if (state is UserChecked) {
                      return _buildUserInfo(state);
                    } else if (state is ErrorCheckingUser) {
                      return Text(state.error);
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCedulaInput() {
    return TextField(
      controller: _controller,
      keyboardType: TextInputType.number,
      maxLength: 10,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        labelText: 'Cédula',
        counterText: '',
      ),
      onChanged: _onCedulaChanged,
    );
  }

  Widget _buildUserInfo(UserChecked state) {
    final uniqueTickets = state.user.getUniqueTicketItemsAndQuantity();
    final ticketsForRegister = state.user.countTotalTickets();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _infoText('Nombre', state.user.attender.fullName),
        _infoText('Correo', state.user.attender.email),
        const SizedBox(height: 16),
        _buildBalanceText(state.user.prechargeTotal),
        const SizedBox(height: 16),
        _buildTicketSummary(ticketsForRegister, uniqueTickets, state),
      ],
    );
  }

  Widget _buildTicketSummary(
      int ticketsForRegister, Map<String, int> uniqueTickets, UserChecked state) {
    final tokenCount = state.user.tokenItems.length;
    final allTokensRegistered = tokenCount >= ticketsForRegister;
    final hasNoTokens = tokenCount == 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (allTokensRegistered)
          const Text('Todos los tokens han sido registrados.')
        else if (hasNoTokens)
          const Text('No tiene tokens registrados.')
        else
          Text('Tiene ${ticketsForRegister - tokenCount} tokens por registrar.'),
        const SizedBox(height: 16),
        if (!allTokensRegistered) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  '$ticketsForRegister tickets disponibles para registrar.',
                ),
              ),
              IconButton(
                icon: const Icon(Icons.info_outline),
                tooltip: 'Ver detalle',
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Detalle de tickets'),
                      content: SingleChildScrollView(
                        child: _buildTicketTable(uniqueTickets),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Cerrar'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          ButtonWidget(
            text: 'Registrar',
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => RegisterTokenMainScreen(
                  balance: state.user.prechargeTotal,
                  attenderId: state.user.attender.id,
                  tokenLeft: ticketsForRegister - tokenCount,
                ),
              ));
            },
          ),
        ],
      ],
    );
  }

  Widget _infoText(String label, String value) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          TextSpan(text: value),
        ],
      ),
    );
  }

  Widget _buildBalanceText(double balance) {
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(
            text: 'Saldo Precarga: ',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          TextSpan(
            text: '\$${balance.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Color.fromARGB(255, 19, 64, 141),
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketTable(Map<String, int> tickets) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(4),
        1: FlexColumnWidth(1),
      },
      border: TableBorder.all(),
      children: tickets.entries.map((entry) {
        return TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Center(child: Text(entry.key)),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Center(child: Text(entry.value.toString())),
            ),
          ],
        );
      }).toList(),
    );
  }
}
