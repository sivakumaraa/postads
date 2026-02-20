import 'package:json_annotation/json_annotation.dart';
import 'category_model.dart';
import 'user_model.dart';

part 'ad_model.g.dart';

@JsonSerializable()
class Ad {
  final int? id;
  final String title;
  final String description;
  final double? price;
  final int? categoryId;
  final int? userId;
  final String? location;
  final List<String>? images;
  final String status; // active, sold, removed
  final bool isFeatured;
  final int viewCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Relations
  final Category? category;
  final User? user;

  Ad({
    this.id,
    required this.title,
    required this.description,
    this.price,
    this.categoryId,
    this.userId,
    this.location,
    this.images,
    this.status = 'active',
    this.isFeatured = false,
    this.viewCount = 0,
    this.createdAt,
    this.updatedAt,
    this.category,
    this.user,
  });

  factory Ad.fromJson(Map<String, dynamic> json) => _$AdFromJson(json);
  Map<String, dynamic> toJson() => _$AdToJson(this);

  Ad copyWith({
    int? id,
    String? title,
    String? description,
    double? price,
    int? categoryId,
    int? userId,
    String? location,
    List<String>? images,
    String? status,
    bool? isFeatured,
    int? viewCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    Category? category,
    User? user,
  }) {
    return Ad(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      categoryId: categoryId ?? this.categoryId,
      userId: userId ?? this.userId,
      location: location ?? this.location,
      images: images ?? this.images,
      status: status ?? this.status,
      isFeatured: isFeatured ?? this.isFeatured,
      viewCount: viewCount ?? this.viewCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      category: category ?? this.category,
      user: user ?? this.user,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Ad && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Ad{id: $id, title: $title, price: $price, status: $status}';
  }
}
