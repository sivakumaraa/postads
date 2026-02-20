import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:postads_app/models/ad_model.dart';
import 'package:postads_app/repositories/ad_repository.dart';
import 'package:postads_app/services/database_service.dart';

// Events
abstract class AdEvent {}

class LoadAds extends AdEvent {
  final String? status;
  final int? categoryId;
  final String? searchTerm;
  
  LoadAds({this.status, this.categoryId, this.searchTerm});
}

class LoadAdDetails extends AdEvent {
  final int adId;
  
  LoadAdDetails(this.adId);
}

class CreateAd extends AdEvent {
  final Ad ad;
  
  CreateAd(this.ad);
}

class UpdateAd extends AdEvent {
  final Ad ad;
  
  UpdateAd(this.ad);
}

class DeleteAd extends AdEvent {
  final int adId;
  
  DeleteAd(this.adId);
}

class SearchAds extends AdEvent {
  final String query;
  final int? categoryId;
  final double? minPrice;
  final double? maxPrice;
  
  SearchAds(this.query, {this.categoryId, this.minPrice, this.maxPrice});
}

class LoadFeaturedAds extends AdEvent {}

class LoadUserAds extends AdEvent {
  final int userId;
  
  LoadUserAds(this.userId);
}

class IncrementViewCount extends AdEvent {
  final int adId;
  
  IncrementViewCount(this.adId);
}

class SyncAds extends AdEvent {}

// States
abstract class AdState {}

class AdInitial extends AdState {}

class AdLoading extends AdState {}

class AdsLoaded extends AdState {
  final List<Ad> ads;
  
  AdsLoaded(this.ads);
}

class AdDetailsLoaded extends AdState {
  final Ad ad;
  
  AdDetailsLoaded(this.ad);
}

class AdOperationSuccess extends AdState {
  final String message;
  
  AdOperationSuccess(this.message);
}

class AdError extends AdState {
  final String message;
  
  AdError(this.message);
}

// BLoC
class AdBloc extends Bloc<AdEvent, AdState> {
  final AdRepository _adRepository = AdRepository();
  final DatabaseService _databaseService = DatabaseService();

  AdBloc() : super(AdInitial()) {
    on<LoadAds>(_onLoadAds);
    on<LoadAdDetails>(_onLoadAdDetails);
    on<CreateAd>(_onCreateAd);
    on<UpdateAd>(_onUpdateAd);
    on<DeleteAd>(_onDeleteAd);
    on<SearchAds>(_onSearchAds);
    on<LoadFeaturedAds>(_onLoadFeaturedAds);
    on<LoadUserAds>(_onLoadUserAds);
    on<IncrementViewCount>(_onIncrementViewCount);
    on<SyncAds>(_onSyncAds);
  }

  Future<void> _onLoadAds(LoadAds event, Emitter<AdState> emit) async {
    emit(AdLoading());
    try {
      final ads = await _adRepository.getAllAds(
        status: event.status,
        categoryId: event.categoryId,
        searchTerm: event.searchTerm,
      );
      emit(AdsLoaded(ads));
    } catch (e) {
      emit(AdError('Failed to load ads: ${e.toString()}'));
    }
  }

  Future<void> _onLoadAdDetails(LoadAdDetails event, Emitter<AdState> emit) async {
    emit(AdLoading());
    try {
      final ad = await _adRepository.getAdById(event.adId);
      if (ad != null) {
        emit(AdDetailsLoaded(ad));
      } else {
        emit(AdError('Ad not found'));
      }
    } catch (e) {
      emit(AdError('Failed to load ad details: ${e.toString()}'));
    }
  }

  Future<void> _onCreateAd(CreateAd event, Emitter<AdState> emit) async {
    emit(AdLoading());
    try {
      await _adRepository.createAd(event.ad);
      emit(AdOperationSuccess('Ad created successfully'));
      // Reload ads
      add(LoadAds());
    } catch (e) {
      emit(AdError('Failed to create ad: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateAd(UpdateAd event, Emitter<AdState> emit) async {
    emit(AdLoading());
    try {
      await _adRepository.updateAd(event.ad);
      emit(AdOperationSuccess('Ad updated successfully'));
      // Reload ads
      add(LoadAds());
    } catch (e) {
      emit(AdError('Failed to update ad: ${e.toString()}'));
    }
  }

  Future<void> _onDeleteAd(DeleteAd event, Emitter<AdState> emit) async {
    emit(AdLoading());
    try {
      await _adRepository.deleteAd(event.adId);
      emit(AdOperationSuccess('Ad deleted successfully'));
      // Reload ads
      add(LoadAds());
    } catch (e) {
      emit(AdError('Failed to delete ad: ${e.toString()}'));
    }
  }

  Future<void> _onSearchAds(SearchAds event, Emitter<AdState> emit) async {
    emit(AdLoading());
    try {
      final ads = await _adRepository.searchAds(
        event.query,
        categoryId: event.categoryId,
        minPrice: event.minPrice,
        maxPrice: event.maxPrice,
      );
      emit(AdsLoaded(ads));
    } catch (e) {
      emit(AdError('Failed to search ads: ${e.toString()}'));
    }
  }

  Future<void> _onLoadFeaturedAds(LoadFeaturedAds event, Emitter<AdState> emit) async {
    emit(AdLoading());
    try {
      final ads = await _adRepository.getFeaturedAds();
      emit(AdsLoaded(ads));
    } catch (e) {
      emit(AdError('Failed to load featured ads: ${e.toString()}'));
    }
  }

  Future<void> _onLoadUserAds(LoadUserAds event, Emitter<AdState> emit) async {
    emit(AdLoading());
    try {
      final ads = await _adRepository.getUserAds(event.userId);
      emit(AdsLoaded(ads));
    } catch (e) {
      emit(AdError('Failed to load user ads: ${e.toString()}'));
    }
  }

  Future<void> _onIncrementViewCount(IncrementViewCount event, Emitter<AdState> emit) async {
    try {
      await _adRepository.incrementViewCount(event.adId);
    } catch (e) {
      // Don't emit error for view count increment
      print('Failed to increment view count: $e');
    }
  }

  Future<void> _onSyncAds(SyncAds event, Emitter<AdState> emit) async {
    try {
      await _adRepository.syncWithPostgreSQL();
      emit(AdOperationSuccess('Ads synced successfully'));
      // Reload ads after sync
      add(LoadAds());
    } catch (e) {
      emit(AdError('Failed to sync ads: ${e.toString()}'));
    }
  }
}
