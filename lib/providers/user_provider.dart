
// Current User Provider
import '../data/dummy_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final viewModeProvider = StateProvider<bool>((ref) => true);

final currentUserProvider = Provider((ref) => DummyData.currentUser);