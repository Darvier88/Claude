import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:token_app/bloc/ticket_all/ticket_all_bloc.dart';
import 'package:token_app/bloc/ticket_all/ticket_all_event.dart';
import 'package:token_app/bloc/ticket_all/ticket_all_state.dart';
import 'package:token_app/constants/api_constant.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/repository/secure_storage_repository.dart';
import 'package:token_app/screens/attender_login_screen.dart';
import 'package:token_app/screens/buy_tickets_screen.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/button_widget.dart';

class EventTicketsScreen extends StatefulWidget {
  final Event event;
  const EventTicketsScreen({super.key, required this.event});

  static Route<void> route(Event event) {
    return MaterialPageRoute<void>(builder: (_) => EventTicketsScreen(event: event));
  }

  @override
  State<EventTicketsScreen> createState() => _EventTicketsScreenState();
}

class _EventTicketsScreenState extends State<EventTicketsScreen> {
  @override
  void initState() {
    BlocProvider.of<TicketAllBloc>(context).add(LoadTicketsByEvent(widget.event.id));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Detalles del Evento')),
      body: BlocConsumer<TicketAllBloc, TicketAllState>(
        listener: (context, state) {
          if (state is Error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          if (state is Loading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is Loaded) {
            return SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Center(
                      child: Image.network(
                        "https://${ApiUrl.baseUrl}/${ApiUrl.getImageByEventEndpoint}?id=${widget.event.id}&type=banner",
                        fit: BoxFit.fitWidth,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 20.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(widget.event.name, style: StyleConstants.largeTS),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 20.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        widget.event.description,
                        style: StyleConstants.extraXsRegularTS,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 0.0, horizontal: 20.0),
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.calendar_today),
                          title: Text(
                            DateFormat(
                              "dd 'de' MMMM 'de' yyyy",
                              'es',
                            ).format(widget.event.startDate.toLocal()),
                            style: StyleConstants.extraSmallBoldTS,
                          ),
                        ),
                        ListTile(
                          leading: Icon(Icons.access_time),
                          title: Text(
                            "Hora de inicio: ${DateFormat("HH:mm", 'es').format(widget.event.startDate)}",
                            style: StyleConstants.extraSmallBoldTS,
                          ),
                        ),
                        ListTile(
                          leading: Icon(Icons.access_time),
                          title: Text(
                            "Hora de fin: ${DateFormat("HH:mm", 'es').format(widget.event.endDate)}",
                            style: StyleConstants.extraSmallBoldTS,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(thickness: 2),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 20.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text("Localidades", style: StyleConstants.midBoldTS),
                    ),
                  ),
                  Builder(
                    builder: (context) {
                      final visibleTickets =
                          state.tickets.where((ticket) => !ticket.hidden).toList();

                      if (visibleTickets.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Center(
                            child: Text(
                              'No hay tickets disponibles para este evento',
                              style: StyleConstants.extraXsRegularTS,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: visibleTickets.length,
                        itemBuilder: (context, index) {
                          final sortedTickets =
                              visibleTickets..sort((a, b) => a.price.compareTo(b.price));
                          final ticket = sortedTickets[index];
                          return CustomExpandableTile(
                            title: ticket.name,
                            price:
                                (ticket.price == 0)
                                    ? "Gratis"
                                    : "\$ ${ticket.price.toStringAsFixed(2)}",
                            details: ticket.isNumbered ? "Numerado" : "No numerado",
                            quantity: ticket.maxQuantity - ticket.soldQuantity,
                          );
                        },
                      );
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 32.0),
                    child: ButtonWidget(
                      text: "Adquirir Entradas",
                      onPressed: () async {
                        final visibleTickets =
                            state.tickets.where((ticket) => !ticket.hidden).toList();
                        if (visibleTickets.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'No hay tickets disponibles para este evento',
                              ),
                              backgroundColor: Colors.orange,
                            ),
                          );
                          return;
                        }

                        try {
                          final String? userId =
                              await SecureStorageRepository().getUserId();
                          if (userId == null) {
                            throw Exception("Usuario no autenticado");
                          }
                          if (context.mounted) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => BuyTicketsScreen(
                                      event: widget.event,
                                      tickets: visibleTickets,
                                      attenderId: userId,
                                    ),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AttenderLoginScreen(),
                              ),
                            );
                          }
                        }
                      },
                    ),
                  ),
                ],
              ),
            );
          } else {
            return const Center(child: Text("Error"));
          }
        },
      ),
      // ),
    );
  }
}

class CustomExpandableTile extends StatelessWidget {
  final String title;
  final String price;
  final String details;
  final int quantity;

  const CustomExpandableTile({
    super.key,
    required this.title,
    required this.price,
    required this.details,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: ExpansionTile(
        shape: const Border(),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: StyleConstants.smallBoldTS),
            Text(price, style: StyleConstants.midBoldTS),
          ],
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16.0, left: 16.0, right: 16.0),
              child: Text(
                details,
                style: StyleConstants.extraMidRegularTS.copyWith(color: Colors.grey[700]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
