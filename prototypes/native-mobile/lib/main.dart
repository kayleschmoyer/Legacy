import 'package:material_ui/material_ui.dart';
import 'package:legacy_native_prototype/screens/app_shell.dart';
import 'package:legacy_native_prototype/state/app_controller.dart';
import 'package:legacy_native_prototype/theme/legacy_tokens.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LegacyNativePrototypeApp());
}

class LegacyNativePrototypeApp extends StatefulWidget {
  const LegacyNativePrototypeApp({this.controller, super.key});

  final AppController? controller;

  @override
  State<LegacyNativePrototypeApp> createState() =>
      _LegacyNativePrototypeAppState();
}

class _LegacyNativePrototypeAppState extends State<LegacyNativePrototypeApp> {
  late final AppController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? AppController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Legacy Sports — Native Prototype',
          debugShowCheckedModeBanner: false,
          themeMode: _controller.themeMode,
          theme: buildLegacyTheme(Brightness.light),
          darkTheme: buildLegacyTheme(Brightness.dark),
          home: LegacyAppShell(controller: _controller),
        );
      },
    );
  }
}
