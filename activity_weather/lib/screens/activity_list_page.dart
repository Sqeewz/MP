import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/activity_database.dart';
import '../data/activity_repository.dart';
import 'activity_detail_page.dart';
import 'activity_form_page.dart';

class ActivityListPage extends StatefulWidget {
  const ActivityListPage({super.key});

  @override
  State<ActivityListPage> createState() => _ActivityListPageState();
}

class _ActivityListPageState extends State<ActivityListPage> {
  Database? _db;
  List<Map<String, Object?>> _activities = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initAndLoad();
  }

  @override
  void dispose() {
    _db?.close();
    super.dispose();
  }

  String? get _currentUserId => Supabase.instance.client.auth.currentUser?.id;

  Future<void> _initAndLoad() async {
    _db ??= await openActivityDatabase();
    await _loadActivities();
  }

  Future<void> _loadActivities() async {
    final uid = _currentUserId;
    if (_db == null || uid == null) {
      if (!mounted) return;
      setState(() {
        _activities = [];
        _isLoading = false;
      });
      return;
    }

    final rows = await listActivities(_db!, uid);
    if (!mounted) return;
    setState(() {
      _activities = rows;
      _isLoading = false;
    });
  }

  Future<void> _addActivity() async {
    final uid = _currentUserId;
    if (_db == null || uid == null) return;

    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (context) => const ActivityFormPage()),
    );

    if (result != null) {
      final detail = result['detail'] ?? '';
      final category = detail.contains(' - ')
          ? detail.split(' - ').first
          : (detail.isNotEmpty ? detail : 'ทั่วไป');

      await createActivity(
        _db!,
        {
          'title': result['title'] ?? '',
          'category': category,
          'started_at': result['date'] ?? DateTime.now().toIso8601String(),
          'note': detail,
        },
        uid,
      );
      await _loadActivities();
    }
  }

  void _editActivity(BuildContext context, Map<String, Object?> activity) {
    final uid = _currentUserId;
    final id = activity['id'] as int?;
    if (_db == null || uid == null || id == null) return;

    final controller = TextEditingController(
      text: activity['title']?.toString() ?? '',
    );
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
              onPressed: () async {
                final newTitle = controller.text.trim();
                if (newTitle.isNotEmpty) {
                  await updateActivity(
                    _db!,
                    id,
                    {'title': newTitle},
                    uid,
                  );
                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }
                  await _loadActivities();
                }
              },
              child: const Text('บันทึก'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteActivity(int id) async {
    final uid = _currentUserId;
    if (_db == null || uid == null) return;

    await deleteActivity(_db!, id, uid);
    await _loadActivities();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('รายการกิจกรรม'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'ออกจากระบบ',
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              await _loadActivities();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _activities.isEmpty
              ? const Center(
                  child: Text(
                    'ยังไม่มีรายการ',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  itemCount: _activities.length,
                  itemBuilder: (context, index) {
                    final activity = _activities[index];
                    final id = activity['id'] as int;
                    final title = activity['title']?.toString() ?? '';
                    final startedAt = activity['started_at']?.toString() ?? '';
                    final note = activity['note']?.toString() ?? '';

                    return ListTile(
                      title: Text(
                        title,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      subtitle: note.isNotEmpty ? Text(note) : null,
                      onTap: () {
                        Navigator.push<void>(
                          context,
                          MaterialPageRoute<void>(
                            builder: (context) => ActivityDetailPage(
                              activity: {
                                'title': title,
                                'date': startedAt,
                                'detail': note,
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
                            onPressed: () => _deleteActivity(id),
                          ),
                        ],
                      ),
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
