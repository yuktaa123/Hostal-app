import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../models/notice_model.dart';
import '../../../../providers/auth_provider.dart';

/// Streams all notices for students, ordered newest-first.
final noticesStreamProvider =
    StreamProvider.autoDispose<List<NoticeModel>>((ref) {
  return ref.watch(firestoreServiceProvider).watchNotices();
});
