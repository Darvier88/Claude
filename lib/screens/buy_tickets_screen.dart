import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/repository/api_repository.dart';
import 'package:token_app/screens/buy_number_tickets_screen.dart';
import 'package:token_app/screens/link_document_screen.dart';
import 'package:token_app/screens/payment_screens/payment_render.dart';
import 'package:token_app/screens/payment_screens/payment_confirmation.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/button_widget.dart';

class BuyTicketsScreen extends StatefulWidget {
  final String attenderId;
  final Event event;
  final List<Ticket> tickets;
  const BuyTicketsScreen({
    super.key,
    required this.attenderId,
    required this.event,
    required this.tickets,
  });

  static Route<void> route(String attenderId, Event event, List<Ticket> tickets) {
    return MaterialPageRoute<void>(
      builder:
          (_) => BuyTicketsScreen(attenderId: attenderId, event: event, tickets: tickets),
    );
  }

  @override
  State<BuyTicketsScreen> createState() => _BuyTicketsScreenState();
}

class _BuyTicketsScreenState extends State<BuyTicketsScreen> {
  late Map<Ticket, int> toBuyTickets;
  late List<Ticket> visibleTickets;
  final Duration countdownDuration = const Duration(minutes: 10);
  bool _isLoading = false;
  String? _errorMessage;
  final TextEditingController _observationController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Filter tickets to show only those with hidden = false
    visibleTickets = widget.tickets.where((ticket) => !ticket.hidden).toList();

