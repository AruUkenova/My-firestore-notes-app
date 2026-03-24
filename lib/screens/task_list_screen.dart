import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/auth_service.dart';
import '../services/task_service.dart';
import '../widgets/filter_bar.dart';
import '../widgets/task_tile.dart';
import 'task_form_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TaskService _taskService = TaskService();
  final TextEditingController _searchController = TextEditingController();

  String _status = 'all';
  String _category = 'all';
  String _tag = '';

  final List<TaskModel> _pagedTasks = [];
  DocumentSnapshot? _lastDoc;
  bool _isFetchingMore = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadFirstPage();
  }

  Future<void> _loadFirstPage() async {
    setState(() {
      _pagedTasks.clear();
      _lastDoc = null;
      _hasMore = true;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_isFetchingMore || !_hasMore) return;

    setState(() => _isFetchingMore = true);

    try {
      final snapshot = await _taskService.getTasksPage(
        status: _status,
        category: _category,
        tag: _tag,
        limit: 10,
        lastDoc: _lastDoc,
      );

      final docs = snapshot.docs;
      final items = docs.map(TaskModel.fromDoc).toList();

      setState(() {
        _pagedTasks.addAll(items);
        if (docs.isNotEmpty) {
          _lastDoc = docs.last;
        }
        if (docs.length < 10) {
          _hasMore = false;
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка пагинации: $e')),
      );
    } finally {
      if (mounted) setState(() => _isFetchingMore = false);
    }
  }

  void _applyFilters() {
    setState(() {
      _tag = _searchController.text.trim().toLowerCase();
    });
    _loadFirstPage();
  }

  Future<void> _openCreate() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TaskFormScreen()),
    );
    _loadFirstPage();
  }

  Future<void> _openEdit(TaskModel task) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TaskFormScreen(task: task)),
    );
    _loadFirstPage();
  }

  Future<void> _deleteTask(TaskModel task) async {
    try {
      await _taskService.deleteTask(task.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Задача удалена')),
      );
      _loadFirstPage();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка удаления: $e')),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes / Tasks'),
        actions: [
          IconButton(
            onPressed: () async {
              await AuthService().signOut();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreate,
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            FilterBar(
              status: _status,
              category: _category,
              searchController: _searchController,
              onApply: _applyFilters,
              onStatusChanged: (value) {
                setState(() => _status = value ?? 'all');
              },
              onCategoryChanged: (value) {
                setState(() => _category = value ?? 'all');
              },
            ),
            const SizedBox(height: 8),
            Expanded(
              child: StreamBuilder<List<TaskModel>>(
                stream: _taskService.watchTasks(
                  status: _status,
                  category: _category,
                  tag: _tag,
                  limit: 10,
                ),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Ошибка загрузки: ${snapshot.error}'),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting &&
                      _pagedTasks.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final realtimeTasks = snapshot.data ?? [];

                  if (realtimeTasks.isEmpty && _pagedTasks.isEmpty) {
                    return const Center(
                      child: Text('Список пуст. Создайте первую задачу.'),
                    );
                  }

                  return Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          itemCount: _pagedTasks.length,
                          itemBuilder: (context, index) {
                            final task = _pagedTasks[index];
                            return TaskTile(
                              task: task,
                              onEdit: () => _openEdit(task),
                              onDelete: () => _deleteTask(task),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_isFetchingMore)
                        const Padding(
                          padding: EdgeInsets.all(8),
                          child: CircularProgressIndicator(),
                        ),
                      if (!_isFetchingMore && _hasMore)
                        ElevatedButton(
                          onPressed: _loadMore,
                          child: const Text('Загрузить ещё'),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}