
import 'package:flutter/material.dart';

import '../viewmodels/destination_viewmodel.dart';
import 'destination_details_screen.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = DestinationViewModel.shared;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Locations'),
      ),
      body: AnimatedBuilder(
        animation: viewModel,
        builder: (context, child) {
          final savedDestinations = viewModel.savedDestinations;

          if (savedDestinations.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.bookmark_border,
                      size: 80,
                      color: Colors.green,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'No Saved Locations Yet',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Your bookmarked campus locations '
                      'will appear here.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: savedDestinations.length,
            itemBuilder: (context, index) {
              final destination = savedDestinations[index];

              return Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.bookmark,
                    color: Colors.green,
                  ),
                  title: Text(destination.name),
                  subtitle: Text(
                    '${destination.building} • ${destination.floor}',
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            DestinationDetailsScreen(
                          destination: destination,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
