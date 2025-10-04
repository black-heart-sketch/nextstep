import 'package:flutter_test/flutter_test.dart';
import 'package:nextstep/api/auth.dart';
import 'package:nextstep/api/config.dart';

void main() {
	TestWidgetsFlutterBinding.ensureInitialized();

	test('auth endpoints align with backend', () {
		const base = apiBaseUrl;
		expect(registerUrl(), equals('$base/auth/register'));
		expect(loginUrl(), equals('$base/auth/login'));
		expect(refreshUrl(), equals('$base/auth/refresh'));
		expect(meUrl(), equals('$base/me'));
	});
} 