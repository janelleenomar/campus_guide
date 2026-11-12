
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
  final DestinationViewModel _viewModel = DestinationViewModel.shared;
  final TextEditingController _searchController = TextEditingController();

  // Category selection stays local to this screen.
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
    return Scaffold(
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _viewModel,
          builder: (context, child) {
            // First filter by search.
            final searchedDestinations = _viewModel.destinations;

            // Then filter the search results by category.
            final destinations = _selectedCategory == 'All'
                ? searchedDestinations
                : searchedDestinations.where((destination) {
                    return destination.category == _selectedCategory;
                  }).toList();

            final hasFilters =
                _viewModel.searchQuery.isNotEmpty ||
                _selectedCategory != 'All';

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Page heading
                  const Text(
                    'Campus Locations',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Browse classrooms, offices, and facilities around campus.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Search field
                  TextField(
                    controller: _searchController,
                    onChanged: _viewModel.searchDestinations,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search campus locations',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _viewModel.clearSearch();
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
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

                        return ChoiceChip(
                          label: Text(category),
                          selected: _selectedCategory == category,
                          onSelected: (_) {
                            setState(() {
                              _selectedCategory = category;
                            });
                          },
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Results heading
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        hasFilters ? 'Search Results' : 'All Locations',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${destinations.length} '
                        '${destinations.length == 1 ? 'location' : 'locations'}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Destination list
                  Expanded(
                    child: destinations.isEmpty
                        ? _buildEmptyState(hasFilters)
                        : ListView.separated(
                            padding: const EdgeInsets.only(bottom: 20),
                            itemCount: destinations.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 10),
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
      ),
    );
  }

  Widget _buildLocationCard(Destination destination) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Colors.grey.shade200,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openDestination(destination),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Category icon
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  _getCategoryIcon(destination.category),
                  color: Colors.green.shade700,
                  size: 25,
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
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      '${destination.building} • ${destination.floor}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        destination.category,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Icon(
                Icons.chevron_right,
                color: Colors.grey.shade500,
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
            Icon(
              Icons.location_off_outlined,
              size: 52,
              color: Colors.grey.shade400,
            ),

            const SizedBox(height: 16),

            Text(
              hasFilters
                  ? 'No locations found'
                  : 'No campus locations',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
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
              ),
            ),

            if (hasFilters) ...[
              const SizedBox(height: 18),

              TextButton(
                onPressed: _clearFilters,
                child: const Text('Clear filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
