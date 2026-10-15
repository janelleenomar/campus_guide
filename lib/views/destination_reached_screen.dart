
import 'package:flutter/material.dart';

import '../models/destination.dart';

class DestinationReachedScreen extends StatelessWidget {
  final Destination destination;

  const DestinationReachedScreen({
    super.key,
    required this.destination,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Destination Reached'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle_outline,
              size: 100,
              color: Colors.green,
            ),
            const SizedBox(height: 24),
            const Text(
              'You have arrived!',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              destination.name,
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 8),
            const Text(
              'You have reached your destination.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.apartment),
                    title: const Text('Building'),
                    subtitle: Text(destination.building),
                  ),
                  ListTile(
                    leading: const Icon(Icons.layers_outlined),
                    title: const Text('Floor'),
                    subtitle: Text(destination.floor),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).popUntil(
                    (route) => route.isFirst,
                  );
                },
                child: const Text('Go Back Home'),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).popUntil(
                  (route) => route.isFirst,
                );
              },
              child: const Text('Search Another Location'),
            ),
          ],
        ),
      ),
    );
  }
}
