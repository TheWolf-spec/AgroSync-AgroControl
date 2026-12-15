import 'package:material_ui/material_ui.dart';

import 'offline_sync/database.dart';
import 'offline_sync/offline_sync_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AgroControlOfflineApp());
}

class AgroControlOfflineApp extends StatefulWidget {
  const AgroControlOfflineApp({super.key});

  @override
  State<AgroControlOfflineApp> createState() => _AgroControlOfflineAppState();
}

class _AgroControlOfflineAppState extends State<AgroControlOfflineApp> {
  late final AppDatabase _db;

  @override
  void initState() {
    super.initState();
    _db = AppDatabase();
  }

  @override
  void dispose() {
    _db.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgroControl Offline-First',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF4A148C),
        useMaterial3: true,
      ),
      home: OfflineSyncScreen(db: _db),
    );
  }
}