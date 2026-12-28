class UnitConverter {
  const UnitConverter._();

  static double kilogramsToPounds(double kilograms) => kilograms * 2.2046226218;
  static double poundsToKilograms(double pounds) => pounds / 2.2046226218;
  static double centimetersToFeet(double centimeters) => centimeters / 30.48;
  static double feetToCentimeters(double feet) => feet * 30.48;
}
