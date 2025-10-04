import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:nextstep/api/user_db/user_controller.dart';
import 'package:nextstep/main.dart';
import 'package:nextstep/screens/intro_slider.dart';
import 'package:nextstep/screens/home.dart';
import 'package:provider/provider.dart';

import 'mocks.mocks.dart';

void main() {
  late MockUserController mockUserController;

  setUp(() {
    mockUserController = MockUserController();
  });

  testWidgets('Splash navigates to intro when not logged in', (tester) async {
    when(mockUserController.initializeCurrentUser()).thenAnswer((_) async {});
    when(mockUserController.currentUser).thenReturn(null);

    await tester.pumpWidget(
      ChangeNotifierProvider<UserController>.value(
        value: mockUserController,
        child: const MyApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(IntroSlider), findsOneWidget);
  });

  testWidgets('IntroSlider Skip navigates to Home', (tester) async {
    when(mockUserController.initializeCurrentUser()).thenAnswer((_) async {});
    when(mockUserController.currentUser).thenReturn(null);

		await tester.pumpWidget(
      ChangeNotifierProvider<UserController>.value(
        value: mockUserController,
        child: const MyApp(),
      ),
    );
    
    await tester.pumpAndSettle();
		expect(find.byType(IntroSlider), findsOneWidget);
		await tester.tap(find.text('Skip'));
		await tester.pumpAndSettle();
		expect(find.byType(HomeScreen), findsOneWidget);
	});
}
