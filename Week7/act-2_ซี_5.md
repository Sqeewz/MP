# Action 2: ทดลอง Current Weather

เมือง: กรุงเทพมหานคร
แหล่งข้อมูล: บริการจริง (OpenWeatherMap)
พิกัด: latitude 13.7563, longitude 100.5018
Request: GET https://api.openweathermap.org/data/2.5/weather?lat=13.7563&lon=100.5018&appid=<ซ่อน API key>&units=metric
HTTP status: 200

| Field ใน JSON | ชนิดข้อมูล | ตัวอย่างค่า |
|---|---|---|
| coord.lat | number | 13.7563 |
| coord.lon | number | 100.5018 |
| main.temp | number | 34.06 |
| weather[0].description | string | broken clouds |
| dt | number | 1797487541 |

---

## คำถามทบทวน
**HTTP 200 ยืนยันอะไร และยังต้องตรวจอะไรต่อ?**
> **ตอบ:** HTTP 200 ยืนยันเพียงว่า server ตอบกลับคำขอสำเร็จในระดับ HTTP เท่านั้น แต่ยังต้องตรวจสอบต่อว่า response body เป็น JSON object (`Map<String, dynamic>`) มี field ที่ต้องการครบถ้วน (`main.temp`, `weather[0].description`, `dt`) และมีชนิดข้อมูลถูกต้อง (`num`, `List`, `String`) ก่อนนำไปใช้งานจริง

