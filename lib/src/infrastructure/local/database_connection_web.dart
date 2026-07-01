// Drift's current simple WebDatabase API is marked deprecated in favor of the
// wasm API, but it keeps this MVP deployable without extra web assets.
// ignore_for_file: deprecated_member_use

import 'package:drift/drift.dart';
import 'package:drift/web.dart';

QueryExecutor openConnection() {
  return WebDatabase('trackiva');
}
