import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task_model.dart';

class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _tasksRef =>
      _firestore.collection('tasks');

  String get _uid => _auth.currentUser!.uid;

  Future<void> addTask({
    required String title,
    required String description,
    required String status,
    required String category,
    required List<String> tags,
  }) async {
    final now = FieldValue.serverTimestamp();

    await _tasksRef.add({
      'uid': _uid,
      'title': title,
      'description': description,
      'status': status,
      'category': category,
      'tags': tags,
      'createdAt': now,
      'updatedAt': now,
    });
  }

  Future<void> updateTask({
    required String id,
    required String title,
    required String description,
    required String status,
    required String category,
    required List<String> tags,
  }) async {
    await _tasksRef.doc(id).update({
      'title': title,
      'description': description,
      'status': status,
      'category': category,
      'tags': tags,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteTask(String id) async {
    await _tasksRef.doc(id).delete();
  }

  Stream<List<TaskModel>> watchTasks({
    String? status,
    String? category,
    String? tag,
    int limit = 10,
  }) {
    Query<Map<String, dynamic>> query = _tasksRef
        .where('uid', isEqualTo: _uid)
        .orderBy('createdAt', descending: true)
        .limit(limit);

    if (status != null && status != 'all') {
      query = query.where('status', isEqualTo: status);
    }

    if (category != null && category != 'all') {
      query = query.where('category', isEqualTo: category);
    }

    if (tag != null && tag.trim().isNotEmpty) {
      query = query.where('tags', arrayContains: tag.trim().toLowerCase());
    }

    return query.snapshots().map(
      (snapshot) => snapshot.docs.map(TaskModel.fromDoc).toList(),
    );
  }

  Future<QuerySnapshot<Map<String, dynamic>>> getTasksPage({
    String? status,
    String? category,
    String? tag,
    int limit = 10,
    DocumentSnapshot? lastDoc,
  }) async {
    Query<Map<String, dynamic>> query = _tasksRef
        .where('uid', isEqualTo: _uid)
        .orderBy('createdAt', descending: true)
        .limit(limit);

    if (status != null && status != 'all') {
      query = query.where('status', isEqualTo: status);
    }

    if (category != null && category != 'all') {
      query = query.where('category', isEqualTo: category);
    }

    if (tag != null && tag.trim().isNotEmpty) {
      query = query.where('tags', arrayContains: tag.trim().toLowerCase());
    }

    if (lastDoc != null) {
      query = query.startAfterDocument(lastDoc);
    }

    return await query.get();
  }
}