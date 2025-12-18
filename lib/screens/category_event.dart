import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:token_app/constants/api_constant.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/screens/event_tickets_screen.dart';
import 'package:token_app/styles/text/teststyle.dart';

class CategoryEventsScreen extends StatefulWidget {
  final String categoryName;
  final List<Event> events;

  const CategoryEventsScreen({
    super.key,
    required this.categoryName,
    required this.events,
  });

  @override
  State<CategoryEventsScreen> createState() => _CategoryEventsScreenState();
}

class _CategoryEventsScreenState extends State<CategoryEventsScreen> {
  String _formatEventDateRange(DateTime startDate, DateTime endDate) {
    if (startDate == endDate) {
      return DateFormat(
        "dd 'de' MMMM 'de' yyyy, hh:mm a",
        'es',
      ).format(startDate.toLocal());
    }
    return "${startDate.day} ${_getMonthName(startDate.month)} ${startDate.year} "
        "hasta el ${endDate.day} ${_getMonthName(endDate.month)} ${endDate.year}";
  }

  String _formatLocation(double latitude, double longitude) {
    return "Latitud: ${latitude.toStringAsFixed(4)}, Longitud: ${longitude.toStringAsFixed(4)}";
  }

  String _getMonthName(int month) {
    return DateFormat('MMMM', 'es').format(DateTime(2020, month));
  }

  @override
  Widget build(BuildContext context) {
    final sortedEvents = List.of(widget.events)
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    return Scaffold(
      appBar: AppBar(title: Text(widget.categoryName)),
      body: ListView.separated(
        padding: const EdgeInsets.all(8),
        itemCount: sortedEvents.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) => _buildEventCard(sortedEvents[index]),
      ),
    );
  }

  Widget _buildEventCard(Event event) {
    return SizedBox(
      height: 150,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              _buildEventImage(event),
              const SizedBox(width: 8),
              Expanded(child: _buildEventDetails(event)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEventImage(Event event) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Image.network(
        "https://${ApiUrl.baseUrl}/${ApiUrl.getImageByEventEndpoint}?id=${event.id}&type=square",
        width: 120,
        height: 150,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(Icons.error),
      ),
    );
  }

  Widget _buildEventDetails(Event event) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          event.name,
          style: StyleConstants.extraSmallBoldTS,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          _formatEventDateRange(event.startDate, event.endDate),
          style: StyleConstants.extraSmallRegularTS,
        ),
        const SizedBox(height: 4),
        Text(
          _formatLocation(event.latitude, event.longitude),
          style: StyleConstants.extraSmallRegularTS,
        ),
        const Spacer(),
        _buildDetailsButton(event),
      ],
    );
  }

  Widget _buildDetailsButton(Event event) {
    return Center(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(100, 30),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        onPressed: () => _navigateToEventTickets(context, event),
        child: const Text(
          "VER MÁS",
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  void _navigateToEventTickets(BuildContext context, Event event) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EventTicketsScreen(event: event)),
    );
  }
}
