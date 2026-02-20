import 'package:flutter_bloc/flutter_bloc.dart';

// Simple mock data for demonstration
class MockAd {
  final int id;
  final String title;
  final String description;
  final double? price;
  final String category;
  final String location;
  final String imageUrl;
  final int viewCount;
  final DateTime createdAt;

  MockAd({
    required this.id,
    required this.title,
    required this.description,
    this.price,
    required this.category,
    required this.location,
    required this.imageUrl,
    this.viewCount = 0,
    required this.createdAt,
  });
}

// Events
abstract class AdEvent {}

class LoadAds extends AdEvent {}

class LoadAdDetails extends AdEvent {
  final int adId;
  
  LoadAdDetails(this.adId);
}

class SearchAds extends AdEvent {
  final String query;
  
  SearchAds(this.query);
}

// States
abstract class AdState {}

class AdInitial extends AdState {}

class AdLoading extends AdState {}

class AdsLoaded extends AdState {
  final List<MockAd> ads;
  
  AdsLoaded(this.ads);
}

class AdDetailsLoaded extends AdState {
  final MockAd ad;
  
  AdDetailsLoaded(this.ad);
}

class AdError extends AdState {
  final String message;
  
  AdError(this.message);
}

// BLoC
class AdBloc extends Bloc<AdEvent, AdState> {
  final List<MockAd> _mockAds = [
    MockAd(
      id: 1,
      title: 'iPhone 13 Pro',
      description: 'Excellent condition iPhone 13 Pro, 128GB, Pacific Blue. Used for 6 months, comes with original box and accessories.',
      price: 699.99,
      category: 'Electronics',
      location: 'New York, NY',
      imageUrl: 'https://via.placeholder.com/300x200/4CAF50/FFFFFF?text=iPhone+13+Pro',
      viewCount: 45,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    MockAd(
      id: 2,
      title: '2018 Honda Civic',
      description: 'Well-maintained 2018 Honda Civic, 45,000 miles, automatic transmission, great fuel economy.',
      price: 18500.00,
      category: 'Vehicles',
      location: 'Los Angeles, CA',
      imageUrl: 'https://via.placeholder.com/300x200/2196F3/FFFFFF?text=Honda+Civic',
      viewCount: 23,
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    MockAd(
      id: 3,
      title: 'Modern Sofa Set',
      description: 'Beautiful 3-piece modern sofa set, gray fabric, barely used, moving sale.',
      price: 450.00,
      category: 'Home & Garden',
      location: 'Chicago, IL',
      imageUrl: 'https://via.placeholder.com/300x200/FF9800/FFFFFF?text=Modern+Sofa',
      viewCount: 67,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    MockAd(
      id: 4,
      title: 'MacBook Pro M1',
      description: '2020 MacBook Pro M1, 13-inch, 8GB RAM, 256GB SSD, excellent condition.',
      price: 999.99,
      category: 'Electronics',
      location: 'Seattle, WA',
      imageUrl: 'https://via.placeholder.com/300x200/9C27B0/FFFFFF?text=MacBook+Pro',
      viewCount: 89,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    MockAd(
      id: 5,
      title: 'Mountain Bike',
      description: 'Trek mountain bike, 21-speed, excellent for trails, recently serviced.',
      price: 350.00,
      category: 'Sports & Hobbies',
      location: 'Denver, CO',
      imageUrl: 'https://via.placeholder.com/300x200/00BCD4/FFFFFF?text=Mountain+Bike',
      viewCount: 34,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];

  AdBloc() : super(AdInitial()) {
    on<LoadAds>(_onLoadAds);
    on<LoadAdDetails>(_onLoadAdDetails);
    on<SearchAds>(_onSearchAds);
  }

  Future<void> _onLoadAds(LoadAds event, Emitter<AdState> emit) async {
    emit(AdLoading());
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    emit(AdsLoaded(_mockAds));
  }

  Future<void> _onLoadAdDetails(LoadAdDetails event, Emitter<AdState> emit) async {
    emit(AdLoading());
    await Future.delayed(const Duration(milliseconds: 300));
    final ad = _mockAds.where((ad) => ad.id == event.adId).firstOrNull;
    if (ad != null) {
      emit(AdDetailsLoaded(ad));
    } else {
      emit(AdError('Ad not found'));
    }
  }

  Future<void> _onSearchAds(SearchAds event, Emitter<AdState> emit) async {
    emit(AdLoading());
    await Future.delayed(const Duration(milliseconds: 300));
    final filteredAds = _mockAds.where((ad) =>
      ad.title.toLowerCase().contains(event.query.toLowerCase()) ||
      ad.description.toLowerCase().contains(event.query.toLowerCase())
    ).toList();
    emit(AdsLoaded(filteredAds));
  }
}
