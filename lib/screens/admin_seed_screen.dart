import 'package:flutter/material.dart';
import '../services/seed_data_service.dart';

class AdminSeedScreen extends StatefulWidget {
  const AdminSeedScreen({super.key});

  @override
  State<AdminSeedScreen> createState() => _AdminSeedScreenState();
}

class _AdminSeedScreenState extends State<AdminSeedScreen> {
  final _seedDataService = SeedDataService();
  bool _isLoading = false;
  String _statusMessage = '';
  Map<String, int> _existingData = {'categories': 0, 'vocabularies': 0};

  @override
  void initState() {
    super.initState();
    _checkExistingData();
  }

  Future<void> _checkExistingData() async {
    final data = await _seedDataService.checkExistingData();
    setState(() {
      _existingData = data;
    });
  }

  Future<void> _seedAllData() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Đang import data...';
    });

    final success = await _seedDataService.seedAllData();

    setState(() {
      _isLoading = false;
      _statusMessage = success
          ? '✅ Import thành công!'
          : '❌ Import thất bại. Vui lòng kiểm tra console.';
    });

    if (success) {
      await _checkExistingData();
    }
  }

  Future<void> _seedCategoriesOnly() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Đang import categories...';
    });

    final success = await _seedDataService.seedCategoriesOnly();

    setState(() {
      _isLoading = false;
      _statusMessage = success
          ? '✅ Import categories thành công!'
          : '❌ Import thất bại. Vui lòng kiểm tra console.';
    });

    if (success) {
      await _checkExistingData();
    }
  }

  Future<void> _seedVocabulariesOnly() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Đang import vocabularies...';
    });

    final success = await _seedDataService.seedVocabulariesOnly();

    setState(() {
      _isLoading = false;
      _statusMessage = success
          ? '✅ Import vocabularies thành công!'
          : '❌ Import thất bại. Vui lòng kiểm tra console.';
    });

    if (success) {
      await _checkExistingData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin - Seed Data'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Existing data info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Data hiện tại trong Firestore:',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Categories: ${_existingData['categories']}'),
                    Text('Vocabularies: ${_existingData['vocabularies']}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Status message
            if (_statusMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _statusMessage.contains('✅')
                      ? Colors.green.shade100
                      : Colors.red.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _statusMessage,
                  style: TextStyle(
                    color: _statusMessage.contains('✅')
                        ? Colors.green.shade900
                        : Colors.red.shade900,
                  ),
                ),
              ),
            if (_statusMessage.isNotEmpty) const SizedBox(height: 24),

            // Seed all data button
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _seedAllData,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload),
              label: const Text('Import Tất Cả (Categories + Vocabularies)'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),

            // Seed categories only
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _seedCategoriesOnly,
              icon: const Icon(Icons.category),
              label: const Text('Import Chỉ Categories'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 12),

            // Seed vocabularies only
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _seedVocabulariesOnly,
              icon: const Icon(Icons.book),
              label: const Text('Import Chỉ Vocabularies'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 24),

            // Info card
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info, color: Colors.blue.shade700),
                        const SizedBox(width: 8),
                        Text(
                          'Thông tin',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '• Import sẽ thêm data mới vào Firestore\n'
                      '• Nếu đã có data, sẽ được merge (không bị trùng)\n'
                      '• Kiểm tra console để xem chi tiết quá trình import\n'
                      '• Đảm bảo đã kết nối internet và Firebase đã được cấu hình',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}



