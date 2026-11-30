# Act 2 — สร้าง Store สำหรับรายการกิจกรรม (Week 4)

## 1. โค้ด Store สำหรับรายการกิจกรรม (`lib/state/activity_store.dart`)

### 1.1 โมเดล `Activity`
```dart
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
```

### 1.2 คลาส `ActivityStore` พร้อมฟังก์ชัน CRUD และ `notifyListeners()`
```dart
class ActivityStore extends ChangeNotifier {
  // 1. เก็บ List<Activity> เริ่มจากรายการว่าง และให้อ่านได้โดยแก้ตรง ๆ ไม่ได้
  final List<Activity> _activities = [];

  // อ่านรายการ (Read): Unmodifiable list
  List<Activity> get activities => List.unmodifiable(_activities);

  // 2. เพิ่มรายการ (Create)
  void add(Activity activity) {
    _activities.add(activity);
    notifyListeners();
  }

  // 3. แก้ไขรายการ (Update) โดยใช้ id ระบุรายการที่เลือก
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
```

---

## 2. โค้ดเชื่อมหน้ารายการด้วย `ListenableBuilder` (`lib/screens/activity_list_page.dart`)

```dart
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
          title: Text(activity.title),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: () => _editActivity(context, activity),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _store.delete(activity.id),
              ),
            ],
          ),
        );
      },
    );
  },
)
```

---

## 3. ลำดับผลการทดสอบทั้ง 4 ขั้นตอน (ตามข้อกำหนดสไลด์)

| ขั้นตอน | การกระทำ | สิ่งที่แสดงบนหน้าจอ | ผลลัพธ์ |
|---|---|---|---|
| 1. รายการว่าง | เริ่มต้นรันแอป (Store ว่าง) | หัวข้อ "รายการกิจกรรม", ข้อความ "ยังไม่มีรายการ", ปุ่ม "เพิ่มกิจกรรม" | ตรงตามเงื่อนไข |
| 2. เพิ่ม 2 รายการ | กดปุ่มเพิ่มกิจกรรม 2 ครั้ง<br>1. "เดินเล่น"<br>2. "อ่านหนังสือ" | แสดง 2 รายการ:<br>1. เดินเล่น<br>2. อ่านหนังสือ | ตรงตามเงื่อนไข |
| 3. แก้ไขรายการแรก | กดแก้ไขที่รายการแรก เปลี่ยนชื่อเป็น "เดินเล่นในสวน" | แสดง 2 รายการ:<br>1. เดินเล่นในสวน<br>2. อ่านหนังสือ | ตรงตามเงื่อนไข |
| 4. ลบรายการที่สอง | กดลบที่รายการ "อ่านหนังสือ" | เหลือเพียง 1 รายการ:<br>1. เดินเล่นในสวน | ตรงตามเงื่อนไข |
