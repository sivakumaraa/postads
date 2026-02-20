import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:postads_app/bloc/ad_bloc_simple.dart';
import 'package:postads_app/screens/ad_details_screen_simple.dart';
import 'package:postads_app/screens/search_screen_simple.dart';
import 'package:postads_app/widgets/ad_card_simple.dart';

class HomeScreenSimple extends StatefulWidget {
  const HomeScreenSimple({super.key});

  @override
  State<HomeScreenSimple> createState() => _HomeScreenSimpleState();
}

class _HomeScreenSimpleState extends State<HomeScreenSimple> {
  @override
  void initState() {
    super.initState();
    context.read<AdBloc>().add(LoadAds());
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
                MaterialPageRoute(builder: (context) => const SearchScreenSimple()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<AdBloc>().add(LoadAds());
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<AdBloc>().add(LoadAds());
        },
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Create Ad feature coming soon!')),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
