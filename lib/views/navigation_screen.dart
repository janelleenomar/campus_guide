import 'package:flutter/material.dart';

import '../models/destination.dart';
import 'destination_reached_screen.dart';

class NavigationScreen extends StatelessWidget {
  final Destination destination;

  const NavigationScreen({super.key, required this.destination});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Navigation')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Destination: ${destination.name}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.route, size: 64, color: Colors.green),
                  SizedBox(height: 8),
                  Text('Campus Route Map Preview'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Current Location: Main Entrance (Sample)'),
            const SizedBox(height: 20),
            const Text(
              'Sample Directions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const ListTile(
              leading: CircleAvatar(child: Text('1')),
              title: Text('Go straight from the main entrance.'),
            ),
            const ListTile(
              leading: CircleAvatar(child: Text('2')),
              title: Text('Continue toward the main building.'),
            ),
            const ListTile(
              leading: CircleAvatar(child: Text('3')),
              title: Text('Follow the signs to your destination.'),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          DestinationReachedScreen(destination: destination),
                    ),
                  );
                },
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Arrived'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
