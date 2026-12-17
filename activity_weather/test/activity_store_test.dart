import 'package:flutter_test/flutter_test.dart';
import 'package:activity_weather/state/activity_store.dart';

void main() {
  group('ActivityStore', () {
    test('starts empty and supports add, updateTitle, and delete', () {
      final store = ActivityStore();
      expect(store.activities, isEmpty);

      store.add(Activity(id: '1', title: 'เดินเล่น'));
      store.add(Activity(id: '2', title: 'อ่านหนังสือ'));
      expect(store.activities.length, 2);
      expect(store.activities.first.title, 'อ่านหนังสือ');

      store.updateTitle('1', 'เดินเล่นในสวน');
      expect(
        store.activities.firstWhere((a) => a.id == '1').title,
        'เดินเล่นในสวน',
      );

      store.delete('2');
      expect(store.activities.length, 1);
      expect(store.activities.first.id, '1');
    });
  });
}

