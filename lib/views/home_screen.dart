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
  final DestinationViewModel _viewModel = DestinationViewModel.shared;
  final TextEditingController _searchController = TextEditingController();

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
    return Scaffold(
      appBar: null,
      body: AnimatedBuilder(
        animation: _viewModel,
        builder: (context, child) {
          final destinations = _viewModel.destinations;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Where do you want to go?',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _searchController,
                  onChanged: _viewModel.searchDestinations,
                  decoration: InputDecoration(
                    hintText: 'Search classrooms, offices, facilities',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Campus Locations',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
