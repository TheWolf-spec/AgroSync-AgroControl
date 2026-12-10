import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'bloc/agro_bloc.dart';
import 'bloc/agro_event.dart';
import 'bloc/agro_state.dart';
import 'screens/lotes_screen.dart';
import 'screens/protocolos_recall_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AgroControlApp());
}

class AgroControlApp extends StatelessWidget {
  const AgroControlApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgroControl Uriondo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF4A148C),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF4A148C),
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const AgroHomeShell(),
    );
  }
}

class AgroHomeShell extends StatefulWidget {
  const AgroHomeShell({super.key});

  @override
  State<AgroHomeShell> createState() => _AgroHomeShellState();
}

class _AgroHomeShellState extends State<AgroHomeShell> {
  late final AgroBloc _bloc;
  StreamSubscription<AgroState>? _msgSub;
  int _tabActual = 0;

  @override
  void initState() {
    super.initState();
    _bloc = AgroBloc();
    _msgSub = _bloc.stream.listen((state) {
      final mensaje = state.mensajeError ?? state.mensajeExito;
      if (mensaje != null && mounted) {
        final esError = state.mensajeError != null;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(mensaje),
              backgroundColor:
                  esError ? Theme.of(context).colorScheme.error : null,
            ),
          );
        _bloc.dispatch(const LimpiarMensajesEvent());
      }
    });
    _bloc.dispatch(const CargarLotesEvent());
  }

  @override
  void dispose() {
    _msgSub?.cancel();
    _bloc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _tabActual == 0
              ? 'AgroControl • Uriondo'
              : 'Protocolos • Active Recall',
        ),
      ),
      body: StreamBuilder<AgroState>(
        initialData: _bloc.state,
        stream: _bloc.stream,
        builder: (context, snapshot) {
          final state = snapshot.data ?? _bloc.state;
          return _tabActual == 0
              ? LotesScreen(
                  state: state,
                  onEvent: _bloc.dispatch,
                )
              : ProtocolosRecallScreen(
                  recall: state.recall,
                  onEvent: _bloc.dispatch,
                );
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabActual,
        onDestinationSelected: (index) {
          setState(() => _tabActual = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.agriculture_outlined),
            selectedIcon: Icon(Icons.agriculture),
            label: 'Lotes CRUD',
          ),
          NavigationDestination(
            icon: Icon(Icons.psychology_outlined),
            selectedIcon: Icon(Icons.psychology),
            label: 'Protocolos',
          ),
        ],
      ),
    );
  }
}