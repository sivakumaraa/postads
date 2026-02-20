import 'package:postads_app/models/ad_model.dart';
import 'package:postads_app/models/user_model.dart';

class Match {
  final int? id;
  final int adId;
  final int userId;
  final int matchedUserId;
  final MatchType matchType;
  final double matchScore;
  final String? matchReason;
  final MatchStatus status;
  final DateTime createdAt;
  final DateTime? viewedAt;

  // Relations
  final Ad? ad;
  final User? user;
  final User? matchedUser;

  Match({
    this.id,
    required this.adId,
    required this.userId,
    required this.matchedUserId,
    required this.matchType,
    required this.matchScore,
    this.matchReason,
    this.status = MatchStatus.pending,
    required this.createdAt,
    this.viewedAt,
    this.ad,
    this.user,
    this.matchedUser,
  });

  Match copyWith({
    int? id,
    int? adId,
    int? userId,
    int? matchedUserId,
    MatchType? matchType,
    double? matchScore,
    String? matchReason,
    MatchStatus? status,
    DateTime? createdAt,
    DateTime? viewedAt,
    Ad? ad,
    User? user,
    User? matchedUser,
  }) {
    return Match(
      id: id ?? this.id,
      adId: adId ?? this.adId,
      userId: userId ?? this.userId,
      matchedUserId: matchedUserId ?? this.matchedUserId,
      matchType: matchType ?? this.matchType,
      matchScore: matchScore ?? this.matchScore,
      matchReason: matchReason ?? this.matchReason,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      viewedAt: viewedAt ?? this.viewedAt,
      ad: ad ?? this.ad,
      user: user ?? this.user,
      matchedUser: matchedUser ?? this.matchedUser,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Match && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Match{id: $id, adId: $adId, matchType: $matchType, score: $matchScore}';
  }
}

enum MatchType {
  category,
  location,
  price,
  keywords,
  userPreference,
  instant,
}

enum MatchStatus {
  pending,
  viewed,
  interested,
  notInterested,
  contacted,
}

class UserPreference {
  final int? id;
  final int userId;
  final List<String> preferredCategories;
  final List<String> preferredLocations;
  final double? minPrice;
  final double? maxPrice;
  final List<String> keywords;
  final bool enableNotifications;
  final DateTime createdAt;
  final DateTime? updatedAt;

  UserPreference({
    this.id,
    required this.userId,
    required this.preferredCategories,
    required this.preferredLocations,
    this.minPrice,
    this.maxPrice,
    required this.keywords,
    this.enableNotifications = true,
    required this.createdAt,
    this.updatedAt,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserPreference && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
