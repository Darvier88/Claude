import 'package:flutter/material.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/screens/category_event.dart';

class ExploreScreen extends StatelessWidget {
  final List<Event> events;

  ExploreScreen({super.key, required this.events});

  final List<Map<String, dynamic>> categories = [
    {
      'name': 'Conciertos',
      'icon': Icons.music_note,
      'key': 'concert',
      'color': Colors.purple,
    },
    {
      'name': 'Deportes',
      'icon': Icons.sports_soccer,
      'key': 'sport',
      'color': Colors.green,
    },
    {
      'name': 'Familiar',
      'icon': Icons.family_restroom,
      'key': 'family',
      'color': Colors.blue,
    },
    {
      'name': 'Fiestas',
      'icon': Icons.nightlife,
      'key': 'party',
      'color': Colors.red,
    },
    {
      'name': 'Cine',
      'icon': Icons.movie,
      'key': 'movies',
      'color': Colors.amber,
    },
    {
      'name': 'Talleres',
      'icon': Icons.school,
      'key': 'workshop',
      'color': Colors.teal,
    },
  ];

  List<Event> _filterEventsByCategory(String categoryKey) {
    return events.where((event) => event.category == categoryKey).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.0,
          children: categories.map((category) {
            final filteredEvents = _filterEventsByCategory(category['key']);
            final eventCount = _filterEventsByCategory(category['key']).length;

            return CategoryCard(
              name: category['name'],
              icon: category['icon'],
              color: category['color'],
              eventCount: eventCount,
              onTap: eventCount > 0
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CategoryEventsScreen(
                            categoryName: category['name'],
                            events: filteredEvents,
                          ),
                        ),
                      );
                    }
                  : null,
            );
          }).toList(),
        ),
      ),
    );
  }
}

class CategoryCard extends StatelessWidget {
  final String name;
  final IconData icon;
  final Color color;
  final int eventCount;
  final VoidCallback? onTap;

  const CategoryCard({
    super.key,
    required this.name,
    required this.icon,
    required this.color,
    required this.onTap,
    required this.eventCount,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: Opacity(
                opacity: onTap != null ? 1.0 : 0.3,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 40,
                      color: color,
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (eventCount > 0)
            Positioned(
              right: 24,
              top: 24,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 24,
                  minHeight: 24,
                ),
                child: Center(
                  child: Text(
                    '$eventCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
