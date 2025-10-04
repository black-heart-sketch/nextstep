import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:nextstep/api/user_db/user_controller.dart';
import 'package:nextstep/screens/login.dart';
import 'package:nextstep/ui/entry_point.dart';
import 'package:provider/provider.dart';

import 'mocks.mocks.dart';

void main() {
  late MockUserController mockUserController;

  setUp(() {
    mockUserController = MockUserController();
  });

  testWidgets('Login success navigates to EntryPoint', (tester) async {
    when(mockUserController.login(any, any)).thenAnswer((_) async => true);
    when(mockUserController.isLoading).thenReturn(false);

    await tester.pumpWidget(
      ChangeNotifierProvider<UserController>.value(
        value: mockUserController,
        child: MaterialApp(
          home: const LoginScreen(),
          routes: {
            EntryPoint.routeName: (_) => const EntryPoint(),
          },
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'a@b.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'Password123');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.byType(EntryPoint), findsOneWidget);
  });
}