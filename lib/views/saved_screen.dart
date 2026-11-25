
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
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Screen heading
              const Text(
                'Saved Locations',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF202A24),
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Keep your favorite campus places '
                'within easy reach.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 24),

              // Saved locations heading and count
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Your Bookmarks',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF202A24),
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F3E9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${savedDestinations.length} saved',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF176B3A),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Saved locations list
              Expanded(
                child: savedDestinations.isEmpty
                    ? _buildEmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: savedDestinations.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final destination =
                              savedDestinations[index];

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
            Container(
              height: 100,
              width: 100,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F3E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.bookmark_border_rounded,
                size: 48,
                color: Color(0xFF21834A),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'No Saved Locations Yet',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF202A24),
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
                height: 1.5,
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
      margin: EdgeInsets.zero,
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(
          color: Color(0xFFE9EEEA),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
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
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          child: Row(
            children: [
              // Category icon
              Container(
                height: 54,
                width: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F3E9),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  _getCategoryIcon(destination.category),
                  color: const Color(0xFF176B3A),
                  size: 27,
                ),
              ),

              const SizedBox(width: 14),

              // Destination information
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF202A24),
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      '${destination.building} • ${destination.floor}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      destination.category,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF21834A),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Remove bookmark
              IconButton(
                tooltip: 'Remove from saved locations',
                onPressed: () {
                  viewModel.toggleSaved(destination.id);
                },
                icon: const Icon(
                  Icons.bookmark_rounded,
                  color: Color(0xFF21834A),
                ),
              ),
            ],
          ),
        ),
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
