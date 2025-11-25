
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/expense.dart';

class TransactionService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> userTransactionsRef(String uid) {
    // store each user's transactions under collection: users/{uid}/transactions
    return _db.collection('users').doc(uid).collection('transactions');
  }

  Stream<List<Expense>> streamTransactions(String uid) {
    return userTransactionsRef(uid)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Expense.fromMap(d.data(), id: d.id)).toList());
  }

  Future<void> addTransaction(String uid, Expense e) async {
    await userTransactionsRef(uid).add(e.toMap());
  }

  Future<void> deleteTransaction(String uid, String id) async {
    await userTransactionsRef(uid).doc(id).delete();
  }
}
