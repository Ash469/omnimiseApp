import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/public_profile_data.dart';
import '../services/public_profile_service.dart';

final publicProfileServiceProvider = Provider((ref) => PublicProfileService());

final publicProfileDataProvider = FutureProvider.family<PublicProfileData,
    ({String identifier, String? roleSlug})>((ref, arg) async {
  final service = ref.read(publicProfileServiceProvider);
  return service.getPublicProfile(arg.identifier, roleSlug: arg.roleSlug);
});

// A simpler provider for the "Current User's Public Profile"
final myPublicProfileProvider = FutureProvider<PublicProfileData>((ref) async {
  // We need the current user's username to fetch their public profile
  // This helps us test the "Home" button logic
  // Assume we have a way to get the logged-in user's username
  // For now, let's use the identifier from userProvider if available
  // But wait, the API supports "me" if we wanted, but we made it public

  // Note: We'll need to pass the actual username here.
  // We can watch a user provider.
  return throw UnimplementedError(
      'Use the family provider with current username');
});
