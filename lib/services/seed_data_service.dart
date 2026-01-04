import '../services/firestore_service.dart';
import '../utils/seed_data_helper.dart';

class SeedDataService {
  final FirestoreService _firestoreService = FirestoreService();

  /// Import tất cả categories và vocabularies vào Firestore
  Future<bool> seedAllData() async {
    try {
      print('🔄 Bắt đầu import data vào Firestore...');

      // Lấy data
      final categories = SeedDataHelper.getAllCategoriesForFirestore();
      final vocabularies = SeedDataHelper.getAllVocabulariesForFirestore();

      print('📊 Số lượng categories: ${categories.length}');
      print('📚 Số lượng vocabularies: ${vocabularies.length}');

      // Seed vào Firestore
      await _firestoreService.seedAllData(
        categories: categories,
        vocabularies: vocabularies,
      );

      print('✅ Import data thành công!');
      return true;
    } catch (e) {
      print('❌ Lỗi khi import data: $e');
      return false;
    }
  }

  /// Import chỉ categories
  Future<bool> seedCategoriesOnly() async {
    try {
      print('🔄 Bắt đầu import categories...');

      final categories = SeedDataHelper.getAllCategoriesForFirestore();
      print('📊 Số lượng categories: ${categories.length}');

      await _firestoreService.seedCategories(categories);

      print('✅ Import categories thành công!');
      return true;
    } catch (e) {
      print('❌ Lỗi khi import categories: $e');
      return false;
    }
  }

  /// Import chỉ vocabularies
  Future<bool> seedVocabulariesOnly() async {
    try {
      print('🔄 Bắt đầu import vocabularies...');

      final vocabularies = SeedDataHelper.getAllVocabulariesForFirestore();
      print('📚 Số lượng vocabularies: ${vocabularies.length}');

      await _firestoreService.seedVocabularies(vocabularies);

      print('✅ Import vocabularies thành công!');
      return true;
    } catch (e) {
      print('❌ Lỗi khi import vocabularies: $e');
      return false;
    }
  }

  /// Kiểm tra xem đã có data chưa
  Future<Map<String, int>> checkExistingData() async {
    try {
      final categories = await _firestoreService.getCategories();
      final vocabularies = await _firestoreService.getVocabularies();

      return {
        'categories': categories.length,
        'vocabularies': vocabularies.length,
      };
    } catch (e) {
      print('Error checking existing data: $e');
      return {'categories': 0, 'vocabularies': 0};
    }
  }
}



