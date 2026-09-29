import 'package:flutter_test/flutter_test.dart';
import 'package:pamlab/main.dart';

void main() {
  testWidgets('DoctorAppointmentApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const DoctorAppointmentApp());

    expect(find.text('Hi, Jonathan'), findsOneWidget);
  });
}
