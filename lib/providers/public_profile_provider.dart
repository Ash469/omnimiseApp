import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/public_profile_data.dart';
import '../services/public_profile_service.dart';

final publicProfileServiceProvider = Provider((ref) => PublicProfileService());

final publicProfileDataProvider = FutureProvider.family<PublicProfileData,
    ({String identifier, String? roleSlug})>((ref, arg) async {
  final service = ref.read(publicProfileServiceProvider);
  return service.getPublicProfile(arg.identifier, roleSlug: arg.roleSlug);
});

final myPublicProfileProvider = FutureProvider<PublicProfileData>((ref) async {
  return throw UnimplementedError(
      'Use the family provider with current username');
});
