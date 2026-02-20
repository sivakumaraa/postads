import 'dart:convert';
import 'package:postads_app/models/ad_model.dart';
import 'package:postads_app/models/category_model.dart';
import 'package:postads_app/models/user_model.dart';
import 'package:postads_app/services/database_service.dart';

class AdRepository {
  final DatabaseService _databaseService = DatabaseService();

  // Get all ads from SQLite
  Future<List<Ad>> getAllAds({String? status, int? categoryId, String? searchTerm}) async {
    final db = _databaseService.sqliteDb;
    
    String query = '''
      SELECT a.*, c.name as category_name, u.username as user_name
      FROM ads a
      LEFT JOIN categories c ON a.category_id = c.id
      LEFT JOIN users u ON a.user_id = u.id
      WHERE 1=1
    ''';
    
    List<dynamic> args = [];
    
    if (status != null) {
      query += ' AND a.status = ?';
      args.add(status);
    }
    
    if (categoryId != null) {
      query += ' AND a.category_id = ?';
      args.add(categoryId);
    }
    
    if (searchTerm != null && searchTerm.isNotEmpty) {
      query += ' AND (a.title LIKE ? OR a.description LIKE ?)';
      args.add('%$searchTerm%');
      args.add('%$searchTerm%');
    }
    
    query += ' ORDER BY a.created_at DESC';
    
    final results = await db.rawQuery(query, args);
    return results.map((row) => _mapRowToAd(row)).toList();
  }

  // Get ad by ID
  Future<Ad?> getAdById(int id) async {
    final db = _databaseService.sqliteDb;
    
    final results = await db.rawQuery('''
      SELECT a.*, c.name as category_name, u.username as user_name
      FROM ads a
      LEFT JOIN categories c ON a.category_id = c.id
      LEFT JOIN users u ON a.user_id = u.id
      WHERE a.id = ?
    ''', [id]);
    
    if (results.isEmpty) return null;
    return _mapRowToAd(results.first);
  }

  // Create new ad
  Future<int> createAd(Ad ad) async {
    final db = _databaseService.sqliteDb;
    
    final adData = {
      'title': ad.title,
      'description': ad.description,
      'price': ad.price,
      'category_id': ad.categoryId,
      'user_id': ad.userId,
      'location': ad.location,
      'images': ad.images != null ? jsonEncode(ad.images) : null,
      'status': ad.status,
      'is_featured': ad.isFeatured ? 1 : 0,
      'view_count': ad.viewCount,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };
    
    final id = await db.insert('ads', adData);
    
    // Add to sync queue if online
    if (_databaseService.isOnline) {
      await _databaseService.addToSyncQueue(
        tableName: 'ads',
        recordId: id,
        action: 'create',
        data: {...adData, 'id': id},
      );
    }
    
    return id;
  }

  // Update ad
  Future<void> updateAd(Ad ad) async {
    final db = _databaseService.sqliteDb;
    
    final adData = {
      'title': ad.title,
      'description': ad.description,
      'price': ad.price,
      'category_id': ad.categoryId,
      'user_id': ad.userId,
      'location': ad.location,
      'images': ad.images != null ? jsonEncode(ad.images) : null,
      'status': ad.status,
      'is_featured': ad.isFeatured ? 1 : 0,
      'view_count': ad.viewCount,
      'updated_at': DateTime.now().toIso8601String(),
    };
    
    await db.update('ads', adData, where: 'id = ?', whereArgs: [ad.id]);
    
    // Add to sync queue if online
    if (_databaseService.isOnline) {
      await _databaseService.addToSyncQueue(
        tableName: 'ads',
        recordId: ad.id!,
        action: 'update',
        data: {...adData, 'id': ad.id},
      );
    }
  }

  // Delete ad
  Future<void> deleteAd(int id) async {
    final db = _databaseService.sqliteDb;
    
    await db.delete('ads', where: 'id = ?', whereArgs: [id]);
    
    // Add to sync queue if online
    if (_databaseService.isOnline) {
      await _databaseService.addToSyncQueue(
        tableName: 'ads',
        recordId: id,
        action: 'delete',
        data: {'id': id},
      );
    }
  }

  // Increment view count
  Future<void> incrementViewCount(int id) async {
    final db = _databaseService.sqliteDb;
    
    await db.rawUpdate('UPDATE ads SET view_count = view_count + 1 WHERE id = ?', [id]);
    
    // Add to sync queue if online
    if (_databaseService.isOnline) {
      await _databaseService.addToSyncQueue(
        tableName: 'ads',
        recordId: id,
        action: 'update',
        data: {'id': id, 'action': 'increment_view'},
      );
    }
  }

