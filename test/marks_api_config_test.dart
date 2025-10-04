import 'package:flutter_test/flutter_test.dart';
import 'package:nextstep/api/marks.dart';
import 'package:nextstep/api/config.dart';

void main() {
	TestWidgetsFlutterBinding.ensureInitialized();

	test('marks analyze endpoint aligns with backend', () {
		const base = apiBaseUrl;
		expect(analyzeUrl(), equals('$base/marks/analyze'));
	});
} 