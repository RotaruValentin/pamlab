import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pamlab/domain/repositories/doctor_repository.dart';
import 'package:pamlab/main.dart';

import 'test_support.dart';

void main() {
  Future<void> launch(
    WidgetTester tester, {
    double width = 390,
    DoctorRepository? repository,
  }) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MyApp(
        storage: MemoryStorage(),
        repository: repository ?? apiRepository(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'booking from home saves a real item visible in agenda and can be rescheduled and cancelled',
    (tester) async {
      await launch(tester);
      await tester.tap(find.byTooltip('Programare nouă'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('booking-date')), findsOneWidget);
      expect(find.byKey(const Key('booking-time')), findsOneWidget);
      await tester.tap(find.byKey(const Key('booking-date')));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      final dateDialog = find.byType(DatePickerDialog);
      final localizations = MaterialLocalizations.of(
        tester.element(dateDialog),
      );
      await tester.enterText(
        find.descendant(of: dateDialog, matching: find.byType(TextField)),
        localizations.formatCompactDate(DateTime(2030, 11, 12)),
      );
      await tester.tap(find.text('Alege'));
      await tester.pumpAndSettle();
      expect(find.text('Data: 12.11.2030'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('booking-time')));
      await tester.tap(find.byKey(const Key('booking-time')));
      await tester.pumpAndSettle();
      final timeFields = find.descendant(
        of: find.byType(TimePickerDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(timeFields.at(0), '23');
      await tester.enterText(timeFields.at(1), '57');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Ora: 23:57'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('save-booking')));
      await tester.tap(find.byKey(const Key('save-booking')));
      await tester.pumpAndSettle();
      expect(find.text('Programare salvată în agenda ta.'), findsOneWidget);
      await tester.tap(find.text('Programări'));
      await tester.pumpAndSettle();
      expect(find.text('Reprogramează'), findsOneWidget);
      await tester.tap(find.text('Reprogramează'));
      await tester.pumpAndSettle();
      expect(find.text('Reprogramează'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('save-booking')));
      await tester.tap(find.byKey(const Key('save-booking')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Anulează'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Anulează programarea'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Anulate'));
      await tester.pumpAndSettle();
      expect(find.text('Anulată'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'all main pages expose booking, favorite details route works on a narrow phone',
    (tester) async {
      await launch(tester, width: 320);
      for (final label in ['Programări', 'Favorite', 'Profil', 'Acasă']) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Programare nouă'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('booking-date')), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: label);
      }
      await tester.tap(find.text('Favorite'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dr. Sonja Litel'));
      await tester.pumpAndSettle();
      expect(find.text('Detalii medic'), findsOneWidget);
      expect(find.text('Dr.Upul'), findsNothing);
      await tester.tap(find.text('Programează'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('booking-time')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('appointment page reads v2 details and supports retry', (
    tester,
  ) async {
    final calls = <String>[];
    var detailsStatus = 503;
    final repository = apiRepository(
      onRequest: (uri) => calls.add(uri.path),
      statusFor: (uri) => uri.path.endsWith('/details') ? detailsStatus : 200,
    );
    await launch(tester, repository: repository);
    expect(calls, ['/lab2026/v2/feed']);
    expect(find.text('Hi, Jonathan'), findsOneWidget);

    final detailsLink = find.text('Detalii consultație');
    await tester.scrollUntilVisible(detailsLink, 280);
    await tester.tap(detailsLink);
    await tester.pumpAndSettle();
    expect(find.text('Nu am putut încărca detaliile'), findsOneWidget);
    expect(find.text('Dr.Upul'), findsNothing);

    detailsStatus = 200;
    await tester.tap(find.text('Încearcă din nou'));
    await tester.pumpAndSettle();
    expect(calls, [
      '/lab2026/v2/feed',
      '/lab2026/v2/feed/details',
      '/lab2026/v2/feed/details',
    ]);
    expect(find.text('Dr.Upul'), findsOneWidget);
    expect(find.text('Denteeth'), findsOneWidget);
    expect(find.text('\$120.00'), findsOneWidget);
    expect(find.text('11.00 AM'), findsOneWidget);
    expect(find.text('Sun 4'), findsOneWidget);
    await tester.tap(find.text('Book an Appointment'));
    await tester.pumpAndSettle();
    expect(find.text('Dr.Upul'), findsOneWidget);
    await tester.tap(find.byKey(const Key('save-booking')));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Programări'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reprogramează'));
    await tester.pumpAndSettle();
    expect(find.text('Dr.Upul'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
