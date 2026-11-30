import 'package:flutter/material.dart';
import 'state/activity_store.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final store = ActivityStore();

  debugPrint('=== เริ่มต้นทดสอบ Act 1: fakeSubmit ===');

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

  debugPrint('=== สิ้นสุดการทดสอบ Act 1 ใน Console ===');

  runApp(const Act1DemoApp());
}

class Act1DemoApp extends StatefulWidget {
  const Act1DemoApp({super.key});

  @override
  State<Act1DemoApp> createState() => _Act1DemoAppState();
}

class _Act1DemoAppState extends State<Act1DemoApp> {
  final ActivityStore _store = ActivityStore();
  String _status = 'ทดสอบใน Console เรียบร้อยแล้ว\nกดปุ่มด้านล่างเพื่อทดลองเรียกซ้ำบนหน้าจอ';
  bool _isLoading = false;

  Future<void> _testSubmit({required bool fail}) async {
    setState(() {
      _isLoading = true;
      _status = 'กำลังรอผล (Loading 1 วินาที)...';
    });

    try {
      final res = await _store.fakeSubmit(fail: fail);
      setState(() {
        _status = 'ผลลัพธ์: $res (สำเร็จ: fail=false)';
      });
      debugPrint('UI: fail=false -> สำเร็จ ($res)');
    } catch (e) {
      setState(() {
        _status = 'ผลลัพธ์: $e (ผิดพลาด: fail=true)';
      });
      debugPrint('UI: fail=true -> ผิดพลาด ($e)');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Act 1 Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Act 1: ทดสอบ fakeSubmit'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(
                    _status,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : () => _testSubmit(fail: false),
                icon: const Icon(Icons.check_circle, color: Colors.green),
                label: const Text('ทดสอบ fail = false (สำเร็จ)'),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : () => _testSubmit(fail: true),
                icon: const Icon(Icons.cancel, color: Colors.red),
                label: const Text('ทดสอบ fail = true (ผิดพลาด)'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
