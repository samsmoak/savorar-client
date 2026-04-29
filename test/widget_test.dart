import 'package:flutter_test/flutter_test.dart';
import 'package:savorar/core/theme/app_colors.dart';

void main() {
  test('palette sanity check', () {
    expect(AppColors.redVibrant.toARGB32(), 0xFFE8192C);
    expect(AppColors.navyDeep.toARGB32(), 0xFF0A0F1E);
  });
}
