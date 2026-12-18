import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../theme/app_theme.dart';
import '../viewmodels/destination_viewmodel.dart';
import '../widgets/campus_guide_brand_mark.dart';
import 'destination_details_screen.dart';
import 'locations_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DestinationViewModel _viewModel = DestinationViewModel.shared;
  final TextEditingController _searchController = TextEditingController();

  static const Color _green = Color(0xFF176B3A);
  static const Color _brightGreen = Color(0xFF21834A);
  static const Color _paleGreen = Color(0xFFE8F3E9);
  static const Color _border = Color(0xFFE5EBE6);
  static const Color _text = Color(0xFF202A24);
  static const Color _muted = Color(0xFF78827B);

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
    switch (category.toLowerCase()) {
      case 'classrooms':
        return Icons.school_outlined;
      case 'laboratories':
        return Icons.computer_outlined;
      case 'offices':
        return Icons.business_outlined;
      case 'facilities':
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
        builder: (context) => DestinationDetailsScreen(destination: destination),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AnimatedBuilder(
        animation: _viewModel,
        builder: (context, child) {
          final isSearching = _viewModel.searchQuery.isNotEmpty;
          final results = _viewModel.destinations;
          final popular = _viewModel.allDestinations.take(6).toList();
          final recent = _viewModel.recentDestinations;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 18),
                _buildWelcomeAndSearch(),
                const SizedBox(height: 25),
                if (isSearching) ...[
                  _buildSectionHeading('Search Results'),
                  const SizedBox(height: 12),
                  if (results.isEmpty)
                    _buildEmptySearchState()
                  else
                    ...results.take(10).map(
                      (destination) => _buildLocationCard(
                        destination,
                        showBookmark: true,
                      ),
                    ),
                ] else ...[
                  _buildSectionHeading(
                    'Popular Locations',
                    action: 'See All',
                    onAction: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LocationsScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 13),
                  ...popular.map(
                    (destination) => _buildLocationCard(
                      destination,
                      showBookmark: true,
                    ),
                  ),
                  if (recent.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    _buildRecentHeading(),
                    const SizedBox(height: 12),
                    ...recent.map(
                      (destination) => _buildLocationCard(
                        destination,
                        showBookmark: false,
                      ),
                    ),
                  ],
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const CampusGuideBrandMark(size: 38),
        const SizedBox(width: 9),
        const Expanded(
          child: Text(
            'CampusGuide',
            style: TextStyle(
              color: _green,
              fontSize: 21,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 9),
          child: Icon(Icons.notifications_none_rounded, color: _text),
        ),
        const SizedBox(width: 2),
        InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          },
          child: Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: _paleGreen,
              shape: BoxShape.circle,
            ),
            child: const Text(
              'D',
              style: TextStyle(
                color: _green,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeAndSearch() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 19, 18, 17),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF1FAF2), Color(0xFFE2F3E5)],
        ),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: const Color(0xFFDCEEDF)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            child: Icon(
              Icons.account_balance_outlined,
              size: 91,
              color: _brightGreen.withValues(alpha: 0.15),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Hi, Dane! 👋',
                style: TextStyle(
                  color: _text,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Find, locate, and navigate\nacross the campus.',
                style: TextStyle(
                  color: Color(0xFF59665D),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 19),
              _buildSearchBar(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: _viewModel.searchDestinations,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search for a location...',
        hintStyle: const TextStyle(color: _muted, fontSize: 14),
        prefixIcon: const Icon(Icons.search_rounded, color: _green, size: 23),
        suffixIcon: _viewModel.searchQuery.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close_rounded, color: _muted),
                onPressed: () {
                  _searchController.clear();
                  _viewModel.clearSearch();
                },
              )
            : null,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.96),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFD5E7D8)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFD5E7D8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _brightGreen, width: 1.4),
        ),
      ),
    );
  }

  Widget _buildSectionHeading(
    String title, {
    String? action,
    VoidCallback? onAction,
  }) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 23,
          decoration: BoxDecoration(
            color: _brightGreen,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: _text,
              fontSize: 19,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: _brightGreen,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              visualDensity: VisualDensity.compact,
            ),
            child: Row(
              children: [
                Text(action, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(width: 3),
                const Icon(Icons.arrow_forward_rounded, size: 17),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildRecentHeading() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: _paleGreen,
        borderRadius: BorderRadius.circular(13),
      ),
      child: const Row(
        children: [
          Icon(Icons.history_rounded, color: _green, size: 22),
          SizedBox(width: 9),
          Text(
            'Recently Visited',
            style: TextStyle(
              color: _text,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // This intentionally mirrors the location-card styling in LocationsScreen.
  Widget _buildLocationCard(
    Destination destination, {
    required bool showBookmark,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
          side: const BorderSide(color: _border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: () => _openDestination(destination),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: _paleGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getCategoryIcon(destination.category),
                    color: _green,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        destination.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _text,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${destination.building} • ${destination.floor}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: _muted),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F5F0),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          destination.category,
                          style: const TextStyle(
                            color: Color(0xFF38734B),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                if (showBookmark)
                  IconButton(
                    tooltip: _viewModel.isSaved(destination.id)
                        ? 'Remove bookmark'
                        : 'Save location',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _viewModel.toggleSaved(destination.id),
                    icon: Icon(
                      _viewModel.isSaved(destination.id)
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: _green,
                      size: 21,
                    ),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 9),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: _green,
                      size: 21,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptySearchState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _border),
      ),
      child: const Column(
        children: [
          Icon(Icons.search_off_rounded, color: _brightGreen, size: 30),
          SizedBox(height: 8),
          Text(
            'No locations found',
            style: TextStyle(fontWeight: FontWeight.w700, color: _text),
          ),
          SizedBox(height: 3),
          Text(
            'Try searching with a different name.',
            style: TextStyle(fontSize: 12, color: _muted),
          ),
        ],
      ),
    );
  }
}
