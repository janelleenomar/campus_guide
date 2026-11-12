
import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../viewmodels/destination_viewmodel.dart';
import 'destination_details_screen.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = DestinationViewModel.shared;

    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, child) {
        final savedDestinations = viewModel.savedDestinations;

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your Saved Locations',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Keep your frequently visited campus places '
                'within easy reach.',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Bookmarks',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${savedDestinations.length} saved',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Expanded(
                child: savedDestinations.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        itemCount: savedDestinations.length,
                        itemBuilder: (context, index) {
                          final destination = savedDestinations[index];

                          return _buildSavedCard(
                            context,
                            viewModel,
                            destination,
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bookmark_border_rounded,
              size: 72,
              color: Colors.green.shade300,
            ),
            const SizedBox(height: 16),
            const Text(
              'No Saved Locations Yet',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Explore campus locations and bookmark '
              'the places you want to find easily.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavedCard(
    BuildContext context,
    DestinationViewModel viewModel,
    Destination destination,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade50,
          child: Icon(
            _getCategoryIcon(destination.category),
            color: Colors.green.shade700,
          ),
        ),
        title: Text(
          destination.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${destination.building} • ${destination.floor}',
          ),
        ),
        trailing: IconButton(
          tooltip: 'Remove from saved locations',
          icon: const Icon(
            Icons.bookmark,
            color: Colors.green,
          ),
          onPressed: () {
            viewModel.toggleSaved(destination.id);
          },
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  DestinationDetailsScreen(destination: destination),
            ),
          );
        },
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Classrooms':
        return Icons.school_outlined;
      case 'Offices':
        return Icons.business_outlined;
      case 'Facilities':
        return Icons.apartment_outlined;
      default:
        return Icons.location_on_outlined;
    }
  }
}
