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
      case 'Laboratories':
        return Icons.computer_outlined;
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
        builder: (context) => DestinationDetailsScreen(destination: destination),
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

        if (viewModel.isLoadingSaved) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primaryGreen),
          );
        }

        if (savedDestinations.isEmpty) return _buildEmptyState();

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
            children: [
              const Text(
                'Saved Locations',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Your favorite campus places, all in one place.',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 18),
              ...savedDestinations.map(
                (destination) => _buildSavedCard(context, destination, viewModel),
              ),
            ],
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
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080B3D2E),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openDestination(context, destination),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.paleGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getCategoryIcon(destination.category),
                  color: AppColors.primaryGreen,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      destination.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${destination.building} · ${destination.floor}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10.5,
                      ),
                    ),
                    const SizedBox(height: 5),
                    _categoryBadge(destination.category),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Saved location options',
                icon: const Icon(
                  Icons.more_vert,
                  color: AppColors.darkGreen,
                  size: 20,
                ),
                onSelected: (value) async {
                  if (value == 'remove') {
                    await viewModel.toggleSaved(destination.id);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem<String>(
                    value: 'remove',
                    child: Row(
                      children: [
                        Icon(Icons.bookmark_remove_outlined, size: 19),
                        SizedBox(width: 9),
                        Text('Remove from saved'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _categoryBadge(String category) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.lightGreen.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        category,
        style: const TextStyle(
          color: AppColors.darkGreen,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 30, 28, 70),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 82,
                width: 82,
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: const Icon(
                  Icons.bookmark_border_rounded,
                  size: 40,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'No saved locations yet',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 7),
              const Text(
                'Open a location and tap the bookmark icon to save it.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, height: 1.45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
