import 'package:postads_app/models/category_model.dart';
import 'package:postads_app/services/database_service.dart';

class CategoryRepository {
  final DatabaseService _databaseService = DatabaseService();

  // Get all categories
  Future<List<Category>> getAllCategories() async {
    final db = _databaseService.sqliteDb;
    
    final results = await db.query(
      'categories',
      orderBy: 'name ASC',
    );
    
    return results.map((row) => _mapRowToCategory(row)).toList();
  }

  // Get category by ID
  Future<Category?> getCategoryById(int id) async {
    final db = _databaseService.sqliteDb;
    
    final results = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
    
    if (results.isEmpty) return null;
    return _mapRowToCategory(results.first);
  }

  // Create new category
  Future<int> createCategory(Category category) async {
    final db = _databaseService.sqliteDb;
    
    final categoryData = {
      'name': category.name,
      'description': category.description,
      'parent_id': category.parentId,
      'created_at': DateTime.now().toIso8601String(),
    };
    
    final id = await db.insert('categories', categoryData);
    
    // Add to sync queue if online
    if (_databaseService.isOnline) {
      await _databaseService.addToSyncQueue(
        tableName: 'categories',
        recordId: id,
        action: 'create',
        data: {...categoryData, 'id': id},
      );
    }
    
    return id;
  }

  // Update category
  Future<void> updateCategory(Category category) async {
    final db = _databaseService.sqliteDb;
    
    final categoryData = {
      'name': category.name,
      'description': category.description,
      'parent_id': category.parentId,
    };
    
    await db.update('categories', categoryData, where: 'id = ?', whereArgs: [category.id]);
    
    // Add to sync queue if online
    if (_databaseService.isOnline) {
      await _databaseService.addToSyncQueue(
        tableName: 'categories',
        recordId: category.id!,
        action: 'update',
        data: {...categoryData, 'id': category.id},
      );
    }
  }

  // Delete category
  Future<void> deleteCategory(int id) async {
    final db = _databaseService.sqliteDb;
    
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
    
    // Add to sync queue if online
    if (_databaseService.isOnline) {
      await _databaseService.addToSyncQueue(
        tableName: 'categories',
        recordId: id,
        action: 'delete',
        data: {'id': id},
      );
    }
  }

  // Helper method to map database row to Category object
  Category _mapRowToCategory(Map<String, dynamic> row) {
    return Category(
      id: row['id'] as int,
      name: row['name'] as String,
      description: row['description'] as String?,
      parentId: row['parent_id'] as int?,
      createdAt: row['created_at'] != null 
          ? DateTime.parse(row['created_at'] as String) 
          : null,
    );
  }
}
