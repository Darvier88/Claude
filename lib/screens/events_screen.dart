import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:token_app/bloc/event_all/bloc.dart';
import 'package:token_app/constants/api_constant.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/screens/event_tickets_screen.dart';
import 'package:token_app/styles/text/teststyle.dart';

class EventsScreen extends StatefulWidget {
  final String? userId;
  final List<Event> events;
  const EventsScreen({super.key, this.userId, required this.events});

  static Route<void> route(String userId, List<Event> events) {
    return MaterialPageRoute<void>(
      builder: (_) => EventsScreen(userId: userId, events: events),
    );
  }

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  bool _areImagesReady = false;
  bool _didRunPrecache = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didRunPrecache) {
      _didRunPrecache = true;
      if (widget.events.isNotEmpty) {
        _precacheImages();
      } else {
        setState(() {
          _areImagesReady = true;
        });
      }
    }
  }

  @override
  void didUpdateWidget(EventsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.events != oldWidget.events) {
      setState(() {
        _areImagesReady = false;
      });
      if (widget.events.isNotEmpty) {
        _precacheImages();
      } else {
        setState(() {
          _areImagesReady = true;
        });
      }
    }
  }

  void _precacheImages() {
    final futures = widget.events.map((event) {
      final imageUrl =
          "https://${ApiUrl.baseUrl}/${ApiUrl.getImageByEventEndpoint}?id=${event.id}&type=banner";
      return precacheImage(
        NetworkImage(imageUrl),
        context,
        onError: (e, stack) {
          debugPrint("Error precaching image $imageUrl: $e");
        },
      );
    });

    Future.wait(futures).whenComplete(() {
      if (mounted) {
        setState(() {
          _areImagesReady = true;
        });
      }
    });
  }

  Future<void> _refreshEvents(BuildContext context) async {
    context.read<EventAllBloc>().add(LoadAllEvents());
  }

  String _formatEventDateRange(DateTime startDate, DateTime endDate) {
    return DateFormat("dd 'de' MMMM 'de' yyyy | hh:mm", 'es').format(startDate);
  }

  String _formatLocation(double latitude, double longitude) {
    return "Latitud: ${latitude.toStringAsFixed(4)}, Longitud: ${longitude.toStringAsFixed(4)}";
  }

  @override
  Widget build(BuildContext context) {
    if (!_areImagesReady) {
      return const Center(child: CircularProgressIndicator());
    }

    final sortedEvents = List.of(widget.events)
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    return RefreshIndicator(
      onRefresh: () => _refreshEvents(context),
      child: ListView.separated(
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
