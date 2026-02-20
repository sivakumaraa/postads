import 'dart:math';
import 'package:postads_app/models/ad_model.dart';
import 'package:postads_app/models/match_model.dart';
import 'package:postads_app/models/user_model.dart';

class MatchService {
  static final MatchService _instance = MatchService._internal();
  factory MatchService() => _instance;
  MatchService._internal();

  // Calculate match score between two ads
  double calculateAdMatchScore(Ad ad1, Ad ad2) {
    double score = 0.0;
    
    // Category match (40% weight)
    if (ad1.categoryId == ad2.categoryId) {
      score += 40.0;
    }
    
    // Price similarity (30% weight)
    if (ad1.price != null && ad2.price != null) {
      final priceDiff = (ad1.price! - ad2.price!).abs();
      final avgPrice = (ad1.price! + ad2.price!) / 2;
      final priceSimilarity = 1.0 - (priceDiff / avgPrice);
      score += priceSimilarity * 30.0;
    }
    
    // Location similarity (20% weight)
    if (ad1.location != null && ad2.location != null) {
      final locationSimilarity = _calculateLocationSimilarity(ad1.location!, ad2.location!);
      score += locationSimilarity * 20.0;
    }
    
    // Keywords similarity (10% weight)
    final keywordsSimilarity = _calculateKeywordsSimilarity(ad1.description, ad2.description);
    score += keywordsSimilarity * 10.0;
    
    return score;
  }

  // Find matches for a newly posted ad
  Future<List<Match>> findMatchesForAd(Ad newAd, List<Ad> existingAds) async {
    final matches = <Match>[];
    
    for (final existingAd in existingAds) {
      // Don't match with own ads
      if (existingAd.userId == newAd.userId) continue;
      
      final score = calculateAdMatchScore(newAd, existingAd);
      
      // Only consider matches with score > 50
      if (score > 50) {
        MatchType matchType = _determineMatchType(newAd, existingAd, score);
        
        final match = Match(
          adId: newAd.id!,
          userId: newAd.userId!,
          matchedUserId: existingAd.userId!,
          matchType: matchType,
          matchScore: score,
          matchReason: _generateMatchReason(matchType, score),
          createdAt: DateTime.now(),
          ad: newAd,
          user: User(id: newAd.userId, username: 'User ${newAd.userId}', email: 'user${newAd.userId}@example.com'),
          matchedUser: User(id: existingAd.userId, username: 'User ${existingAd.userId}', email: 'user${existingAd.userId}@example.com'),
        );
        
        matches.add(match);
      }
    }
    
    // Sort by match score (highest first)
    matches.sort((a, b) => b.matchScore.compareTo(a.matchScore));
    
    // Return top 10 matches
    return matches.take(10).toList();
  }

  // Calculate location similarity (simplified)
  double _calculateLocationSimilarity(String location1, String location2) {
    final words1 = location1.toLowerCase().split(' ');
    final words2 = location2.toLowerCase().split(' ');
    
    int commonWords = 0;
    for (final word1 in words1) {
      for (final word2 in words2) {
        if (word1.contains(word2) || word2.contains(word1)) {
          commonWords++;
          break;
        }
      }
    }
    
    final totalWords = max(words1.length, words2.length);
    return totalWords > 0 ? commonWords / totalWords : 0.0;
  }

  // Calculate keywords similarity
  double _calculateKeywordsSimilarity(String text1, String text2) {
    final words1 = text1.toLowerCase().split(' ');
    final words2 = text2.toLowerCase().split(' ');
    
    int commonWords = 0;
    for (final word1 in words1) {
      if (words2.contains(word1)) {
        commonWords++;
      }
    }
    
    final totalWords = max(words1.length, words2.length);
    return totalWords > 0 ? commonWords / totalWords : 0.0;
  }

  // Determine match type based on score and characteristics
  MatchType _determineMatchType(Ad ad1, Ad ad2, double score) {
    if (score >= 80) {
      return MatchType.instant;
    } else if (ad1.categoryId == ad2.categoryId) {
      return MatchType.category;
    } else if (_calculateLocationSimilarity(ad1.location ?? '', ad2.location ?? '') > 0.5) {
      return MatchType.location;
    } else if ((ad1.price != null && ad2.price != null) && 
               (ad1.price! - ad2.price!).abs() < 100) {
      return MatchType.price;
    } else {
      return MatchType.keywords;
    }
  }

  // Generate human-readable match reason
  String _generateMatchReason(MatchType matchType, double score) {
    switch (matchType) {
      case MatchType.instant:
        return 'Perfect match! (${score.toStringAsFixed(1)}% compatibility)';
      case MatchType.category:
        return 'Same category (${score.toStringAsFixed(1)}% compatibility)';
      case MatchType.location:
        return 'Nearby location (${score.toStringAsFixed(1)}% compatibility)';
      case MatchType.price:
        return 'Similar price range (${score.toStringAsFixed(1)}% compatibility)';
      case MatchType.keywords:
        return 'Related keywords (${score.toStringAsFixed(1)}% compatibility)';
      case MatchType.userPreference:
        return 'Based on your preferences (${score.toStringAsFixed(1)}% compatibility)';
    }
  }

  // Create match notification for users
  Future<void> notifyMatchedUsers(List<Match> matches) async {
    for (final match in matches) {
      // Simulate sending notification
      print('Notifying user ${match.matchedUserId} about new match with ad ${match.adId}');
      
      // In a real app, this would send push notifications, emails, etc.
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  // Get matches for a specific user
  Future<List<Match>> getMatchesForUser(int userId) async {
    // Simulate fetching matches from database
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Return mock matches for demonstration
    return [
      Match(
        adId: 1,
        userId: userId,
        matchedUserId: 2,
        matchType: MatchType.category,
        matchScore: 85.5,
        matchReason: 'Same category (85.5% compatibility)',
        status: MatchStatus.pending,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      Match(
        adId: 2,
        userId: userId,
        matchedUserId: 3,
        matchType: MatchType.location,
        matchScore: 72.3,
        matchReason: 'Nearby location (72.3% compatibility)',
        status: MatchStatus.pending,
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
    ];
  }

  // Update match status
  Future<void> updateMatchStatus(int matchId, MatchStatus status) async {
    // Simulate database update
    await Future.delayed(const Duration(milliseconds: 300));
    print('Updated match $matchId to status: $status');
  }
}
