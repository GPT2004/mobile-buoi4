import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/data_service.dart';
import '../services/auth_service.dart';
import 'book_detail_screen.dart';
import 'manage_books_screen.dart';

class BookListScreen extends StatefulWidget {
  const BookListScreen({super.key});

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() {
      setState(() => _searchQuery = _searchCtrl.text.toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dataService = context.read<DataService>();
    final auth = context.watch<AuthService>();
    final isLibrarian = auth.userRole == 'librarian';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách sách'),
        actions: [
          if (isLibrarian)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                // Navigate to add book screen
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ManageBooksScreen()),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(
                labelText: 'Tìm kiếm sách',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: dataService.booksStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Lỗi: ${snapshot.error}'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final books = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final title = (data['title'] ?? '').toLowerCase();
                  final author = (data['author'] ?? '').toLowerCase();
                  return title.contains(_searchQuery) || author.contains(_searchQuery);
                }).toList();
                if (books.isEmpty) {
                  return const Center(child: Text('Không có sách nào.'));
                }
                return ListView.builder(
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final book = books[index];
                    final data = book.data() as Map<String, dynamic>;
                    return Card(
                      child: ListTile(
                        leading: data['coverUrl'] != null
                            ? Image.network(data['coverUrl'], width: 50, height: 70, fit: BoxFit.cover)
                            : const Icon(Icons.book, size: 50),
                        title: Text(data['title'] ?? 'Không có tiêu đề'),
                        subtitle: Text(data['author'] ?? 'Không có tác giả'),
                        trailing: Text(data['available'] == true ? 'Còn' : 'Hết'),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BookDetailScreen(bookId: book.id),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}