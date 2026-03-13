import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_app/main.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const IPTVApp());
    await tester.pump();
    expect(find.text('IPTV Stream'), findsOneWidget);
  });
}
