import 'package:flutter_test/flutter_test.dart';

import 'package:flutter4/app.dart';
import 'package:flutter4/core/di/service_locator.dart';

void main() {
  testWidgets('app renders main title', (tester) async {
    await setupDependencies();
    await tester.pumpWidget(const ExerciseFinderApp(autoLoadHome: false));

    expect(find.text('Exercise Finder'), findsOneWidget);
    expect(find.text('Load exercises'), findsOneWidget);
  });
}
