## 1. โค้ดฟอร์มและกฎตรวจข้อมูล (`lib/screens/activity_form_page.dart`)

### 1.1 กฎตรวจชื่อกิจกรรม (1–60 ตัว หลังตัดช่องว่างหัวท้าย)
```dart
validator: (value) {
  final title = (value ?? '').trim();
  if (title.isEmpty || title.length > 60) {
    return 'ต้องใส่ชื่อหรือเกิน 60 ตัวอักษร';
  }
  return null;
},
validator: (value) {
  if (value == null || value.isEmpty) {
    return 'กรุณาเลือกหมวดหมู่';
  }
  return null;
},

validator: (value) {
  if (value != null && value.length > 240) {
    return 'หมายเหตุยาวเกิน (ไม่เกิน 240 ตัวอักษร)';
  }
  return null;
},

void _saveDraft() {
  if (_formKey.currentState!.validate()) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ผ่านการตรวจทั้งฟอร์ม'),
      ),
    );
  }
}
```