    // Initialize ticket quantities, setting fixed quantity for tickets where min == max
    toBuyTickets = {};
    for (var ticket in visibleTickets) {
      if (ticket.minimumToBuy == ticket.maxToBuy) {
        // Fixed quantity ticket - set to the required amount
        toBuyTickets[ticket] = ticket.minimumToBuy;
      } else {
        // Variable quantity ticket - start at 0
        toBuyTickets[ticket] = 0;
      }
    }
  }

  @override
  void dispose() {
    _observationController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _incrementTicket(int index) {
    final ticket = visibleTickets[index];
    // Don't allow changes for fixed quantity tickets
    if (ticket.minimumToBuy == ticket.maxToBuy) return;

    setState(() {
      if (toBuyTickets[ticket]! < ticket.maxToBuy) {
        toBuyTickets.update(ticket, (value) => value + 1);
      }
    });
  }

  void _decrementTicket(int index) {
    final ticket = visibleTickets[index];
    // Don't allow changes for fixed quantity tickets
    if (ticket.minimumToBuy == ticket.maxToBuy) return;

    setState(() {
      if (toBuyTickets[ticket]! > 0) {
        toBuyTickets.update(ticket, (value) => value - 1);
      }
    });
  }

  double _calculateTotalCost() {
    double total = 0;
    for (var ticket in visibleTickets) {
      total += ticket.price * toBuyTickets[ticket]!;
    }
    return total;
  }

  bool _validateMinimumTickets() {
    for (var ticket in visibleTickets) {
      final selectedQuantity = toBuyTickets[ticket]!;
      if (selectedQuantity > 0 && selectedQuantity < ticket.minimumToBuy) {
        return false;
      }
    }
    return true;
  }

  String? _getMinimumTicketsErrorMessage() {
    for (var ticket in visibleTickets) {
      final selectedQuantity = toBuyTickets[ticket]!;
      if (selectedQuantity > 0 && selectedQuantity < ticket.minimumToBuy) {
        return 'Para ${ticket.name} debes comprar mínimo ${ticket.minimumToBuy} tickets';
      }
    }
    return null;
  }

  String _getButtonText() {
    if (visibleTickets.isNotEmpty && visibleTickets.first.isNumbered) {
      return 'ESCOGER ASIENTOS';
    } else {
      if (visibleTickets.isNotEmpty && visibleTickets.first.price > 0) {
        return 'PAGAR';
      } else {
        return 'CONFIRMAR ASISTENTES';
      }
    }
  }

  String? _validateObservation(String? value) {
    if (widget.event.observationObligatory && (value == null || value.trim().isEmpty)) {
      return 'La observación es obligatoria para este evento';
    }
    return null;
  }

  String? _validateCode(String? value) {
    if (widget.event.code != null && (value == null || value.trim().isEmpty)) {
      return 'El código es obligatorio para este evento';
    }
    return null;
  }

  void _clearErrorMessage() {
    if (_errorMessage != null) {
      setState(() {
        _errorMessage = null;
      });
    }
  }

  Future<void> _checkIdDocumentAndProceed() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    if (widget.event.observationObligatory || widget.event.code != null) {
      if (!_formKey.currentState!.validate()) {
        setState(() {
          _isLoading = false;
        });
        return;
      }
    }

    if (!_validateMinimumTickets()) {
      setState(() {
        _errorMessage = _getMinimumTicketsErrorMessage();
        _isLoading = false;
      });
      return;
    }

    try {
      if (widget.event.code != null) {
        final code = _codeController.text.trim();
        final apiRepository = context.read<ApiRepository>();
        await apiRepository.validateEventCode(widget.event.id, code);
      }

      if (!mounted) return;
      final apiRepository = context.read<ApiRepository>();
      final userProfile = await apiRepository.getCurrentUserProfile();

      if (userProfile.idDocument == null || userProfile.idDocument!.isEmpty) {
        if (mounted) {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder:
                  (context) => LinkDocumentScreen(
                    attender: userProfile,
                    onDocumentLinked: () {
                      _proceedWithPayment();
                    },
                  ),
            ),
          );

          if (result != true) {
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }
          }
        }
      } else {
        _proceedWithPayment();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  void _proceedWithPayment() async {
    final observation = _observationController.text.trim();

    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });

    try {
      if (mounted) {
        if (_calculateTotalCost() > 0) {
          if (visibleTickets.isNotEmpty && !visibleTickets.first.isNumbered) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (_) => PaymentRenderScreen.ticketPurchase(
                      amount: _calculateTotalCost().toStringAsFixed(2),
                      toBuyTickets: toBuyTickets,
                      observation: observation.isNotEmpty ? observation : null,
                    ),
              ),
            );
          } else {
            Navigator.of(context).push(
              BuyNumberTicketsScreen.route(widget.event, toBuyTickets, countdownDuration),
            );
          }
        } else {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('Confirmar Asistentes', style: StyleConstants.midBoldBlackTS),
                content: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '¿Estás seguro de que deseas confirmar ',
                        style: StyleConstants.extraXsRegularTS,
                      ),
                      TextSpan(
                        text:
                            '${toBuyTickets.values.reduce((a, b) => a + b)} asistente(s)',
                        style: StyleConstants.extraSmallBoldTS,
                      ),
                      TextSpan(
                        text: ' al evento?',
                        style: StyleConstants.extraXsRegularTS,
                      ),
                    ],
                  ),
                ),
                actions: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('No'),
                  ),
                  TextButton(
                    onPressed: () async {
                      Navigator.of(context).pop(); // Close dialog first
                      final result = await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder:
                              (context) => PaymentConfirmationScreen.ticketPurchase(
                                toBuyTickets: toBuyTickets,
                                observation: observation.isNotEmpty ? observation : null,
                              ),
                        ),
                      );

                      if (result is String && mounted) {
                        setState(() {
                          _errorMessage = result;
                        });
                      }
                    },
                    child: const Text('Sí'),
                  ),
                ],
              );
            },
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
        final shouldPop = showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Cancelar orden', style: StyleConstants.midBoldBlackTS),
              content: Text(
                '¿Estás seguro de que deseas cancelar la orden?',
                style: StyleConstants.extraXsRegularTS,
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('No'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Sí'),
                ),
              ],
            );
          },
        );
        shouldPop.then((value) {
          if (value == true) {
            if (context.mounted) {
              Navigator.of(context).pop();
            }
          }
        });
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Comprar boletos'), centerTitle: true),
        body: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        TweenAnimationBuilder<Duration>(
                          duration: countdownDuration,
                          tween: Tween(begin: countdownDuration, end: Duration.zero),
                          onEnd: () {},
                          builder: (BuildContext context, Duration value, Widget? child) {
                            final minutes = value.inMinutes;
                            final seconds = value.inSeconds % 60;
                            return Text(
                              '$minutes:${seconds.toString().padLeft(2, '0')} restantes',
                              style: StyleConstants.midBoldTS,
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.event.name,
                          style: StyleConstants.largeTS,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text("Localidades", style: StyleConstants.midBoldTS),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 200,
                    child:
                        visibleTickets.isEmpty
                            ? Center(
                              child: Text(
                                'No hay tickets disponibles para este evento',
                                style: StyleConstants.extraXsRegularTS,
                                textAlign: TextAlign.center,
                              ),
                            )
                            : ListView.builder(
                              itemCount: visibleTickets.length,
                              itemBuilder: (context, index) {
                                final ticket = visibleTickets[index];
                                final currentQuantity = toBuyTickets[ticket]!;
                                final isFixedQuantity =
                                    ticket.minimumToBuy == ticket.maxToBuy;
                                final isAtMaxLimit = currentQuantity >= ticket.maxToBuy;
                                final hasMinimumRequirement = ticket.minimumToBuy > 1;
                                final needsMoreForMinimum =
                                    currentQuantity > 0 &&
                                    currentQuantity < ticket.minimumToBuy;

                                return Card(
                                  margin: const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    ticket.name,
                                                    style:
                                                        StyleConstants.extraXsRegularTS,
                                                  ),
                                                  Text(
                                                    '\$${ticket.price.toStringAsFixed(2)}',
                                                    style:
                                                        StyleConstants.extraSmallBoldTS,
                                                  ),
                                                  if (isFixedQuantity) ...[
                                                    Text(
                                                      'Cantidad fija: ${ticket.minimumToBuy}',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: Colors.blue[600],
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ] else ...[
                                                    if (hasMinimumRequirement) ...[
                                                      Text(
                                                        'Mínimo: ${ticket.minimumToBuy}',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          color:
                                                              needsMoreForMinimum
                                                                  ? Colors.orange
                                                                  : Colors.grey[600],
                                                          fontWeight:
                                                              needsMoreForMinimum
                                                                  ? FontWeight.bold
                                                                  : FontWeight.normal,
                                                        ),
                                                      ),
                                                    ],
                                                    Text(
                                                      'Máximo: ${ticket.maxToBuy}',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color:
                                                            isAtMaxLimit
                                                                ? Colors.red
                                                                : Colors.grey[600],
                                                        fontWeight:
                                                            isAtMaxLimit
                                                                ? FontWeight.bold
                                                                : FontWeight.normal,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                            if (isFixedQuantity) ...[
                                              // Show fixed quantity without controls
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 16,
                                                  vertical: 8,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.blue[100],
                                                  borderRadius: BorderRadius.circular(8),
                                                  border: Border.all(color: Colors.blue),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons.lock,
                                                      color: Colors.blue[700],
                                                      size: 16,
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      currentQuantity.toString(),
                                                      style: StyleConstants.smallRegularTS
                                                          .copyWith(
                                                            fontWeight: FontWeight.bold,
                                                            color: Colors.blue[700],
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ] else ...[
                                              // Show variable quantity with controls
                                              Row(
                                                children: [
                                                  IconButton(
                                                    onPressed:
                                                        currentQuantity > 0
                                                            ? () =>
                                                                _decrementTicket(index)
                                                            : null,
                                                    icon: const Icon(Icons.remove),
                                                  ),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color:
                                                          needsMoreForMinimum
                                                              ? Colors.orange[100]
                                                              : isAtMaxLimit
                                                              ? Colors.red[100]
                                                              : Colors.grey[100],
                                                      borderRadius: BorderRadius.circular(
                                                        4,
                                                      ),
                                                      border: Border.all(
                                                        color:
                                                            needsMoreForMinimum
                                                                ? Colors.orange
                                                                : isAtMaxLimit
                                                                ? Colors.red
                                                                : Colors.grey,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      currentQuantity.toString(),
                                                      style: StyleConstants.smallRegularTS
                                                          .copyWith(
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                    ),
                                                  ),
                                                  IconButton(
                                                    onPressed:
                                                        !isAtMaxLimit
                                                            ? () =>
                                                                _incrementTicket(index)
                                                            : null,
                                                    icon: const Icon(Icons.add),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ],
                                        ),
                                        if (!isFixedQuantity && needsMoreForMinimum) ...[
                                          const SizedBox(height: 8),
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.orange[50],
                                              borderRadius: BorderRadius.circular(4),
                                              border: Border.all(
                                                color: Colors.orange[300]!,
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.warning,
                                                  color: Colors.orange[700],
                                                  size: 16,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    'Necesitas ${ticket.minimumToBuy - currentQuantity} más para cumplir el mínimo',
                                                    style: TextStyle(
                                                      color: Colors.orange[700],
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                  ),
                  const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.event.observationObligatory
                            ? 'Observación (Obligatoria)'
                            : 'Observación (Opcional)',
                        style: StyleConstants.midBoldTS,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _observationController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Ingresa cualquier observación o comentario...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        validator: _validateObservation,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                  // Show code field if required for this event
                  if (widget.event.code != null) ...[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Código de Acceso (Obligatorio)',
                          style: StyleConstants.midBoldTS,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _codeController,
                          onChanged: (_) => _clearErrorMessage(),
                          decoration: InputDecoration(
                            hintText: 'Ingresa el código de acceso del evento...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: Colors.grey[50],
                          ),
                          validator: _validateCode,
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ],
                  if (_errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        border: Border.all(color: Colors.red[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: Colors.red[700], size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: TextStyle(color: Colors.red[700], fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  Text(
                    'Total: \$${_calculateTotalCost().toStringAsFixed(2)}',
                    style: StyleConstants.midBoldTS,
                  ),
                  const SizedBox(height: 8),
                  ButtonWidget(
                    onPressed:
                        (_isLoading ||
                                visibleTickets.isEmpty ||
                                !toBuyTickets.values.any((quantity) => quantity > 0))
                            ? null
                            : () {
                              _checkIdDocumentAndProceed();
                            },
                    text: _isLoading ? 'PROCESANDO...' : _getButtonText(),
                  ),
                  const SizedBox(height: 8),
                  ButtonWidget(
                    onPressed:
                        _isLoading
                            ? null
                            : () {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: Text(
                                      'Cancelar orden',
                                      style: StyleConstants.midBoldBlackTS,
                                    ),
                                    content: Text(
                                      '¿Estás seguro de que deseas cancelar la orden?',
                                      style: StyleConstants.extraXsRegularTS,
                                    ),
                                    actions: <Widget>[
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                        },
                                        child: const Text('No'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                          Navigator.pop(context);
                                        },
                                        child: const Text('Sí'),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                    text: "SALIR",
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
