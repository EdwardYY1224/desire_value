import 'package:desire_value/core/storage/shared_preferences_provider.dart';
import 'package:desire_value/features/premium/application/premium_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('PremiumController', () {
    test('initializes as non-premium by default', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      
      // Wait for shared preferences to be ready
      await container.read(sharedPreferencesProvider.future);
      
      final premiumState = await container.read(premiumControllerProvider.future);
      expect(premiumState.isPremium, isFalse);
      expect(premiumState.isLoading, isFalse);
    });

    test('initializes as premium if previously saved', () async {
      SharedPreferences.setMockInitialValues({'user_is_premium': true});
      final container = ProviderContainer();
      await container.read(sharedPreferencesProvider.future);

      final premiumState = await container.read(premiumControllerProvider.future);
      expect(premiumState.isPremium, isTrue);
    });

    test('purchasePremium updates state and saves to SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      final prefs = await container.read(sharedPreferencesProvider.future);

      // Force build
      await container.read(premiumControllerProvider.future);
      
      final notifier = container.read(premiumControllerProvider.notifier);
      
      // Start purchase
      final purchaseFuture = notifier.purchasePremium();
      
      // Check loading state immediately
      final stateLoading = container.read(premiumControllerProvider).value;
      expect(stateLoading?.isLoading, isTrue);
      
      await purchaseFuture;

      final stateDone = container.read(premiumControllerProvider).value;
      expect(stateDone?.isPremium, isTrue);
      expect(stateDone?.isLoading, isFalse);
      expect(prefs.getBool('user_is_premium'), isTrue);
    });

    test('setPremiumStatus updates state instantly', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      final prefs = await container.read(sharedPreferencesProvider.future);
      await container.read(premiumControllerProvider.future);

      final notifier = container.read(premiumControllerProvider.notifier);
      await notifier.setPremiumStatus(true);

      final stateUnlocked = container.read(premiumControllerProvider).value;
      expect(stateUnlocked?.isPremium, isTrue);
      expect(prefs.getBool('user_is_premium'), isTrue);

      await notifier.setPremiumStatus(false);
      final stateLocked = container.read(premiumControllerProvider).value;
      expect(stateLocked?.isPremium, isFalse);
      expect(prefs.getBool('user_is_premium'), isFalse);
    });
  });
}
