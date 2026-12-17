# Act 2 — ตรวจและส่งหลักฐาน (`flutter test`)

## 1. ไฟล์ทดสอบทั้ง 3 ไฟล์ใน `test/`
1. `test/activity_validator_test.dart` — Unit test ตรวจฟังก์ชัน `validateActivityTitle`
2. `test/weather_parser_test.dart` — Unit test ตรวจ `WeatherSnapshot.fromJson`
3. `test/activity_form_test.dart` — Widget test ตรวจหน้าจอ `ActivityFormPage`

---

## 2. คำอธิบาย: `expect` ข้อใดตรวจข้อกำหนดใด

| ไฟล์ทดสอบ | คำสั่ง `expect` | ตรวจข้อกำหนดใด |
|---|---|---|
| `activity_validator_test.dart` | `expect(validateActivityTitle('   '), 'ต้องใส่ชื่อหรือใส่เกิน 60 ตัวอักษร')` | ชื่อกิจกรรมว่าง/มีแต่ช่องว่าง ต้องปฏิเสธและคืนข้อความแจ้งเตือน |
| `activity_validator_test.dart` | `expect(validateActivityTitle('เดินเล่น'), isNull)` | ชื่อกิจกรรมถูกต้อง (1–60 ตัว) ต้องผ่านการตรวจ (`null`) |
| `weather_parser_test.dart` | `expect(result.temperature, 31.5)` / `expect(result.description, 'light rain')` | JSON ข้อมูลอากาศถูกต้อง ต้องแปลงเป็น `WeatherSnapshot` ได้ตรงค่า |
| `weather_parser_test.dart` | `expect(() => WeatherSnapshot.fromJson(malformed), throwsA(isA<FormatException>()))` | JSON ผิดรูปแบบ (ไม่มี `main.temp`) ต้องโยน `FormatException` |
| `activity_form_test.dart` | `expect(find.text('ต้องใส่ชื่อหรือใส่เกิน 60 ตัวอักษร'), findsOneWidget)` | กดบันทึกโดยไม่กรอกชื่อ หน้าจอต้องแสดงข้อความแจ้งเตือนให้กรอกชื่อ |
| `activity_form_test.dart` | `expect(find.text('กรุณาเลือกหมวดหมู่'), findsOneWidget)` | กรอกชื่อถูกต้องแต่ไม่เลือกหมวดหมู่ หน้าจอต้องแจ้งให้เลือกหมวดหมู่ |

---

## 3. ผลการรัน `flutter test`
```powershell
Set-Location "$env:USERPROFILE\MobileApps\activity_weather"
flutter test
```
* **ผลลัพธ์จริง:** `00:06 +8 -1: Some tests failed.`
  - ไฟล์ทดสอบของ Act 2 ทั้ง 3 ไฟล์ (`activity_validator_test.dart`, `weather_parser_test.dart`, `activity_form_test.dart`) **ผ่านทั้งหมด**
  - ที่ไม่ผ่าน 1 รายการคือไฟล์เริ่มต้นจาก template (`test/widget_test.dart: Counter increments smoke test`) เนื่องจากเรียก `MyApp()` โดยยังไม่ได้ `Supabase.initialize()` และไม่มีหน้า Counter เดิมแล้ว

