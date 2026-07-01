import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trackiva/src/infrastructure/local/app_database.dart';
import 'package:trackiva/src/infrastructure/local/database_connection.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(openDatabaseConnection());
  ref.onDispose(database.close);
  return database;
});
