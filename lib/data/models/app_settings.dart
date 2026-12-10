/// Thresholds, schedule, units and language (collection "settings").
class AppSettings {
  final String greenhouseId;
  final double tempMax;
  final double tempMin;
  final double soilMin;
  final double humidityMax;
  final double soilTempMax; // drip irrigation starts above this soil temperature
  final int dripMinMinutes; // drip irrigation runs 2-3 minutes
  final int dripMaxMinutes;
  final double thermoTarget; // thermobox keeps this air temperature
  final String irrigationTime; // "18:00"
  final int irrigationMinutes;
  final String units; // C or F
  final String language; // en, ru or kk
  final bool helperEnabled;

  const AppSettings({
    required this.greenhouseId,
    required this.tempMax,
    required this.tempMin,
    required this.soilMin,
    required this.humidityMax,
    required this.soilTempMax,
    required this.dripMinMinutes,
    required this.dripMaxMinutes,
    required this.thermoTarget,
    required this.irrigationTime,
    required this.irrigationMinutes,
    required this.units,
    required this.language,
    required this.helperEnabled,
  });

  /// Used while the settings document is loading.
  static const defaults = AppSettings(
    greenhouseId: 'gh1',
    tempMax: 35,
    tempMin: 10,
    soilMin: 30,
    humidityMax: 85,
    soilTempMax: 35,
    dripMinMinutes: 2,
    dripMaxMinutes: 3,
    thermoTarget: 18,
    irrigationTime: '18:00',
    irrigationMinutes: 2,
    units: 'C',
    language: 'en',
    helperEnabled: true,
  );

  factory AppSettings.fromMap(Map<String, dynamic> m) {
    final th = (m['thresholds'] ?? <String, dynamic>{}) as Map<String, dynamic>;
    final sc = (m['schedule'] ?? <String, dynamic>{}) as Map<String, dynamic>;
    return AppSettings(
      greenhouseId: (m['greenhouseId'] ?? 'gh1') as String,
      tempMax: ((th['tempMax'] ?? 35) as num).toDouble(),
      tempMin: ((th['tempMin'] ?? 10) as num).toDouble(),
      soilMin: ((th['soilMin'] ?? 30) as num).toDouble(),
      humidityMax: ((th['humidityMax'] ?? 85) as num).toDouble(),
      soilTempMax: ((th['soilTempMax'] ?? 35) as num).toDouble(),
      dripMinMinutes: ((sc['dripMinMinutes'] ?? 2) as num).toInt(),
      dripMaxMinutes: ((sc['dripMaxMinutes'] ?? 3) as num).toInt(),
      thermoTarget: ((th['thermoTarget'] ?? 18) as num).toDouble(),
      irrigationTime: (sc['irrigationTime'] ?? '18:00') as String,
      irrigationMinutes: ((sc['irrigationMinutes'] ?? 2) as num).toInt(),
      units: (m['units'] ?? 'C') as String,
      language: (m['language'] ?? 'en') as String,
      helperEnabled: (m['helper'] ?? true) as bool,
    );
  }
}
