import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../theme/app_theme.dart';
import '../viewmodels/destination_viewmodel.dart';
import 'destination_details_screen.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Classrooms':
        return Icons.school_outlined;
      case 'Offices':
        return Icons.business_outlined;
      case 'Facilities':
        return Icons.location_city_outlined;
      default:
        return Icons.location_on_outlined;
    }
  }

  void _openDestination(BuildContext context, Destination destination) {
    DestinationViewModel.shared.selectDestination(destination);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            DestinationDetailsScreen(destination: destination),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = DestinationViewModel.shared;

    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, child) {
        final savedDestinations = viewModel.savedDestinations;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: viewModel.isLoadingSaved
                ? const Center(child: CircularProgressIndicator())
                : savedDestinations.isEmpty
                    ? _buildEmptyState()
                    : ListView(
                        padding: const EdgeInsets.only(bottom: 24),
                        children: [
                          const Text(
                            'Saved Locations',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Your favorite campus places, all in one place.',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 20),
                          ...savedDestinations.map(
                            (destination) => _buildSavedCard(
                              context,
                              destination,
                              viewModel,
                            ),
                          ),
                        ],
                      ),
          ),
        );
      },
    );
  }

  Widget _buildSavedCard(
    BuildContext context,
    Destination destination,
    DestinationViewModel viewModel,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openDestination(context, destination),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  height: 44,
                  width: 44,
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    _getCategoryIcon(destination.category),
                    color: AppColors.primaryGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        destination.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${destination.building} • ${destination.floor}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove from saved locations',
                  onPressed: () async {
                    await viewModel.toggleSaved(destination.id);
                  },
                  icon: const Icon(
                    Icons.bookmark_rounded,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 90, left: 10, right: 10),
        child: Column(
          children: [
            Container(
              height: 76,
              width: 76,
              decoration: BoxDecoration(
                color: AppColors.lightGreen,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.bookmark_border_rounded,
                size: 38,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'No saved locations yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Open a location and tap the bookmark icon to save it.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textMuted,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
