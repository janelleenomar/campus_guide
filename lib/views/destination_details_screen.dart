import 'package:flutter/material.dart';

import '../models/destination.dart';
import 'navigation_screen.dart';
import '../viewmodels/destination_viewmodel.dart';

class DestinationDetailsScreen extends StatelessWidget {
  final Destination destination;

  const DestinationDetailsScreen({super.key, required this.destination});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Destination Details'),
        actions: [
          AnimatedBuilder(
            animation: DestinationViewModel.shared,
            builder: (context, child) {
              final viewModel = DestinationViewModel.shared;
              final isSaved = viewModel.isSaved(destination.id);

              return IconButton(
                tooltip: isSaved ? 'Remove from Saved' : 'Save Destination',
                icon: Icon(
                  isSaved ? Icons.bookmark : Icons.bookmark_border,
                  color: isSaved ? Colors.green : null,
                ),
                onPressed: () {
                  viewModel.toggleSaved(destination.id);
                },
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.map_outlined, size: 64, color: Colors.green),
                  SizedBox(height: 8),
                  Text('Location Map Preview'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              destination.name,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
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
            const SizedBox(height: 16),
            const Text(
              'Description',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(destination.description),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          NavigationScreen(destination: destination),
                    ),
                  );
                },
                icon: const Icon(Icons.navigation),
                label: const Text('Start Navigation'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
