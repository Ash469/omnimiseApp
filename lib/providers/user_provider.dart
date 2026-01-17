// Current User Provider
// import '../data/dummy_data.dart'; // STOP USING DUMMY DATA
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import 'auth_provider.dart';

final viewModeProvider = StateProvider<bool>((ref) => true);

final currentUserProvider = Provider<UserModel?>((ref) {
  final user = ref.watch(authProvider);
  return user;
});
