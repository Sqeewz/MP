import 'package:flutter/material.dart';

import '../state/activity_store.dart';
import 'activity_detail_page.dart';
import 'activity_form_page.dart';

class ActivityListPage extends StatefulWidget {
  final ActivityStore? store;
  const ActivityListPage({super.key, this.store});

  @override
  State<ActivityListPage> createState() => _ActivityListPageState();
}

class _ActivityListPageState extends State<ActivityListPage> {
  late final ActivityStore _store;

  @override
  void initState() {
    super.initState();
    _store = widget.store ?? ActivityStore();
  }

  Future<void> _addActivity() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (context) => const ActivityFormPage()),
    );

    if (result != null) {
      final newActivity = Activity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: result['title'] ?? '',
        date: result['date'] ?? '',
        detail: result['detail'] ?? '',
      );
      _store.add(newActivity);
    }
  }

  void _editActivity(BuildContext context, Activity activity) {
    final controller = TextEditingController(text: activity.title);
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('แก้ไขรายการกิจกรรม'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'ชื่อกิจกรรม',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('ยกเลิก'),
            ),
            ElevatedButton(
              onPressed: () {
                final newTitle = controller.text.trim();
                if (newTitle.isNotEmpty) {
                  _store.updateTitle(activity.id, newTitle);
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('บันทึก'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('รายการกิจกรรม'),
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, child) {
          final activities = _store.activities;

          if (activities.isEmpty) {
            return const Center(
              child: Text(
                'ยังไม่มีรายการ',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            itemCount: activities.length,
            itemBuilder: (context, index) {
              final activity = activities[index];
              return ListTile(
                title: Text(
                  activity.title,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: activity.detail.isNotEmpty
                    ? Text(activity.detail)
                    : null,
                onTap: () {
                  Navigator.push<void>(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => ActivityDetailPage(
                        activity: {
                          'title': activity.title,
                          'date': activity.date,
                          'detail': activity.detail,
                        },
                      ),
                    ),
                  );
                },
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      tooltip: 'แก้ไข',
                      onPressed: () => _editActivity(context, activity),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      tooltip: 'ลบ',
                      onPressed: () => _store.delete(activity.id),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addActivity,
        icon: const Icon(Icons.add),
        label: const Text('เพิ่มกิจกรรม'),
      ),
    );
  }
}
