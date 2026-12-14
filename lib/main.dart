import 'package:flutter/material.dart';

import 'app.dart';
import 'l10n/translations.dart';

/// Käpp — dog park and dog care app (TalTech ICD0018).
///
/// The app runs on sample data only (lib/data/demo_data.dart). See docs/ARHITEKTUUR.md for
/// how the code is organised.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Translations.preload();
  runApp(const KappApp());
}
