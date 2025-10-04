import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:nextstep/api/user_db/user_controller.dart';
import 'package:nextstep/main.dart';
import 'package:provider/provider.dart';
import 'package:fake_async/fake_async.dart';

import 'mocks.mocks.dart';

void main() {
  late MockUserController mockUserController;

  setUp(() {
    mockUserController = MockUserController();
  });

  testWidgets('Splash screen shows a circular progress indicator', (WidgetTester tester) async {
    fakeAsync((async) async {
      when(mockUserController.initializeCurrentUser()).thenAnswer((_) async {});
      when(mockUserController.currentUser).thenReturn(null);

      await tester.pumpWidget(
        ChangeNotifierProvider<UserController>.value(
          value: mockUserController,
          child: const MyApp(),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      async.flushMicrotasks();
      async.flushTimers();
    });
  });
}