import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../theme/app_theme.dart';
import '../viewmodels/destination_viewmodel.dart';
import 'destination_details_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DestinationViewModel _viewModel = DestinationViewModel.shared;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel.loadDestinations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

  void _openDestination(Destination destination) {
    _viewModel.selectDestination(destination);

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
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        final searchResults = _viewModel.destinations;
        final recent = _viewModel.recentDestinations;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTopHeader(),
                const SizedBox(height: 28),

                const Text(
                  'Where are you going?',
                  style: TextStyle(
                    fontSize: 28,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Find classrooms, offices, and facilities around campus.',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 20),
                _buildSearchBar(),

                if (_viewModel.searchQuery.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  const Text(
                    'Search Results',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (searchResults.isEmpty)
                    _buildEmptyState()
                  else
                    ...searchResults.take(8).map(_buildLocationCard),
                ] else ...[
                  if (recent.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    _buildSectionTitle(
                      'Recent Locations',
                      Icons.history_rounded,
                    ),
                    const SizedBox(height: 12),
                    ...recent.map(_buildLocationCard),
                  ],

                  const SizedBox(height: 28),
                  _buildSectionTitle(
                    'Popular Locations',
                    Icons.star_outline_rounded,
                  ),
                  const SizedBox(height: 12),
                  ..._viewModel.allDestinations
                      .take(6)
                      .map(_buildLocationCard),

                  const SizedBox(height: 18),
                  _buildTipCard(),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopHeader() {
    return Row(
      children: [
        Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: AppColors.lightGreen,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.location_on_rounded,
            color: AppColors.primaryGreen,
            size: 28,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CampusGuide',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkGreen,
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Your campus, easier to explore.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Profile',
          style: IconButton.styleFrom(
            backgroundColor: AppColors.paleGreen,
          ),
          icon: const Icon(
            Icons.person_outline_rounded,
            color: AppColors.darkGreen,
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ProfileScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primaryGreen, size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: _viewModel.searchDestinations,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search a campus location...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _viewModel.searchQuery.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  _searchController.clear();
                  _viewModel.clearSearch();
                },
              )
            : null,
      ),
    );
  }

  Widget _buildLocationCard(Destination destination) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openDestination(destination),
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
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Card(
      color: AppColors.paleGreen,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: const [
            Icon(
              Icons.search_off_rounded,
              color: AppColors.primaryGreen,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'No locations matched your search.',
                style: TextStyle(color: AppColors.textDark),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.paleGreen,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightGreen),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            color: AppColors.primaryGreen,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Tip: Save places you often visit so you can find them quickly later.',
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
