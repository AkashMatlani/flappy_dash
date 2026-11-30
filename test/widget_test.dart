import 'package:flappy_dash/main.dart';
import 'package:flappy_dash/service_locator.dart';
import 'package:flappy_dash/widget/audio_helper.dart';
import 'package:flutter_test/flutter_test.dart';

import 'no_op_audio_helper.dart';

void main() {
  testWidgets(
    'shows the start prompt when the app launches',
    (WidgetTester tester) async {
      getIt.registerSingleton<AudioHelper>(NoOpAudioHelper());
      addTearDown(getIt.reset);
      await tester.pumpWidget(
        const MyApp(animatePrompt: false),
      );

      expect(find.text('TAP TO PLAY'), findsOneWidget);
    },
  );
}
