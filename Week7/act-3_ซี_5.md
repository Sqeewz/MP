# Action 3 — บันทึกผลทดลอง

| กรณี | เงื่อนไขก่อนทดลอง | สิ่งที่ทดลอง | ผลที่คาดหวัง | ผลที่เกิดขึ้นจริง |
|---|---|---|---|---|
| ข้อมูลถูกต้อง | ใช้ JSON ที่มี field ครบ (`coord`, `main.temp`, `weather[0].description`, `dt`) | ส่ง JSON ให้ `WeatherSnapshot.fromJson` | แสดงเมือง อุณหภูมิ สภาพอากาศ และหยุดโหลด | แสดงอุณหภูมิและสภาพอากาศถูกต้อง และหยุดโหลด |
| ข้อมูลไม่ครบ | ใช้ JSON ที่ไม่มี `main.temp` | ส่ง JSON ให้ `WeatherSnapshot.fromJson` | แจ้งว่าข้อมูลไม่ถูกต้อง (`FormatException`) | แสดงข้อความ `"ข้อมูลไม่ถูกต้อง: Invalid weather JSON structure"` และหยุดโหลด |
| HTTP error | ทดลองเรียกด้วย API key ที่ยังไม่เปิดใช้งาน / ผิด (status 401) | เรียก `fetchCurrentWeather` ผ่านแอป | แจ้งข้อผิดพลาด HTTP status และหยุดโหลด | แสดง `"HTTP Error: Weather request failed (status: 401)"` และหยุดโหลด |
| Network error / Timeout | ปิดเน็ตหรือจำลอง response ช้ากว่า 10 วินาที | เรียก `fetchCurrentWeather` | แยกจัดการ `SocketException` / `TimeoutException` และหยุดโหลด | แสดงข้อความแจ้งเตือนเครือข่าย/หมดเวลา และหยุดโหลดใน `finally` |

---

## คำถามทบทวน
**ทำไมต้องตรวจชนิดข้อมูลหลัง `jsonDecode()`?**
> เพราะ `jsonDecode()` คืนค่าเป็น `dynamic` ซึ่งอาจไม่ใช่ `Map<String, dynamic>` หรืออาจขาด field ที่ต้องการ/มีชนิดข้อมูลไม่ตรงตามที่คาดไว้ หากไม่ตรวจชนิดข้อมูล (`is! Map<String, dynamic>`, `is! num`, `is! List`, `is! String`) ก่อนนำไปสร้าง `WeatherSnapshot` จะทำให้แอปเกิด Runtime Error หรือ Crash ได้

