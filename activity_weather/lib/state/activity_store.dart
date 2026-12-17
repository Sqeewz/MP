import 'package:flutter/foundation.dart';

class Activity {
  final String id;
  final String title;
  final String date;
  final String detail;

  Activity({
    required this.id,
    required this.title,
    this.date = '',
    this.detail = '',
  });

  Activity copyWith({
    String? id,
    String? title,
    String? date,
    String? detail,
  }) {
    return Activity(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      detail: detail ?? this.detail,
    );
  }
}

class ActivityStore extends ChangeNotifier {
  // 1. เก็บ List<Activity> ใน ActivityStore เริ่มจากว่าง และให้อ่านได้โดยแก้ตรง ๆ ไม่ได้
  final List<Activity> _activities = [];

  // อ่านรายการ (Read): ให้อ่านได้โดยแก้ตรง ๆ ไม่ได้ (Unmodifiable)
  List<Activity> get activities => List.unmodifiable(_activities);

  // 2. เพิ่มรายการ (Create)
  void add(Activity activity) {
    _activities.insert(0, activity);
    notifyListeners();
  }

  // 3. แก้ไขรายการ (Update) โดยใช้ id ระบุรายการที่เลือก
  void update(String id, Activity updated) {
    final index = _activities.indexWhere((item) => item.id == id);
    if (index != -1) {
      _activities[index] = updated;
      notifyListeners();
    }
  }

  void updateTitle(String id, String newTitle) {
    final index = _activities.indexWhere((item) => item.id == id);
    if (index != -1) {
      _activities[index] = _activities[index].copyWith(title: newTitle);
      notifyListeners();
    }
  }

  // 3. ลบรายการ (Delete) โดยใช้ id ระบุรายการที่เลือก
  void delete(String id) {
    _activities.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  // คงโค้ด Act 1 เดิม
  Future<String> fakeSubmit({required bool fail}) async {
    await Future.delayed(const Duration(seconds: 1));
    if (fail) {
      throw Exception('บันทึกผิดพลาด: เกิดข้อผิดพลาดจากระบบจำลอง');
    }
    return 'บันทึกสำเร็จ';
  }
}
