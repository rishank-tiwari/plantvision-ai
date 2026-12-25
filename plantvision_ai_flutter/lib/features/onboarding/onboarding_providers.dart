import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/onboarding_storage.dart';
import 'models/crop_info.dart';

final onboardingStorageProvider = Provider<OnboardingStorage>(
  (ref) => SecureOnboardingStorage(),
);

class OnboardingState {
  const OnboardingState({
    this.preferences = const OnboardingPreferences(),
    this.isLoaded = false,
    this.isSaving = false,
  });

  final OnboardingPreferences preferences;
  final bool isLoaded;
  final bool isSaving;

  AppLanguage get language => preferences.language;
  bool get hasCompletedOnboarding => preferences.hasCompletedOnboarding;
  List<String> get selectedCropIds => preferences.selectedCropIds;
  FarmingProfile? get farmingProfile => preferences.farmingProfile;

  List<CropInfo> get selectedCrops => [
    for (final id in preferences.selectedCropIds)
      if (CropCatalog.findById(id) != null) CropCatalog.findById(id)!,
  ];

  OnboardingState copyWith({
    OnboardingPreferences? preferences,
    bool? isLoaded,
    bool? isSaving,
  }) {
    return OnboardingState(
      preferences: preferences ?? this.preferences,
      isLoaded: isLoaded ?? this.isLoaded,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(
      OnboardingController.new,
    );

class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  Future<OnboardingPreferences> load() async {
    final prefs = await ref.read(onboardingStorageProvider).load();
    state = state.copyWith(preferences: prefs, isLoaded: true);
    return prefs;
  }

  Future<void> setLanguage(AppLanguage language) async {
    await _update(state.preferences.copyWith(language: language));
  }

  Future<void> setPermissions({
    bool? notificationsEnabled,
    bool? locationEnabled,
  }) async {
    await _update(
      state.preferences.copyWith(
        notificationsEnabled: notificationsEnabled,
        locationEnabled: locationEnabled,
      ),
    );
  }

  Future<void> toggleCrop(String cropId) async {
    final current = List<String>.from(state.preferences.selectedCropIds);
    if (current.contains(cropId)) {
      current.remove(cropId);
    } else {
      current.add(cropId);
    }
    await _update(state.preferences.copyWith(selectedCropIds: current));
  }

  Future<void> setSelectedCrops(List<String> cropIds) async {
    await _update(
      state.preferences.copyWith(
        selectedCropIds: List<String>.unmodifiable(cropIds),
      ),
    );
  }

  Future<void> setFarmingProfile(FarmingProfile profile) async {
    await _update(state.preferences.copyWith(farmingProfile: profile));
  }

  Future<void> completeOnboarding() async {
    await _update(state.preferences.copyWith(hasCompletedOnboarding: true));
  }

  Future<void> resetOnboarding() async {
    await ref.read(onboardingStorageProvider).clear();
    state = const OnboardingState(isLoaded: true);
  }

  Future<void> _update(OnboardingPreferences next) async {
    state = state.copyWith(preferences: next, isLoaded: true, isSaving: true);
    await ref.read(onboardingStorageProvider).save(next);
    state = state.copyWith(isSaving: false);
  }
}
