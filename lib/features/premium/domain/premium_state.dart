class PremiumState {
  const PremiumState({
    required this.isPremium,
    this.isLoading = false,
  });

  final bool isPremium;
  final bool isLoading;

  PremiumState copyWith({
    bool? isPremium,
    bool? isLoading,
  }) {
    return PremiumState(
      isPremium: isPremium ?? this.isPremium,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
