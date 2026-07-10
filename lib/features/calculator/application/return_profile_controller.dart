import 'package:desire_value/features/calculator/domain/return_profile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final returnProfilePackageProvider = FutureProvider<ReturnProfilePackage>((
  ref,
) async {
  final raw = await rootBundle.loadString(
    'assets/data/preset_return_profiles.v1.json',
  );
  return ReturnProfilePackage.fromJsonString(raw);
});
