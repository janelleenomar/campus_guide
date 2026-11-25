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
    if (_viewModel.searchQuery.isEmpty && _searchController.text.isNotEmpty) {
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
    return Scaffold(
      appBar: null,
      body: AnimatedBuilder(
        animation: _viewModel,
        builder: (context, child) {
          final destinations = _selectedCategory == 'All'
              ? _viewModel.destinations
              : _viewModel.destinations.where((destination) {
                  return destination.category == _selectedCategory;
                }).toList();
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: _viewModel.searchDestinations,

                  decoration: InputDecoration(
                    hintText: 'Search campus locations',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _viewModel.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            tooltip: 'Clear search',
                            onPressed: _viewModel.clearSearch,
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((category) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: _selectedCategory == category,
                          onSelected: (_) {
                            setState(() {
                              _selectedCategory = category;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Locations (${destinations.length})',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: destinations.isEmpty
                      ? const Center(child: Text('No locations found.'))
                      : ListView.builder(
                          itemCount: destinations.length,
                          itemBuilder: (context, index) {
                            final destination = destinations[index];

                            return Card(
                              child: ListTile(
                                leading: const Icon(Icons.location_on_outlined),
                                title: Text(destination.name),
                                subtitle: Text(
                                  '${destination.building} • '
                                  '${destination.floor}',
                                ),
                                trailing: const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                ),
                                onTap: () => _openDestination(destination),
                              ),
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
}
