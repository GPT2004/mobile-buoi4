import 'package:cloud_firestore/cloud_firestore.dart';

class DataService {
  final _db = FirebaseFirestore.instance;

  // Users
  Stream<DocumentSnapshot<Map<String, dynamic>>> userStream(String uid) {
    return _db.collection('users').doc(uid).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> usersStream() {
    return _db.collection('users').orderBy('name').snapshots();
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
  }

  // Books
  Stream<QuerySnapshot<Map<String, dynamic>>> booksStream() {
    return _db.collection('books').orderBy('title').snapshots();
  }

  Future<void> addBook(Map<String, dynamic> data) async {
    await _db.collection('books').add(data);
  }

  Future<void> updateBook(String id, Map<String, dynamic> data) async {
    await _db.collection('books').doc(id).update(data);
  }

  // Loans
  Stream<QuerySnapshot<Map<String, dynamic>>> loansStream(String userId) {
    if (userId.isEmpty) {
      // For librarians: get all loans
      return _db.collection('loans').snapshots();
    }
    // For users: get their loans
    return _db.collection('loans')
        .where('userId', isEqualTo: userId)
        .snapshots();
  }

  Future<void> addLoan(Map<String, dynamic> data) async {
    await _db.collection('loans').add(data);
  }

  Future<void> updateLoan(String id, Map<String, dynamic> data) async {
    await _db.collection('loans').doc(id).update(data);
  }

  // Notifications
  Stream<QuerySnapshot<Map<String, dynamic>>> notificationsStream(String userId) {
    // Simple query without orderBy to avoid composite index requirement
    return _db.collection('notifications')
        .where('targetUserId', isEqualTo: userId)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> notificationsSentStream(String userId) {
    // Simple query without orderBy to avoid composite index requirement
    return _db.collection('notifications')
        .where('senderId', isEqualTo: userId)
        .snapshots();
  }

  Future<void> addNotification(Map<String, dynamic> data) async {
    await _db.collection('notifications').add(data);
  }
}