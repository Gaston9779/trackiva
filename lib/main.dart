import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:trackiva/src/presentation/app/trackiva_app.dart';

void main() {
  runApp(const ProviderScope(child: TrackIvaApp()));
}
