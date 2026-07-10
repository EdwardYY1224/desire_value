import 'package:desire_value/core/storage/shared_preferences_provider.dart';
import 'package:desire_value/features/premium/domain/premium_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PremiumController extends AsyncNotifier<PremiumState> {
  static const _premiumKey = 'user_is_premium';

  @override
  Future<PremiumState> build() async {
    final preferences = await ref.watch(sharedPreferencesProvider.future);
    final isPremium = preferences.getBool(_premiumKey) ?? false;
    return PremiumState(isPremium: isPremium, isLoading: false);
  }

  Future<void> purchasePremium() async {
    final currentState = state.value;
    if (currentState == null || currentState.isPremium) return;

    state = AsyncData(currentState.copyWith(isLoading: true));

    // Simulate Network/App Store billing server delay of 1.5s
    await Future.delayed(const Duration(milliseconds: 1500));

    final preferences = ref.read(sharedPreferencesProvider).requireValue;
    await preferences.setBool(_premiumKey, true);

    state = const AsyncData(PremiumState(isPremium: true, isLoading: false));
  }

  Future<void> resetPremium() async {
    final preferences = ref.read(sharedPreferencesProvider).requireValue;
    await preferences.setBool(_premiumKey, false);
    state = const AsyncData(PremiumState(isPremium: false, isLoading: false));
  }

  Future<void> setPremiumStatus(bool value) async {
    final preferences = ref.read(sharedPreferencesProvider).requireValue;
    await preferences.setBool(_premiumKey, value);
    state = AsyncData(PremiumState(isPremium: value, isLoading: false));
  }
}

final premiumControllerProvider =
    AsyncNotifierProvider<PremiumController, PremiumState>(
  PremiumController.new,
);
