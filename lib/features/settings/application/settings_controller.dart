import 'package:desire_value/core/storage/shared_preferences_provider.dart';
import 'package:desire_value/features/settings/domain/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsController extends AsyncNotifier<AppSettings> {
  static const _defaultPresetKey = 'settings_default_preset_id';
  static const _defaultHorizonKey = 'settings_default_horizon_months';
  static const _defaultCategoryKey = 'settings_default_category_id';
  static const _showHistoricalDataKey = 'settings_show_historical_data';

  @override
  Future<AppSettings> build() async {
    final preferences = await ref.watch(sharedPreferencesProvider.future);
    return AppSettings(
      defaultPresetId: preferences.getString(_defaultPresetKey) ?? 'sp500',
      defaultHorizonMonths: preferences.getInt(_defaultHorizonKey) ?? 120,
      defaultCategoryId:
          preferences.getString(_defaultCategoryKey) ?? 'impulse',
      showHistoricalData: preferences.getBool(_showHistoricalDataKey) ?? true,
    );
  }

  Future<void> saveSettings(AppSettings settings) async {
    final preferences = ref.read(sharedPreferencesProvider).requireValue;
    await preferences.setString(_defaultPresetKey, settings.defaultPresetId);
    await preferences.setInt(_defaultHorizonKey, settings.defaultHorizonMonths);
    await preferences.setString(
      _defaultCategoryKey,
      settings.defaultCategoryId,
    );
    await preferences.setBool(
      _showHistoricalDataKey,
      settings.showHistoricalData,
    );
    state = AsyncData(settings);
  }
}

final settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, AppSettings>(
      SettingsController.new,
    );
