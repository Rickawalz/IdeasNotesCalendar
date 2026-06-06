import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_database.dart';

final localDatabaseProvider = Provider<LocalDatabase>((ref) {
  return LocalDatabase();
});

