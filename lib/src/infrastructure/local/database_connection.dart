import 'package:drift/drift.dart';

import 'package:trackiva/src/infrastructure/local/database_connection_stub.dart'
    if (dart.library.io) 'package:trackiva/src/infrastructure/local/database_connection_io.dart'
    if (dart.library.html) 'package:trackiva/src/infrastructure/local/database_connection_web.dart';

QueryExecutor openDatabaseConnection() => openConnection();
