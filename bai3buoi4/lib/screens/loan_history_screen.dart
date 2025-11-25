import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/data_service.dart';
import '../services/auth_service.dart';

class LoanHistoryScreen extends StatelessWidget {
  const LoanHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dataService = context.read<DataService>();
    final auth = context.watch<AuthService>();
    final userId = auth.currentUser!.uid;
    final isLibrarian = auth.userRole == 'librarian';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử mượn sách'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: dataService.loansStream(isLibrarian ? '' : userId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final loans = snapshot.data!.docs;
          if (loans.isEmpty) {
            return const Center(child: Text('Không có lịch sử mượn sách.'));
          }
          return ListView.builder(
            itemCount: loans.length,
            itemBuilder: (context, index) {
              final loan = loans[index];
              final data = loan.data() as Map<String, dynamic>;
              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance.collection('books').doc(data['bookId']).get(),
                builder: (context, bookSnapshot) {
                  if (!bookSnapshot.hasData) {
                    return const ListTile(title: Text('Đang tải...'));
                  }
                  final bookData = bookSnapshot.data!.data() as Map<String, dynamic>;
                  final borrowDate = (data['borrowDate'] as Timestamp?)?.toDate();
                  final returnDate = (data['returnDate'] as Timestamp?)?.toDate();
                  return Card(
                    child: ListTile(
                      title: Text(bookData['title'] ?? 'Không có tiêu đề'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Ngày mượn: ${borrowDate?.toLocal().toString().split(' ')[0] ?? 'N/A'}'),
                          if (returnDate != null)
                            Text('Ngày trả: ${returnDate.toLocal().toString().split(' ')[0]}'),
                          Text('Trạng thái: ${returnDate == null ? 'Đang mượn' : 'Đã trả'}'),
                        ],
                      ),
                      trailing: isLibrarian && returnDate == null
                          ? ElevatedButton(
                              onPressed: () async {
                                // Return book
                                await dataService.updateLoan(loan.id, {
                                  'returnDate': FieldValue.serverTimestamp(),
                                });
                                // Update book availability
                                await dataService.updateBook(data['bookId'], {'available': true});
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Đã trả sách thành công!')),
                                );
                              },
                              child: const Text('Trả sách'),
                            )
                          : null,
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}