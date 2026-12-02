import 'dart:ui' show Locale;

/// Modelo inmutable de país y prefijo telefónico internacional.
class CountryCode {
  final String name;
  final String flag;
  final String dialCode;
  final String code;

  const CountryCode({
    required this.name,
    required this.flag,
    required this.dialCode,
    required this.code,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CountryCode &&
          runtimeType == other.runtimeType &&
          dialCode == other.dialCode &&
          code == other.code;

  @override
  int get hashCode => dialCode.hashCode ^ code.hashCode;
}

/// Lista curada de países para el selector de prefijos telefónicos.
///
/// Utiliza emojis Unicode de banderas nativas (Apple Color Emoji en iOS)
/// para un renderizado vectorial instantáneo sin requerir assets de red o paquetes pesados.
abstract final class CountryCodes {
  /// País por defecto (Miami / US): United States (+1)
  static const CountryCode defaultCountry = CountryCode(
    name: 'United States',
    flag: '🇺🇸',
    dialCode: '+1',
    code: 'US',
  );

  /// Lista en inglés ordenada alfabéticamente (A–Z).
  static const List<CountryCode> all = [
    CountryCode(name: 'Argentina', flag: '🇦🇷', dialCode: '+54', code: 'AR'),
    CountryCode(name: 'Bolivia', flag: '🇧🇴', dialCode: '+591', code: 'BO'),
    CountryCode(name: 'Brazil', flag: '🇧🇷', dialCode: '+55', code: 'BR'),
    CountryCode(name: 'Canada', flag: '🇨🇦', dialCode: '+1', code: 'CA'),
    CountryCode(name: 'Chile', flag: '🇨🇱', dialCode: '+56', code: 'CL'),
    CountryCode(name: 'Colombia', flag: '🇨🇴', dialCode: '+57', code: 'CO'),
    CountryCode(name: 'Costa Rica', flag: '🇨🇷', dialCode: '+506', code: 'CR'),
    CountryCode(
      name: 'Dominican Republic',
      flag: '🇩🇴',
      dialCode: '+1',
      code: 'DO',
    ),
    CountryCode(name: 'Ecuador', flag: '🇪🇨', dialCode: '+593', code: 'EC'),
    CountryCode(name: 'France', flag: '🇫🇷', dialCode: '+33', code: 'FR'),
    CountryCode(name: 'Germany', flag: '🇩🇪', dialCode: '+49', code: 'DE'),
    CountryCode(name: 'Guatemala', flag: '🇬🇹', dialCode: '+502', code: 'GT'),
    CountryCode(name: 'Italy', flag: '🇮🇹', dialCode: '+39', code: 'IT'),
    CountryCode(name: 'Mexico', flag: '🇲🇽', dialCode: '+52', code: 'MX'),
    CountryCode(name: 'Panama', flag: '🇵🇦', dialCode: '+507', code: 'PA'),
    CountryCode(name: 'Paraguay', flag: '🇵🇾', dialCode: '+595', code: 'PY'),
    CountryCode(name: 'Peru', flag: '🇵🇪', dialCode: '+51', code: 'PE'),
    CountryCode(name: 'Spain', flag: '🇪🇸', dialCode: '+34', code: 'ES'),
    CountryCode(
      name: 'United Kingdom',
      flag: '🇬🇧',
      dialCode: '+44',
      code: 'GB',
    ),
    CountryCode(
      name: 'United States',
      flag: '🇺🇸',
      dialCode: '+1',
      code: 'US',
    ),
    CountryCode(name: 'Uruguay', flag: '🇺🇾', dialCode: '+598', code: 'UY'),
    CountryCode(name: 'Venezuela', flag: '🇻🇪', dialCode: '+58', code: 'VE'),
  ];

  /// Resuelve el país inicial a partir del `Locale` del dispositivo,
  /// usando [defaultCountry] (+1) como respaldo.
  static CountryCode fromDeviceLocale(Locale? locale) {
    final iso = locale?.countryCode?.trim().toUpperCase();
    if (iso != null && iso.isNotEmpty) {
      for (final country in all) {
        if (country.code == iso) return country;
      }
    }
    return defaultCountry;
  }
}

