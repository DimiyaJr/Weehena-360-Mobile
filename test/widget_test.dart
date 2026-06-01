import 'package:flutter_test/flutter_test.dart';
import 'package:weehena_farms/config/app_config.dart';

void main() {
  test('App config has correct name', () {
    expect(AppConfig.appName, 'Weehena Farms');
  });
}
