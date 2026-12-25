import 'package:flutter/widgets.dart';
import '../services/diagram_language_service.dart';

/// Vuelve a dibujar toda la app cuando cambia el idioma.
///
/// Conserva la pantalla abierta y su estado. Un simple `setState` no basta:
/// las pantallas `const` no se vuelven a construir.
class LanguageScope extends StatefulWidget {
  const LanguageScope({super.key, required this.child});

  final Widget child;

  @override
  State<LanguageScope> createState() => _LanguageScopeState();
}

class _LanguageScopeState extends State<LanguageScope> {
  final DiagramLanguageService _service = DiagramLanguageService();

  @override
  void initState() {
    super.initState();
    _service.addListener(_rebuildAll);
  }

  @override
  void dispose() {
    _service.removeListener(_rebuildAll);
    super.dispose();
  }

  void _rebuildAll() {
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    context.visitChildElements(rebuild);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
