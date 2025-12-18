import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:token_app/bloc/token_attender/bloc.dart';
import 'package:token_app/models/tickets.dart';
import 'package:token_app/screens/precharge_screen.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/button_widget.dart';

class UserRechargesScreen extends StatefulWidget {
  final String userId;

  const UserRechargesScreen({super.key, required this.userId});

  @override
  State<UserRechargesScreen> createState() => _UserRechargesScreenState();
}

class _UserRechargesScreenState extends State<UserRechargesScreen> {
  TokenItem? _selectedToken;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() {
    context.read<TokenAttenderBloc>().add(FetchTokens(widget.userId));
  }

  void _handleTokenSelection(TokenItem token) {
    setState(() {
      _selectedToken = (_selectedToken == token) ? null : token;
    });
  }

  void _navigateToPrechargeScreen() {
    if (_selectedToken == null) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PrechargeScreen(
          id: _selectedToken!.id,
          rechargeType: RechargeType.recharge,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<TokenAttenderBloc, TokenAttenderState>(
        listener: _blocListener,
        child: BlocBuilder<TokenAttenderBloc, TokenAttenderState>(
          builder: _blocBuilder,
        ),
      ),
    );
  }

  void _blocListener(BuildContext context, TokenAttenderState state) {
    if (state is TokenAttenderError) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al cargar los tokens')),
      );
    }
  }

  Widget _blocBuilder(BuildContext context, TokenAttenderState state) {
    if (state is TokenAttenderLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is TokenAttenderError) {
      return _buildErrorState();
    }

    if (state is TokenAttenderLoaded) {
      if (state.tokens.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.info_outline,
                size: 100,
                color: Colors.grey,
              ),
              SizedBox(height: 16),
              Text(
                'No tiene tokens registrados',
                style: StyleConstants.midRegularTS,
              ),
            ],
          ),
        );
      }
      return _buildLoadedState(state);
    }

    return _buildUnknownState();
  }

  Widget _buildErrorState() {
    return Center(
      child: Text(
        'Error al cargar los tokens',
        style: StyleConstants.midRegularTS,
      ),
    );
  }

  Widget _buildUnknownState() {
    return Center(
      child: Text(
        'Estado desconocido',
        style: StyleConstants.midRegularTS,
      ),
    );
  }

  Widget _buildLoadedState(TokenAttenderLoaded state) {
    return Column(
      children: [
        Expanded(child: _buildTokenList(state.tokens)),
        _buildRechargeButton(),
      ],
    );
  }

  Widget _buildTokenList(List<TokenItem> tokens) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: ListView.separated(
        itemCount: tokens.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) => _buildTokenCard(tokens[index]),
      ),
    );
  }

  Widget _buildTokenCard(TokenItem token) {
    final isSelected = _selectedToken == token;
    final formattedDate = DateFormat('dd/MM/yyyy')
        .format(DateTime.fromMillisecondsSinceEpoch(token.timestamp!));

    return GestureDetector(
      onTap: () => _handleTokenSelection(token),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: isSelected ? Colors.blue : Colors.transparent,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: SizedBox(
          height: 130,
          child: _buildTokenTile(token, formattedDate),
        ),
      ),
    );
  }

  Widget _buildTokenTile(TokenItem token, String formattedDate) {
    return ListTile(
      title: Text(
        'Token ${token.name}',
        style: StyleConstants.midBoldTS,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (token.status == 'registered') ? 'Activado el $formattedDate' : 'Desactivado',
            style: StyleConstants.smallRegularTS,
          ),
          Text(
            'Código: ${token.code}',
            style: StyleConstants.smallRegularTS,
          ),
        ],
      ),
      trailing: _buildTokenBalance(token),
    );
  }

  Widget _buildTokenBalance(TokenItem token) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '\$${token.balance.toStringAsFixed(2)}',
          style: StyleConstants.largeTS,
        ),
        Text(
          'Disponible',
          style: StyleConstants.extraSmallRegularTS,
        ),
      ],
    );
  }

  Widget _buildRechargeButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: ButtonWidget(
        text: "Recargar",
        onPressed: _selectedToken != null ? _navigateToPrechargeScreen : null,
      ),
    );
  }
}
