import 'package:flutter/material.dart';
import 'package:token_app/screens/payment_screens/payment_render.dart';

enum RechargeType { precharge, recharge }

class PrechargeScreen extends StatefulWidget {
  final String id;
  final RechargeType rechargeType;

  const PrechargeScreen({super.key, required this.id, required this.rechargeType});

  factory PrechargeScreen.precharge({required String purchaseTicketId}) {
    return PrechargeScreen(id: purchaseTicketId, rechargeType: RechargeType.precharge);
  }

  factory PrechargeScreen.recharge({required String tokenId}) {
    return PrechargeScreen(id: tokenId, rechargeType: RechargeType.recharge);
  }

  @override
  State<PrechargeScreen> createState() => _PrechargeScreenState();
}

class _PrechargeScreenState extends State<PrechargeScreen> {
  String _input = '';
  final _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  bool _isInputValid() {
    final value = double.tryParse(_input);
    return value != null && value >= 1;
  }

  Color _getAmountTextColor() {
    if (_input.isEmpty) return Colors.black;
    return _isInputValid() ? Colors.green : Colors.red;
  }

  void _handleNumberInput(String value) {
    setState(() {
      if (value == '<') {
        _input = _input.isNotEmpty ? _input.substring(0, _input.length - 1) : '';
      } else if (value == '.' && !_input.contains('.')) {
        _input += '.';
      } else if (value != '.') {
        if (_input.contains('.')) {
          final decimalDigits = _input.split('.')[1];
          if (decimalDigits.length < 2) _input += value;
        } else {
          _input += value;
        }
      }
      _textController.text = _input;
    });
  }

  void _submitPrecharge() {
    if (_input.isEmpty) return;
    if (!_isInputValid()) return;

    if (widget.rechargeType == RechargeType.precharge) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder:
              (_) => PaymentRenderScreen.precharge(
                amount: _input,
                purchaseTicketId: widget.id,
              ),
        ),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder:
              (_) => PaymentRenderScreen.recharge(amount: _input, tokenId: widget.id),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Precargar')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                Text(
                  'Saldo a precargar:',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _buildAmountInput(),
                const SizedBox(height: 16),
                _buildNumberPad(),
                const SizedBox(height: 16),
                _buildSubmitButton(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAmountInput() {
    return IntrinsicHeight(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '\$',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: _getAmountTextColor(),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: TextField(
                  controller: _textController,
                  readOnly: true,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: '0.00',
                    hintStyle: TextStyle(
                      color: Colors.grey,
                      fontSize: 70,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: TextStyle(
                    fontSize: 70,
                    fontWeight: FontWeight.bold,
                    color: _getAmountTextColor(),
                  ),
                ),
              ),
            ],
          ),
          if (_input.isNotEmpty && !_isInputValid())
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                'El monto mínimo es de \$1.00',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNumberPad() {
    return GridView.count(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      crossAxisCount: 3,
      childAspectRatio: 1.2,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      padding: const EdgeInsets.only(bottom: 8),
      children: _buildNumberButtons(),
    );
  }

  List<Widget> _buildNumberButtons() {
    const buttonLabels = [
      '1',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
      '.',
      '0',
      'backspace',
    ];

    return buttonLabels.map((label) {
      if (label == 'backspace') {
        return ElevatedButton(
          onPressed: () => _handleNumberInput('<'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[300],
            foregroundColor: Colors.black87,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.all(16),
          ),
          child: const Icon(Icons.backspace, size: 28),
        );
      } else {
        return ElevatedButton(
          onPressed: () => _handleNumberInput(label),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black87,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.all(16),
            elevation: 2,
            shadowColor: const Color(0x809E9E9E),
          ),
          child: Text(
            label,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
          ),
        );
      }
    }).toList();
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _isInputValid() ? _submitPrecharge : null,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor:
            _isInputValid() ? Theme.of(context).primaryColor : Colors.grey[400],
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      child: Text(
        'Ir a pagar',
        style: TextStyle(color: _isInputValid() ? Colors.white : Colors.grey[700]),
      ),
    );
  }
}
