import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('Spart-Track menampilkan halaman login', (WidgetTester tester) async {
    await tester.pumpWidget(const SpartTrackApp());

    expect(find.text('Spart-Track'), findsOneWidget);
    expect(find.text('Selamat Datang'), findsOneWidget);
  });
}
