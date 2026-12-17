import 'package:flutter/material.dart';

import '../state/activity_store.dart';

class ActivityFormPage extends StatefulWidget {
  final ActivityStore? store;
  const ActivityFormPage({super.key, this.store});

  @override
  State<ActivityFormPage> createState() => _ActivityFormPageState();
}

class _ActivityFormPageState extends State<ActivityFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  String? _selectedCategory;

  late final ActivityStore _store;
  bool _isLoading = false;
  bool _fail = false;
  String? _statusText;

  static const List<String> _categories = [
    'ออกกำลังกาย',
    'การเรียน',
    'งานบ้าน',
    'พักผ่อน',
    'ทั่วไป',
  ];

  @override
  void initState() {
    super.initState();
    _store = widget.store ?? ActivityStore();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveActivity() async {
    if (!_formKey.currentState!.validate()) return;

    // 1. กดบันทึก -> แสดงสถานะรอและปิดปุ่มไม่ให้กดซ้ำ
    setState(() {
      _isLoading = true;
      _statusText = 'กำลังรอผล...';
    });

    try {
      // 2. เรียก fakeSubmit จาก Act 1 แล้วรอผลด้วย await
      await _store.fakeSubmit(fail: _fail);

      if (!mounted) return;

      // 3. สำเร็จ: แจ้งผลสำเร็จ
      setState(() {
        _statusText = 'บันทึกสำเร็จ';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('บันทึกสำเร็จ'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 1),
        ),
      );

      final newActivity = <String, String>{
        'title': _titleController.text.trim(),
        'date': DateTime.now().toIso8601String(),
        'detail': _noteController.text.trim().isEmpty
            ? _selectedCategory!
            : '${_selectedCategory!} - ${_noteController.text.trim()}',
      };
      Navigator.pop(context, newActivity);
    } catch (e) {
      // 3. ใช้ catch แจ้งข้อผิดพลาด
      if (!mounted) return;
      setState(() {
        _statusText = 'บันทึกไม่สำเร็จ';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('บันทึกไม่สำเร็จ'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 1),
        ),
      );
    } finally {
      // 4. ใช้ finally หยุดสถานะรอและเปิดปุ่มให้กดได้อีกครั้ง
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('เพิ่มกิจกรรม')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ชื่อกิจกรรม: 1-60 ตัว หลังตัดช่องว่างหัวท้าย
              TextFormField(
                controller: _titleController,
                enabled: !_isLoading,
                decoration: const InputDecoration(
                  labelText: 'ชื่อกิจกรรม',
                  hintText: 'เช่น อ่านหนังสือ',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final title = (value ?? '').trim();
                  if (title.isEmpty || title.length > 60) {
                    return 'ต้องใส่ชื่อหรือใส่เกิน 60 ตัวอักษร';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // หมวดหมู่: ต้องเลือก 1 รายการ
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'หมวดหมู่',
                  border: OutlineInputBorder(),
                ),
                hint: const Text('เลือกหมวดหมู่'),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: _isLoading
                    ? null
                    : (value) {
                        setState(() {
                          _selectedCategory = value;
                        });
                      },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'กรุณาเลือกหมวดหมู่';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // หมายเหตุ: ไม่บังคับกรอก หากกรอกไม่เกิน 240 ตัว
              TextFormField(
                controller: _noteController,
                enabled: !_isLoading,
                decoration: const InputDecoration(
                  labelText: 'หมายเหตุ (ไม่บังคับ)',
                  hintText: 'หากกรอกต้องไม่เกิน 240 ตัวอักษร',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value != null && value.length > 240) {
                    return 'หมายเหตุยาวเกิน (ไม่เกิน 240 ตัวอักษร)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // สวิตช์เลือกผลจำลอง fail (fail = true / fail = false)
              SwitchListTile(
                title: const Text('จำลองผลลัพธ์ (fail)'),
                subtitle: Text(
                  _fail
                      ? 'fail = true (จำลองผล: ผิดพลาด)'
                      : 'fail = false (จำลองผล: สำเร็จ)',
                  style: TextStyle(
                    color: _fail ? Colors.red : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                value: _fail,
                onChanged: _isLoading
                    ? null
                    : (value) {
                        setState(() {
                          _fail = value;
                        });
                      },
              ),
              const SizedBox(height: 16),

              // ข้อความแสดงสถานะตรงกลาง (กำลังรอผล... / บันทึกสำเร็จ / บันทึกไม่สำเร็จ)
              if (_statusText != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Text(
                    _statusText!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _statusText == 'กำลังรอผล...'
                          ? Colors.orange
                          : (_statusText == 'บันทึกสำเร็จ'
                              ? Colors.green
                              : Colors.red),
                    ),
                  ),
                ),

              // ปุ่มบันทึก (ปิดปุ่มเมื่อกำลังรอ)
              ElevatedButton(
                onPressed: _isLoading ? null : _saveActivity,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('บันทึก', style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(height: 6),

              // ข้อความระบุสถานะปุ่ม (ปุ่มกดไม่ได้ / ปุ่มกดได้)
              Text(
                _isLoading ? 'ปุ่มกดไม่ได้' : 'ปุ่มกดได้',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: _isLoading ? Colors.grey : Colors.green[700],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
