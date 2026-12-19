import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scholarship_tracker/main.dart';
import 'package:scholarship_tracker/src/scholarship.dart';
import 'package:scholarship_tracker/src/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Scholarship', () {
    test('daysLeft counts whole days', () {
      final s = Scholarship(
          id: '1', name: 'A', country: 'HU', deadline: DateTime(2027, 1, 15));
      expect(s.daysLeft(DateTime(2027, 1, 10, 23, 59)), 5);
      expect(s.daysLeft(DateTime(2027, 1, 16)), -1);
    });

    test('survives a save and load round trip', () {
      final s = Scholarship(
          id: '1',
          name: 'Stipendium Hungaricum',
          country: 'Hungary',
          deadline: DateTime(2027, 1, 15),
          status: AppStatus.submitted,
          notes: 'Waiting for nomination');
      final back = Scholarship.fromJson(s.toJson());
      expect(back.name, s.name);
      expect(back.status, AppStatus.submitted);
      expect(back.deadline, s.deadline);
    });

    test('open applications come first, soonest deadline first', () {
      final a = Scholarship(
          id: 'a', name: 'Late', country: '', deadline: DateTime(2027, 5, 1));
      final b = Scholarship(
          id: 'b', name: 'Soon', country: '', deadline: DateTime(2027, 2, 1));
      final c = Scholarship(
          id: 'c',
          name: 'Done',
          country: '',
          deadline: DateTime(2027, 1, 1),
          status: AppStatus.accepted);
      expect(sortForDisplay([a, c, b]).map((s) => s.id), ['b', 'a', 'c']);
    });
  });

  testWidgets('adding a scholarship shows it in the list', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(ScholarshipApp(store: ScholarshipStore()));
    await tester.pumpAndSettle();
    expect(find.textContaining('No scholarships yet'), findsOneWidget);

    await tester.tap(find.text('Add scholarship'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('name')), 'Chevening');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Chevening'), findsOneWidget);
    expect(find.text('1 open applications'), findsOneWidget);
  });
}
