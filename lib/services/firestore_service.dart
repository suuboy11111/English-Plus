import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Collection references
  CollectionReference get usersCollection => _firestore.collection('users');
  CollectionReference get vocabulariesCollection => _firestore.collection('vocabularies');
  CollectionReference get progressCollection => _firestore.collection('progress');
  CollectionReference get achievementsCollection => _firestore.collection('achievements');
  CollectionReference get categoriesCollection => _firestore.collection('categories');

  // ========== USER MANAGEMENT ==========

  /// Lưu thông tin user vào Firestore
  Future<void> saveUserData({
    required String userId,
    required String email,
    String? displayName,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final userData = {
        'email': email,
        'displayName': displayName ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        ...?additionalData,
      };

      await usersCollection.doc(userId).set(userData, SetOptions(merge: true));
    } catch (e) {
      print('Error saving user data: $e');
      rethrow;
    }
  }

  /// Lấy thông tin user từ Firestore
  Future<Map<String, dynamic>?> getUserData(String userId) async {
    try {
      final doc = await usersCollection.doc(userId).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }

  /// Cập nhật thông tin user
  Future<void> updateUserData({
    required String userId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await usersCollection.doc(userId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating user data: $e');
      rethrow;
    }
  }

  // ========== VOCABULARY MANAGEMENT ==========

  /// Lưu vocabulary vào Firestore
  Future<void> saveVocabulary({
    required String word,
    required String meaning,
    String? category,
    String? example,
    String? pronunciation,
  }) async {
    try {
      final vocabData = {
        'word': word,
        'meaning': meaning,
        'category': category ?? '',
        'example': example ?? '',
        'pronunciation': pronunciation ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await vocabulariesCollection.add(vocabData);
    } catch (e) {
      print('Error saving vocabulary: $e');
      rethrow;
    }
  }

  /// Lấy danh sách vocabularies từ Firestore
  Future<List<Map<String, dynamic>>> getVocabularies({
    String? category,
    int? limit,
  }) async {
    try {
      Query query = vocabulariesCollection;

      if (category != null && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }

      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.orderBy('createdAt', descending: true).get();
      return snapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data() as Map<String, dynamic>,
      }).toList();
    } catch (e) {
      print('Error getting vocabularies: $e');
      return [];
    }
  }

  /// Stream vocabularies (real-time updates)
  Stream<List<Map<String, dynamic>>> vocabulariesStream({
    String? category,
  }) {
    Query query = vocabulariesCollection;

    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }

    return query.orderBy('createdAt', descending: true).snapshots().map(
      (snapshot) {
        return snapshot.docs.map((doc) => {
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        }).toList();
      },
    );
  }

  // ========== PROGRESS MANAGEMENT ==========

  /// Lưu tiến độ học tập của user
  Future<void> saveProgress({
    required String userId,
    required String vocabularyId,
    required String word,
    int? score,
    bool? isCompleted,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final progressData = {
        'userId': userId,
        'vocabularyId': vocabularyId,
        'word': word,
        'score': score ?? 0,
        'isCompleted': isCompleted ?? false,
        'lastPracticedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        ...?additionalData,
      };

      await progressCollection
          .doc('${userId}_$vocabularyId')
          .set(progressData, SetOptions(merge: true));
    } catch (e) {
      print('Error saving progress: $e');
      rethrow;
    }
  }

  /// Lấy tiến độ học tập của user
  Future<List<Map<String, dynamic>>> getUserProgress(String userId) async {
    try {
      final snapshot = await progressCollection
          .where('userId', isEqualTo: userId)
          .orderBy('lastPracticedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data() as Map<String, dynamic>,
      }).toList();
    } catch (e) {
      print('Error getting user progress: $e');
      return [];
    }
  }

  /// Stream progress (real-time updates)
  Stream<List<Map<String, dynamic>>> progressStream(String userId) {
    return progressCollection
        .where('userId', isEqualTo: userId)
        .orderBy('lastPracticedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) {
            return snapshot.docs.map((doc) => {
              'id': doc.id,
              ...doc.data() as Map<String, dynamic>,
            }).toList();
          },
        );
  }

  // ========== ACHIEVEMENTS MANAGEMENT ==========

  /// Lưu achievement của user
  Future<void> saveAchievement({
    required String userId,
    required String achievementId,
    required String title,
    required String description,
    String? icon,
  }) async {
    try {
      final achievementData = {
        'userId': userId,
        'achievementId': achievementId,
        'title': title,
        'description': description,
        'icon': icon ?? '',
        'unlockedAt': FieldValue.serverTimestamp(),
      };

      await achievementsCollection
          .doc('${userId}_$achievementId')
          .set(achievementData, SetOptions(merge: true));
    } catch (e) {
      print('Error saving achievement: $e');
      rethrow;
    }
  }

  /// Lấy achievements của user
  Future<List<Map<String, dynamic>>> getUserAchievements(String userId) async {
    try {
      final snapshot = await achievementsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('unlockedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data() as Map<String, dynamic>,
      }).toList();
    } catch (e) {
      print('Error getting user achievements: $e');
      return [];
    }
  }

  // ========== CATEGORIES MANAGEMENT ==========

  /// Lưu category vào Firestore
  Future<void> saveCategory({
    required String id,
    required String name,
    required String icon,
    int wordCount = 0,
    String? colorHex,
  }) async {
    try {
      final categoryData = {
        'id': id,
        'name': name,
        'icon': icon,
        'wordCount': wordCount,
        'colorHex': colorHex ?? '#000000',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await categoriesCollection.doc(id).set(categoryData, SetOptions(merge: true));
    } catch (e) {
      print('Error saving category: $e');
      rethrow;
    }
  }

  /// Lấy tất cả categories
  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      final snapshot = await categoriesCollection.orderBy('name').get();
      return snapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data() as Map<String, dynamic>,
      }).toList();
    } catch (e) {
      print('Error getting categories: $e');
      return [];
    }
  }

  /// Stream categories (real-time updates)
  Stream<List<Map<String, dynamic>>> categoriesStream() {
    return categoriesCollection.orderBy('name').snapshots().map(
      (snapshot) {
        return snapshot.docs.map((doc) => {
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        }).toList();
      },
    );
  }

  /// Cập nhật số lượng từ vựng trong category
  Future<void> updateCategoryWordCount(String categoryId, int wordCount) async {
    try {
      await categoriesCollection.doc(categoryId).update({
        'wordCount': wordCount,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating category word count: $e');
      rethrow;
    }
  }

  // ========== SEED DATA METHODS ==========

  /// Seed categories vào Firestore
  Future<void> seedCategories(List<Map<String, dynamic>> categories) async {
    try {
      final batch = _firestore.batch();
      int count = 0;

      for (var category in categories) {
        final docRef = categoriesCollection.doc(category['id'] as String);
        batch.set(docRef, {
          ...category,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        count++;

        // Firestore batch limit is 500, commit every 400 to be safe
        if (count % 400 == 0) {
          await batch.commit();
          print('Committed batch of categories: $count');
        }
      }

      if (count % 400 != 0) {
        await batch.commit();
      }

      print('Successfully seeded ${categories.length} categories');
    } catch (e) {
      print('Error seeding categories: $e');
      rethrow;
    }
  }

  /// Seed vocabularies vào Firestore
  Future<void> seedVocabularies(List<Map<String, dynamic>> vocabularies) async {
    try {
      final batch = _firestore.batch();
      int count = 0;
      Map<String, int> categoryCounts = {};

      for (var vocab in vocabularies) {
        final docRef = vocabulariesCollection.doc();
        batch.set(docRef, {
          ...vocab,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        count++;

        // Count vocabularies per category
        final category = vocab['category'] as String?;
        if (category != null) {
          categoryCounts[category] = (categoryCounts[category] ?? 0) + 1;
        }

        // Firestore batch limit is 500, commit every 400 to be safe
        if (count % 400 == 0) {
          await batch.commit();
          print('Committed batch of vocabularies: $count');
        }
      }

      if (count % 400 != 0) {
        await batch.commit();
      }

      // Update word counts in categories
      for (var entry in categoryCounts.entries) {
        await updateCategoryWordCount(entry.key, entry.value);
      }

      print('Successfully seeded ${vocabularies.length} vocabularies');
    } catch (e) {
      print('Error seeding vocabularies: $e');
      rethrow;
    }
  }

  /// Seed tất cả data (categories và vocabularies)
  Future<void> seedAllData({
    required List<Map<String, dynamic>> categories,
    required List<Map<String, dynamic>> vocabularies,
  }) async {
    try {
      print('Starting to seed data...');
      
      // Seed categories first
      await seedCategories(categories);
      
      // Then seed vocabularies
      await seedVocabularies(vocabularies);
      
      print('Successfully seeded all data!');
    } catch (e) {
      print('Error seeding all data: $e');
      rethrow;
    }
  }

  // ========== UTILITY METHODS ==========

  /// Xóa document
  Future<void> deleteDocument(String collection, String documentId) async {
    try {
      await _firestore.collection(collection).doc(documentId).delete();
    } catch (e) {
      print('Error deleting document: $e');
      rethrow;
    }
  }

  /// Batch write operations
  Future<void> batchWrite(List<Map<String, dynamic>> operations) async {
    try {
      final batch = _firestore.batch();

      for (var operation in operations) {
        final collection = operation['collection'] as String;
        final docId = operation['docId'] as String?;
        final data = operation['data'] as Map<String, dynamic>;
        final isUpdate = operation['isUpdate'] as bool? ?? false;

        final docRef = docId != null
            ? _firestore.collection(collection).doc(docId)
            : _firestore.collection(collection).doc();

        
        if (isUpdate) {
          batch.update(docRef, data);
        } else {
          batch.set(docRef, data, SetOptions(merge: true));
        }
      }

      await batch.commit();
    } catch (e) {
      print('Error in batch write: $e');
      rethrow;
    }
  }
}

