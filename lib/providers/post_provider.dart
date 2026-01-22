import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/post_model.dart';
import '../services/post_service.dart';

final globalFeedProvider = FutureProvider<List<PostModel>>((ref) async {
  return PostService().getGlobalFeed();
});
