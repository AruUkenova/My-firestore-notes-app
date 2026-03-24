import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String id;
  final String uid;
  final String title;
  final String description;
  final String status;
  final String category;
  final List<String> tags;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  const TaskModel({
    required this.id,
    required this.uid,
    required this.title,
    required this.description,
    required this.status,
    required this.category,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TaskModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};

    return TaskModel(
      id: doc.id,
      uid: data['uid'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      status: data['status'] ?? 'open',
      category: data['category'] ?? 'study',
      tags: List<String>.from(data['tags'] ?? []),
      createdAt: data['createdAt'],
      updatedAt: data['updatedAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'title': title,
      'description': description,
      'status': status,
      'category': category,
      'tags': tags,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}