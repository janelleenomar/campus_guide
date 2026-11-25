
import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../viewmodels/destination_viewmodel.dart';
import 'destination_details_screen.dart';

class LocationsScreen extends StatefulWidget {
  const LocationsScreen({super.key});

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}

class _LocationsScreenState extends State<LocationsScreen> {
  final DestinationViewModel _viewModel =
      DestinationViewModel.shared;

  final TextEditingController _searchController =
      TextEditingController();

  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Classrooms',
    'Offices',
    'Facilities',
  ];

  @override
  void initState() {
    super.initState();

    _viewModel.loadDestinations();
    _viewModel.addListener(_syncSearchField);
  }

  void _syncSearchField() {
    if (_viewModel.searchQuery.isEmpty &&
        _searchController.text.isNotEmpty) {
      _searchController.clear();

      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  void dispose() {
    _viewModel.removeListener(_syncSearchField);
    _searchController.dispose();
    super.dispose();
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

  void _clearFilters() {
    setState(() {
      _selectedCategory = 'All';
    });

    _searchController.clear();
    _viewModel.clearSearch();
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'classrooms':
        return Icons.school_outlined;
      case 'offices':
        return Icons.business_outlined;
      case 'facilities':
        return Icons.location_city_outlined;
      default:
        return Icons.location_on_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AnimatedBuilder(
        animation: _viewModel,
        builder: (context, child) {
          // First filter by search.
          final searchedDestinations = _viewModel.destinations;

          // Then filter the search results by category.
          final destinations = _selectedCategory == 'All'
              ? searchedDestinations
              : searchedDestinations.where((destination) {
                  return destination.category ==
                      _selectedCategory;
                }).toList();

          final hasFilters =
              _viewModel.searchQuery.isNotEmpty ||
              _selectedCategory != 'All';

          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Page heading
                const Text(
                  'Explore Locations',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF202A24),
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Discover classrooms, offices, and facilities '
                  'around campus.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 22),

                // Search field
                TextField(
                  controller: _searchController,
                  onChanged: _viewModel.searchDestinations,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search campus locations',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: Color(0xFF21834A),
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              _viewModel.clearSearch();
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        color: Color(0xFFE4EAE5),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        color: Color(0xFFE4EAE5),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        color: Color(0xFF21834A),
                        width: 1.5,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 16,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Category filters
                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final isSelected =
                          _selectedCategory == category;

                      return ChoiceChip(
                        label: Text(category),
                        selected: isSelected,
                        onSelected: (_) {
                          setState(() {
                            _selectedCategory = category;
                          });
                        },
                        selectedColor: const Color(0xFF21834A),
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF526157),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        side: BorderSide(
                          color: isSelected
                              ? const Color(0xFF21834A)
                              : const Color(0xFFE1E8E2),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                        showCheckmark: false,
                      );
                    },
                  ),
                ),

                const SizedBox(height: 22),

                // Results heading
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      hasFilters
                          ? 'Search Results'
                          : 'Browse Locations',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF202A24),
                      ),
                    ),

                    Text(
                      '${destinations.length} '
                      '${destinations.length == 1 ? 'location' : 'locations'}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 13),

                // Destination list
                Expanded(
                  child: destinations.isEmpty
                      ? _buildEmptyState(hasFilters)
                      : ListView.separated(
                          padding: const EdgeInsets.only(bottom: 20),
                          itemCount: destinations.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 11),
                          itemBuilder: (context, index) {
                            return _buildLocationCard(
                              destinations[index],
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLocationCard(Destination destination) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: const BorderSide(
          color: Color(0xFFE9EEEA),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: () => _openDestination(destination),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              // Category icon
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F3E9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _getCategoryIcon(destination.category),
                  color: const Color(0xFF176B3A),
                  size: 26,
                ),
              ),

              const SizedBox(width: 14),

              // Location information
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
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F5F0),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        destination.category,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF38734B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Icon(
                Icons.chevron_right_rounded,
                color: Colors.grey.shade500,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool hasFilters) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 85,
              width: 85,
              decoration: const BoxDecoration(
                color: Color(0xFFF0F5F0),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_off_outlined,
                size: 42,
                color: Color(0xFF8A9A8E),
              ),
            ),

            const SizedBox(height: 16),

            Text(
              hasFilters
                  ? 'No locations found'
                  : 'No campus locations',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF202A24),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              hasFilters
                  ? 'Try another search or category.'
                  : 'Locations will appear here once they are added.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
            ),

            if (hasFilters) ...[
              const SizedBox(height: 18),

              TextButton(
                onPressed: _clearFilters,
                child: const Text(
                  'Clear filters',
                  style: TextStyle(
                    color: Color(0xFF21834A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
