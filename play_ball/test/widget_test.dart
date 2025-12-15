import 'package:flutter_test/flutter_test.dart';
import 'package:play_ball/app.dart';

void main() {
  testWidgets('App launches correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PlayBallApp());

    // Verify that our app shows the title
    expect(find.text('PLAY BALL'), findsOneWidget);
  });
}
