import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app/codlivo_snake_app.dart';
import 'services/preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString(
      'assets/fonts/OFL-Vazirmatn.txt',
    );
    yield LicenseEntryWithLineBreaks(['Vazirmatn'], license);
  });
  final preferences = await PreferencesController.load();
  runApp(CodlivoSnakeApp(preferences: preferences));
}
