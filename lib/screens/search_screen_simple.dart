import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:postads_app/bloc/ad_bloc_simple.dart';
import 'package:postads_app/widgets/ad_card_simple.dart';
import 'package:postads_app/screens/ad_details_screen_simple.dart';

class SearchScreenSimple extends StatefulWidget {
  const SearchScreenSimple({super.key});

  @override
  State<SearchScreenSimple> createState() => _SearchScreenSimpleState();
}

class _SearchScreenSimpleState extends State<SearchScreenSimple> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch() {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    context.read<AdBloc>().add(SearchAds(query));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Ads'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search for ads...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onSubmitted: (_) => _performSearch(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _performSearch,
                  icon: const Icon(Icons.search),
                ),
              ],
            ),
          ),
          
          // Search results
          Expanded(
            child: BlocBuilder<AdBloc, AdState>(
              builder: (context, state) {
                if (state is AdLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is AdsLoaded) {
                  if (state.ads.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('No ads found', style: TextStyle(fontSize: 18, color: Colors.grey)),
                          SizedBox(height: 8),
                          Text('Try adjusting your search terms', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: state.ads.length,
                    itemBuilder: (context, index) {
                      final ad = state.ads[index];
                      return AdCardSimple(
                        ad: ad,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AdDetailsScreenSimple(adId: ad.id),
                            ),
                          );
                        },
                      );
                    },
                  );
                } else if (state is AdError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(state.message),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _performSearch,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.search, size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      const Text('Enter a search term to find ads', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