  // Get featured ads
  Future<List<Ad>> getFeaturedAds() async {
    final db = _databaseService.sqliteDb;
    
    final results = await db.rawQuery('''
      SELECT a.*, c.name as category_name, u.username as user_name
      FROM ads a
      LEFT JOIN categories c ON a.category_id = c.id
      LEFT JOIN users u ON a.user_id = u.id
      WHERE a.is_featured = 1 AND a.status = 'active'
      ORDER BY a.created_at DESC
      LIMIT 10
    ''');
    
    return results.map((row) => _mapRowToAd(row)).toList();
  }

  // Get user's ads
  Future<List<Ad>> getUserAds(int userId) async {
    final db = _databaseService.sqliteDb;
    
    final results = await db.rawQuery('''
      SELECT a.*, c.name as category_name, u.username as user_name
      FROM ads a
      LEFT JOIN categories c ON a.category_id = c.id
      LEFT JOIN users u ON a.user_id = u.id
      WHERE a.user_id = ?
      ORDER BY a.created_at DESC
    ''', [userId]);
    
    return results.map((row) => _mapRowToAd(row)).toList();
  }

  // Search ads
  Future<List<Ad>> searchAds(String query, {int? categoryId, double? minPrice, double? maxPrice}) async {
    final db = _databaseService.sqliteDb;
    
    String sql = '''
      SELECT a.*, c.name as category_name, u.username as user_name
      FROM ads a
      LEFT JOIN categories c ON a.category_id = c.id
      LEFT JOIN users u ON a.user_id = u.id
      WHERE a.status = 'active' AND (a.title LIKE ? OR a.description LIKE ?)
    ''';
    
    List<dynamic> args = ['%$query%', '%$query%'];
    
    if (categoryId != null) {
      sql += ' AND a.category_id = ?';
      args.add(categoryId);
    }
    
    if (minPrice != null) {
      sql += ' AND a.price >= ?';
      args.add(minPrice);
    }
    
    if (maxPrice != null) {
      sql += ' AND a.price <= ?';
      args.add(maxPrice);
    }
    
    sql += ' ORDER BY a.created_at DESC';
    
    final results = await db.rawQuery(sql, args);
    return results.map((row) => _mapRowToAd(row)).toList();
  }

  // Sync with PostgreSQL
  Future<void> syncWithPostgreSQL() async {
    if (!_databaseService.isOnline) return;
    
    final syncQueue = await _databaseService.getSyncQueue();
    
    for (final item in syncQueue) {
      try {
        final tableName = item['table_name'] as String;
        final recordId = item['record_id'] as int;
        final action = item['action'] as String;
        final data = jsonDecode(item['data'] as String);
        
        switch (action) {
          case 'create':
            await _databaseService.insertPostgreSQL(tableName, data);
            break;
          case 'update':
            if (data['action'] == 'increment_view') {
              await _databaseService.queryPostgreSQL(
                'UPDATE ads SET view_count = view_count + 1 WHERE id = ?',
                [recordId],
              );
            } else {
              final updateData = Map<String, dynamic>.from(data);
              updateData.remove('id');
              await _databaseService.updatePostgreSQL(
                tableName,
                updateData,
                'id = ?',
                [recordId],
              );
            }
            break;
          case 'delete':
            await _databaseService.deletePostgreSQL(tableName, 'id = ?', [recordId]);
            break;
        }
        
        await _databaseService.removeFromSyncQueue(item['id'] as int);
      } catch (e) {
        print('Sync failed for item ${item['id']}: $e');
      }
    }
  }

  // Helper method to map database row to Ad object
  Ad _mapRowToAd(Map<String, dynamic> row) {
    List<String>? images;
    if (row['images'] != null) {
      try {
        images = List<String>.from(jsonDecode(row['images'] as String));
      } catch (e) {
        images = null;
      }
    }
    
    return Ad(
      id: row['id'] as int,
      title: row['title'] as String,
      description: row['description'] as String,
      price: row['price'] as double?,
      categoryId: row['category_id'] as int?,
      userId: row['user_id'] as int?,
      location: row['location'] as String?,
      images: images,
      status: row['status'] as String? ?? 'active',
      isFeatured: (row['is_featured'] as int) == 1,
      viewCount: row['view_count'] as int? ?? 0,
      createdAt: row['created_at'] != null 
          ? DateTime.parse(row['created_at'] as String) 
          : null,
      updatedAt: row['updated_at'] != null 
          ? DateTime.parse(row['updated_at'] as String) 
          : null,
      category: row['category_name'] != null 
          ? Category(id: row['category_id'] as int?, name: row['category_name'] as String)
          : null,
      user: row['user_name'] != null 
          ? User(id: row['user_id'] as int?, username: row['user_name'] as String, email: '')
          : null,
    );
  }
}
