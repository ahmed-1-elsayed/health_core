import 'package:flutter_test/flutter_test.dart';
import 'package:health_care_app/core/helper/unit_converter.dart';

void main() {
  test('weight and height conversions round-trip', () {
    const kilograms = 72.5;
    const centimeters = 168.0;

    expect(
      UnitConverter.poundsToKilograms(
        UnitConverter.kilogramsToPounds(kilograms),
      ),
      closeTo(kilograms, 0.0001),
    );
    expect(
      UnitConverter.feetToCentimeters(
        UnitConverter.centimetersToFeet(centimeters),
      ),
      closeTo(centimeters, 0.0001),
    );
  });
}
