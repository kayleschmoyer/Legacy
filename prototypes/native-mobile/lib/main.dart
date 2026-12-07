import 'package:flutter/foundation.dart' show kIsWeb;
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
          builder: (context, child) {
            if (!kIsWeb || child == null) return child ?? const SizedBox.shrink();
            return LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth <= 520) return child;
                return ColoredBox(
                  color: const Color(0xFF060911),
                  child: Center(
                    child: Container(
                      width: 412,
                      height: constraints.maxHeight.clamp(680.0, 860.0),
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(42),
                        border: Border.all(
                          color: const Color(0xFF2F3B53),
                          width: 4,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0xAA000000),
                            blurRadius: 48,
                            offset: Offset(0, 20),
                          ),
                        ],
                      ),
                      child: child,
                    ),
                  ),
                );
              },
            );
          },
          home: LegacyAppShell(controller: _controller),
        );
      },
    );
  }
}
