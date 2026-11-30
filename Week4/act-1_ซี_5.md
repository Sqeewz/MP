# Act 1 — ออกแบบลำดับและจำลองผล (Week 4)

## 1. ลำดับการทำงาน (Flowchart ตามการออกแบบ)

```mermaid
flowchart TD
    Step1["1. กดบันทึก (Submit)"] --> Step2{"2. ตรวจข้อมูล (Validate)"}
    Step2 -- ไม่ผ่าน (ค่าว่าง) --> Step2Fail["แจ้งเตือน: กรอกข้อมูลไม่ครบ"]
    Step2 -- ผ่าน --> Step3["3. กำลังรอ (Loading)<br>Future.delayed 1 วินาที"]
    Step3 --> Step4{"เงื่อนไขจำลอง<br>สำเร็จหรือไม่?"}
    Step4 -- สำเร็จ (fail = false) --> Step4A["4A. สำเร็จ (Success)<br>แสดงผลบันทึกสำเร็จ"]
    Step4 -- ผิดพลาด (fail = true) --> Step4B["4B. ผิดพลาด (Error)<br>แสดงข้อความข้อผิดพลาดที่กำหนดเอง"]
```

---

## 2. โค้ดโปรเจกต์

### 2.1 โค้ดส่วน Store (`lib/state/activity_store.dart`)
*เพิ่มฟังก์ชัน `fakeSubmit({required bool fail})` ใน `ActivityStore`:*
```dart
  /// จำลองการส่งข้อมูล (Mock) รอ 1 วินาที โดยไม่บันทึกข้อมูลจริง
  /// - [fail] = false -> สำเร็จ
  /// - [fail] = true -> ผิดพลาด (โยน Exception)
  Future<String> fakeSubmit({required bool fail}) async {
    await Future.delayed(const Duration(seconds: 1));
    if (fail) {
      throw Exception('บันทึกผิดพลาด: เกิดข้อผิดพลาดจากระบบจำลอง');
    }
    return 'บันทึกสำเร็จ';
  }
```

### 2.2 โค้ดส่วนเรียกทดลอง (`lib/act1_demo.dart`)
*เรียก `fakeSubmit` ทั้ง 2 กรณี:*
```dart
  // ทดสอบกรณี 1: fail = false (สำเร็จ)
  try {
    debugPrint('ทดสอบกรณีที่ 1: กำลังเรียก fakeSubmit(fail: false)...');
    final result = await store.fakeSubmit(fail: false);
    debugPrint('ผลลัพธ์: $result -> สำเร็จ (fail=false)');
  } catch (e) {
    debugPrint('ผลลัพธ์: $e');
  }

  // ทดสอบกรณี 2: fail = true (ผิดพลาด)
  try {
    debugPrint('ทดสอบกรณีที่ 2: กำลังเรียก fakeSubmit(fail: true)...');
    final result = await store.fakeSubmit(fail: true);
    debugPrint('ผลลัพธ์: $result');
  } catch (e) {
    debugPrint('ผลลัพธ์: $e -> ผิดพลาด (fail=true)');
  }
```

---

## 3. ผลการทดสอบทั้ง 2 กรณี

### คำสั่งรันผ่าน Terminal / Debug Console:
```bash
flutter run -t lib/act1_demo.dart
```

### ผลลัพธ์ที่แสดงใน Terminal / Debug Console:
```text
=== เริ่มต้นทดสอบ Act 1: fakeSubmit ===
ทดสอบกรณีที่ 1: กำลังเรียก fakeSubmit(fail: false)...
ผลลัพธ์: บันทึกสำเร็จ -> สำเร็จ (fail=false)
ทดสอบกรณีที่ 2: กำลังเรียก fakeSubmit(fail: true)...
ผลลัพธ์: Exception: บันทึกผิดพลาด: เกิดข้อผิดพลาดจากระบบจำลอง -> ผิดพลาด (fail=true)
=== สิ้นสุดการทดสอบ Act 1 ใน Console ===
```

| กรณีที่ | เงื่อนไขจำลอง | สิ่งที่ส่งไป | ผลลัพธ์ที่ได้ | สถานะ |
|---|---|---|---|---|
| 1 | สำเร็จ | `fakeSubmit(fail: false)` | รอ 1 วินาที $\rightarrow$ สำเร็จ คืนค่า `"บันทึกสำเร็จ"` | ผ่าน |
| 2 | ผิดพลาด | `fakeSubmit(fail: true)` | รอ 1 วินาที $\rightarrow$ เกิดข้อผิดพลาด `Exception: บันทึกผิดพลาด: เกิดข้อผิดพลาดจากระบบจำลอง` | ผ่าน |
