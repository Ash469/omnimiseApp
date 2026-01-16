
// Current User Provider
import '../data/dummy_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final viewModeProvider = StateProvider<bool>((ref) => false); // false = initial, true = social view selected
final currentUserProvider = Provider((ref) => DummyData.currentUser);