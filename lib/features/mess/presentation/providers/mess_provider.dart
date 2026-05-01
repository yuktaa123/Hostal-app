import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../models/mess_menu_model.dart';
import '../../../../providers/auth_provider.dart';

/// Streams the current week's mess menu.
final messMenuProvider = StreamProvider.autoDispose<MessMenuModel?>((ref) {
  return ref.watch(firestoreServiceProvider).watchCurrentWeekMenu();
});
