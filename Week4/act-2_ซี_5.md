# Act 2 — สร้าง Store สำหรับรายการกิจกรรม (Week 4)

## 1. คำตอบทบทวน (สำหรับใส่ลงในภาพหลักฐาน)

### 1. ทำไมหน้ารายการควรอ่านจาก `ActivityStore`?
* **คำตอบ:**
  เพราะ `ActivityStore` ทำหน้าที่เป็นแหล่งข้อมูลกลางเพียงจุดเดียว (Single Source of Truth) ช่วยแยกส่วนเก็บ/จัดการข้อมูลออกจากส่วนแสดงผล UI ทำให้ข้อมูลไม่กระจัดกระจายหรือซ้ำซ้อนกัน หากมีการเพิ่ม แก้ไข หรือลบข้อมูลจากส่วนใดของแอป หน้ารายการที่อ่านจาก Store กลางจะได้รับข้อมูลที่ถูกต้องตรงกันเสมอ และยังป้องกันการแก้ข้อมูลโดยตรงจากภายนอกผ่าน `List.unmodifiable` ด้วย

### 2. `notifyListeners()` ช่วยให้หน้าจอเปลี่ยนอย่างไร?
* **คำตอบ:**
  เมื่อข้อมูลภายใน `ActivityStore` มีการเปลี่ยนแปลง (เช่น หลังเพิ่ม แก้ไข หรือลบ) คำสั่ง `notifyListeners()` จะส่งสัญญาณแจ้งเตือนไปยัง Widget ที่กำลังรอฟังอยู่ (คือ `ListenableBuilder` ในหน้ารายการ) เพื่อสั่งให้สร้างส่วนแสดงรายการใหม่ (rebuild) โดยอัตโนมัติ ทำให้หน้าจออัปเดตข้อมูลล่าสุดทันทีโดยไม่ต้องเรียก `setState()` ด้วยตนเอง

---

## 2. โค้ด Store สำหรับรายการกิจกรรม (`lib/state/activity_store.dart`)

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

---

## 4. ตรวจงานก่อนส่ง (Checklist)
- [x] ว่างเมื่อเริ่ม (`empty`)
- [x] เพิ่มครบ 2 รายการ (`add`)
- [x] แก้ไขเฉพาะรายการแรก (`update`)
- [x] ลบรายการที่สอง (`remove`)
- [x] ตอบคำถามทั้ง 2 ข้อ
- [x] หลักฐานภาพ 1 ไฟล์: `act-2_ซี_5.webp`
