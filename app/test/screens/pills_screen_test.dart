import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:menstrudel/database/app_database.dart';
import 'package:menstrudel/l10n/app_localizations.dart';
import 'package:menstrudel/screens/dashboards/pills_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfiNoIsolate;

  final now = DateTime.now();
  DateTime daysAgo(int days, {int hour = 0, int minute = 0}) =>
      DateTime(now.year, now.month, now.day - days, hour, minute);

  /// Opens the pills screen for a 21/7 regimen whose first pill was logged on [firstPillTakenAt].
  Future<void> openScreen(WidgetTester tester, {required DateTime startDate, required DateTime firstPillTakenAt}) async {
    await tester.runAsync(() async {
      await AppDatabase.instance.init(inMemory: true);
      final db = await AppDatabase.instance.database;
      final regimenId = await db.insert('PillRegimen', {
        'name': 'Pack',
        'active_pills': 21,
        'placebo_pills': 7,
        'start_date': startDate.toIso8601String(),
        'is_active': 1,
      });
      await db.insert('PillIntake', {
        'regimen_id': regimenId,
        'taken_at': firstPillTakenAt.toIso8601String(),
        'scheduled_date': startDate.toIso8601String(),
        'status': 'taken',
        'pill_number_in_cycle': 1,
      });
      await tester.pumpWidget(const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: PillsScreen()),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
  }

  tearDown(() => AppDatabase.instance.close());

  testWidgets('a pill taken today is shown as taken', (tester) async {
    await openScreen(tester, startDate: daysAgo(0), firstPillTakenAt: now);

    expect(find.text('Undo'), findsOneWidget);
    expect(find.text('Mark As Taken'), findsNothing);
  });

  testWidgets('the first pill of the second pack is not shown as already taken', (tester) async {
    await openScreen(tester, startDate: daysAgo(28), firstPillTakenAt: daysAgo(28, hour: 9));

    expect(find.text('Mark As Taken'), findsOneWidget);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('the second pill is due the next day, whatever time the regimen was set up', (tester) async {
    final setUpLateYesterday = daysAgo(1, hour: 23, minute: 59);
    await openScreen(tester, startDate: setUpLateYesterday, firstPillTakenAt: setUpLateYesterday);

    expect(find.text('Mark As Taken'), findsOneWidget);
    expect(find.text('Undo'), findsNothing);
  });
}
