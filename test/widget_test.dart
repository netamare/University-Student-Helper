import 'package:flutter_test/flutter_test.dart';
import 'package:university_student_helper/core/constants/app_constants.dart';

void main() {
  test('app exposes the expected product name', () {
    expect(AppConstants.appName, 'University Student Helper');
  });
}
