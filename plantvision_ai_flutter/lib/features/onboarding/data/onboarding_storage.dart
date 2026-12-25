import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/crop_info.dart';

/// Persisted Phase 1 onboarding and user preference state.
class OnboardingPreferences {
  const OnboardingPreferences({
    this.hasCompletedOnboarding = false,
    this.language = AppLanguage.en,
    this.notificationsEnabled = false,
    this.locationEnabled = false,
    this.selectedCropIds = const [],
    this.farmingProfile,
  });

  final bool hasCompletedOnboarding;
  final AppLanguage language;
  final bool notificationsEnabled;
  final bool locationEnabled;
  final List<String> selectedCropIds;
  final FarmingProfile? farmingProfile;

  OnboardingPreferences copyWith({
    bool? hasCompletedOnboarding,
    AppLanguage? language,
    bool? notificationsEnabled,
    bool? locationEnabled,
    List<String>? selectedCropIds,
    FarmingProfile? farmingProfile,
    bool clearFarmingProfile = false,
  }) {
    return OnboardingPreferences(
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      locationEnabled: locationEnabled ?? this.locationEnabled,
      selectedCropIds: selectedCropIds ?? this.selectedCropIds,
      farmingProfile: clearFarmingProfile
          ? null
          : (farmingProfile ?? this.farmingProfile),
    );
  }

  Map<String, Object?> toJson() => {
    'hasCompletedOnboarding': hasCompletedOnboarding,
    'language': language.code,
    'notificationsEnabled': notificationsEnabled,
    'locationEnabled': locationEnabled,
    'selectedCropIds': selectedCropIds,
    'farmingProfile': farmingProfile?.storageValue,
  };

  static OnboardingPreferences fromJson(Map<String, dynamic> json) {
    final rawCrops = json['selectedCropIds'];
    final cropIds = rawCrops is List
        ? rawCrops.whereType<String>().toList(growable: false)
        : const <String>[];
    return OnboardingPreferences(
      hasCompletedOnboarding: json['hasCompletedOnboarding'] == true,
      language: AppLanguage.fromCode(json['language'] as String?),
      notificationsEnabled: json['notificationsEnabled'] == true,
      locationEnabled: json['locationEnabled'] == true,
      selectedCropIds: cropIds,
      farmingProfile: FarmingProfile.fromStorage(
        json['farmingProfile'] as String?,
      ),
    );
  }
}

/// Abstract persistence interface so onboarding tests run cleanly in memory.
abstract class OnboardingStorage {
  Future<OnboardingPreferences> load();
  Future<void> save(OnboardingPreferences preferences);
  Future<void> clear();
}

/// Default persistence backed by the workspace's existing
/// `flutter_secure_storage` package (zero extra plugins or DB changes).
class SecureOnboardingStorage implements OnboardingStorage {
  SecureOnboardingStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _key = 'plantvision_onboarding_v1';
  final FlutterSecureStorage _storage;

  @override
  Future<OnboardingPreferences> load() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null || raw.isEmpty) {
        return const OnboardingPreferences();
      }
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return const OnboardingPreferences();
      }
      return OnboardingPreferences.fromJson(decoded);
    } catch (_) {
      return const OnboardingPreferences();
    }
  }

  @override
  Future<void> save(OnboardingPreferences preferences) async {
    await _storage.write(
      key: _key,
      value: jsonEncode(preferences.toJson()),
    );
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _key);
  }
}
