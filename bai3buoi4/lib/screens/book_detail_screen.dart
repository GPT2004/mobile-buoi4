import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/data_service.dart';
import '../services/auth_service.dart';

class BookDetailScreen extends StatelessWidget {
  final String bookId;

  const BookDetailScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context) {
    final dataService = context.read<DataService>();
    final auth = context.watch<AuthService>();
    final isLibrarian = auth.userRole == 'librarian';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết sách'),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('books').doc(bookId).get(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Sách không tồn tại.'));
          }
          final data = snapshot.data!.data() as Map<String, dynamic>;
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (data['coverUrl'] != null)
                  Center(
                    child: Image.network(data['coverUrl'], height: 200, fit: BoxFit.cover),
                  ),
                const SizedBox(height: 16),
                Text(
                  data['title'] ?? 'Không có tiêu đề',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tác giả: ${data['author'] ?? 'Không có'}',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  'Mô tả: ${data['description'] ?? 'Không có'}',
                ),
                const SizedBox(height: 8),
                Text(
                  'Trạng thái: ${data['available'] == true ? 'Còn sách' : 'Hết sách'}',
                  style: TextStyle(
                    color: data['available'] == true ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (!isLibrarian && data['available'] == true)
                  ElevatedButton(
                    onPressed: () async {
                      // Borrow book
                      await dataService.addLoan({
                        'bookId': bookId,
                        'userId': auth.currentUser!.uid,
                        'borrowDate': FieldValue.serverTimestamp(),
                        'returnDate': null,
                      });
                      // Update book availability
                      await dataService.updateBook(bookId, {'available': false});
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Đã mượn sách thành công!')),
                      );
                      Navigator.pop(context);
                    },
                    child: const Text('Mượn sách'),
                  ),
                if (isLibrarian)
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          // Edit book - for simplicity, navigate to manage screen or implement edit
                          // For now, just show snackbar
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Chức năng sửa sách chưa triển khai')),
                          );
                        },
                        child: const Text('Sửa'),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: () async {
                          // Delete book
                          await FirebaseFirestore.instance.collection('books').doc(bookId).delete();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Đã xóa sách!')),
                          );
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                        child: const Text('Xóa'),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}