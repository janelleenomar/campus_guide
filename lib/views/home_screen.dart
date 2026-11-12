
import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../viewmodels/destination_viewmodel.dart';
import 'destination_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DestinationViewModel _viewModel =
      DestinationViewModel.shared;

  final TextEditingController _searchController =
      TextEditingController();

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
        return Icons.computer_rounded;
      case 'Offices':
        return Icons.business_rounded;
      case 'Facilities':
        return Icons.local_library_rounded;
      default:
        return Icons.place_rounded;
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
        final destinations = _viewModel.destinations;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Campus Banner
              _buildCampusBanner(),

              const SizedBox(height: 22),

              // Search Bar
              _buildSearchBar(),

              const SizedBox(height: 30),

              // Popular Locations Header
              Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: Color(0xFF21834A),
                    size: 27,
                  ),
                  const SizedBox(width: 9),
                  const Text(
                    'Popular Locations',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF202A24),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // Location Cards
              if (destinations.isEmpty)
                _buildEmptyState()
              else
                ...destinations.map(
                  (destination) =>
                      _buildLocationCard(destination),
                ),

              const SizedBox(height: 14),

              // Helpful Tip
              _buildTipCard(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCampusBanner() {
    return Container(
      height: 225,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: const Color(0xFF176B3A),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Optional campus photo.
          // If the image is unavailable, the green background is used.
          Image.asset(
            'assets/images/campus_banner.jpg',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF145C35),
                      Color(0xFF3B9B61),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Align(
                  alignment: Alignment.centerRight,
                  child: Icon(
                    Icons.account_balance_rounded,
                    size: 145,
                    color: Colors.white24,
                  ),
                ),
              );
            },
          ),

          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.68),
                  Colors.black.withOpacity(0.10),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Find Your Way\nAround Campus',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    height: 1.15,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Discover buildings, offices,\nand facilities with ease.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Explore Campus',
                        style: TextStyle(
                          color: Color(0xFF176B3A),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 7),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: Color(0xFF176B3A),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        _viewModel.searchDestinations(value);
      },
      decoration: InputDecoration(
        hintText: 'Search for a location...',
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: Color(0xFF176B3A),
          size: 27,
        ),
        suffixIcon: _viewModel.searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  _searchController.clear();
                  _viewModel.clearSearch();
                },
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(
            color: Color(0xFFE0E5E1),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(
            color: Color(0xFFE0E5E1),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(
            color: Color(0xFF21834A),
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildLocationCard(Destination destination) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: const Color(0xFFE9EEEA),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: () => _openDestination(destination),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
          child: Row(
            children: [
              // Category Icon
              Container(
                height: 58,
                width: 58,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F3E9),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getCategoryIcon(destination.category),
                  color: const Color(0xFF176B3A),
                  size: 29,
                ),
              ),

              const SizedBox(width: 14),

              // Destination Information
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF202A24),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${destination.building} • ${destination.floor}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Arrow
              Container(
                height: 38,
                width: 38,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F3E9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF176B3A),
                  size: 25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F7F3),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 42,
            color: Colors.grey,
          ),
          SizedBox(height: 10),
          Text(
            'No locations found',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Try searching for another location.',
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE5F2E4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.lightbulb_rounded,
            color: Color(0xFF21834A),
            size: 34,
          ),
          SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tip',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF176B3A),
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Use the map to find the nearest building.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF405447),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
