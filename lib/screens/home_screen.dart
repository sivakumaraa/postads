import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:postads_app/bloc/ad_bloc.dart';
import 'package:postads_app/screens/ad_details_screen.dart';
import 'package:postads_app/screens/create_ad_screen.dart';
import 'package:postads_app/screens/search_screen.dart';
import 'package:postads_app/widgets/ad_card.dart';
import 'package:postads_app/widgets/category_filter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    context.read<AdBloc>().add(LoadAds());
    context.read<AdBloc>().add(LoadFeaturedAds());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PostAds'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<AdBloc>().add(LoadAds());
              context.read<AdBloc>().add(SyncAds());
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<AdBloc>().add(LoadAds());
        },
        child: Column(
          children: [
            CategoryFilter(
              onCategorySelected: (categoryId) {
                setState(() {
                  _selectedCategoryId = categoryId;
                });
                context.read<AdBloc>().add(LoadAds(categoryId: categoryId));
              },
            ),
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
                            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('No ads found', style: TextStyle(fontSize: 18, color: Colors.grey)),
                          ],
                        ),
                      );
                    }
                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(8),
                      itemCount: state.ads.length,
                      itemBuilder: (context, index) {
                        final ad = state.ads[index];
                        return AdCard(
                          ad: ad,
                          onTap: () {
                            context.read<AdBloc>().add(IncrementViewCount(ad.id!));
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AdDetailsScreen(adId: ad.id!),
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
                          Text(state.message, style: const TextStyle(fontSize: 16)),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => context.read<AdBloc>().add(LoadAds()),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateAdScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
