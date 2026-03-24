import 'package:flutter/material.dart';

class FilterBar extends StatelessWidget {
  final String status;
  final String category;
  final TextEditingController searchController;
  final VoidCallback onApply;
  final ValueChanged<String?> onStatusChanged;
  final ValueChanged<String?> onCategoryChanged;

  const FilterBar({
    super.key,
    required this.status,
    required this.category,
    required this.searchController,
    required this.onApply,
    required this.onStatusChanged,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: 'Поиск по тегу',
                suffixIcon: IconButton(
                  onPressed: onApply,
                  icon: const Icon(Icons.search),
                ),
              ),
              onSubmitted: (_) => onApply(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: status,
                    decoration: const InputDecoration(labelText: 'Статус'),
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('all')),
                      DropdownMenuItem(value: 'open', child: Text('open')),
                      DropdownMenuItem(value: 'done', child: Text('done')),
                    ],
                    onChanged: onStatusChanged,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: category,
                    decoration: const InputDecoration(labelText: 'Категория'),
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('all')),
                      DropdownMenuItem(value: 'study', child: Text('study')),
                      DropdownMenuItem(value: 'work', child: Text('work')),
                      DropdownMenuItem(value: 'home', child: Text('home')),
                      DropdownMenuItem(value: 'other', child: Text('other')),
                    ],
                    onChanged: onCategoryChanged,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: onApply,
                child: const Text('Применить'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}