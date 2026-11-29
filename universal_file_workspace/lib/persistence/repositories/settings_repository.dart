import 'package:shared_preferences/shared_preferences.dart';

final class AppSettings {
  const AppSettings({
    this.themeMode = 'system',
    this.defaultImageFormat = 'jpeg',
    this.defaultImageQuality = 85,
    this.defaultPdfPageSize = 'a4',
    this.historyRetentionDays = 30,
  });

  final String themeMode;
  final String defaultImageFormat;
  final int defaultImageQuality;
  final String defaultPdfPageSize;
  final int historyRetentionDays;

  AppSettings copyWith({
    String? themeMode,
    String? defaultImageFormat,
    int? defaultImageQuality,
    String? defaultPdfPageSize,
    int? historyRetentionDays,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    defaultImageFormat: defaultImageFormat ?? this.defaultImageFormat,
    defaultImageQuality: defaultImageQuality ?? this.defaultImageQuality,
    defaultPdfPageSize: defaultPdfPageSize ?? this.defaultPdfPageSize,
    historyRetentionDays: historyRetentionDays ?? this.historyRetentionDays,
  );
}

final class SettingsRepository {
  SettingsRepository({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  static const _theme = 'settings.theme';
  static const _format = 'settings.image_format';
  static const _quality = 'settings.image_quality';
  static const _pageSize = 'settings.pdf_page_size';
  static const _retention = 'settings.history_retention_days';

  Future<AppSettings> load() async {
    final theme = await _preferences.getString(_theme);
    final format = await _preferences.getString(_format);
    final quality = await _preferences.getInt(_quality);
    final pageSize = await _preferences.getString(_pageSize);
    final retention = await _preferences.getInt(_retention);
    return AppSettings(
      themeMode: const {'system', 'light', 'dark'}.contains(theme)
          ? theme!
          : 'system',
      defaultImageFormat: const {'jpeg', 'png', 'webp'}.contains(format)
          ? format!
          : 'jpeg',
      defaultImageQuality: (quality ?? 85).clamp(25, 100),
      defaultPdfPageSize: const {'original', 'a4', 'letter'}.contains(pageSize)
          ? pageSize!
          : 'a4',
      historyRetentionDays: const {7, 30, 90}.contains(retention)
          ? retention!
          : 30,
    );
  }

  Future<void> save(AppSettings settings) async {
    await _preferences.setString(_theme, settings.themeMode);
    await _preferences.setString(_format, settings.defaultImageFormat);
    await _preferences.setInt(_quality, settings.defaultImageQuality);
    await _preferences.setString(_pageSize, settings.defaultPdfPageSize);
    await _preferences.setInt(_retention, settings.historyRetentionDays);
  }
}
