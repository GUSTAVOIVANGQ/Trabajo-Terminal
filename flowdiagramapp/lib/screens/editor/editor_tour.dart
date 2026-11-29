part of '../editor_screen.dart';

/// Recorrido guiado que se muestra la primera vez que se abre el editor.
mixin _EditorTourMixin on _EditorScreenStateBase {
  Future<void> _checkFirstTimeEditor() async {
    final prefs = await SharedPreferences.getInstance();
    final hasShown = prefs.getBool('tutorial_shown_editor') ?? false;
    if (!hasShown && mounted) {
      await prefs.setBool('tutorial_shown_editor', true);
      _showEditorTour();
    }
  }

  void _showEditorTour() {
    List<TargetFocus> targets = [];

    targets.add(TargetFocus(
      identify: "sidePanel",
      keyTarget: _editorSidePanelKey,
      shape: ShapeLightFocus.RRect,
      alignSkip: Alignment.topRight,
      contents: [
        TargetContent(
          align: ContentAlign.custom,
          customPosition: CustomTargetContentPosition(
            left: 110, // Just to the right of the side panel
            top: MediaQuery.of(context).size.height * 0.3,
          ),
          builder: (context, controller) {
            return Container(
              width: MediaQuery.of(context).size.width -
                  130, // Fit the remaining screen
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Panel de Herramientas",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Text(
                      "Aquí encontrarás todos los nodos disponibles. Solo toca uno para agregarlo al diagrama.",
                      style: TextStyle(color: Colors.white, fontSize: 16)),
                ],
              ),
            );
          },
        )
      ],
    ));

    targets.add(TargetFocus(
      identify: "canvas",
      keyTarget: _canvasKey,
      shape: ShapeLightFocus.RRect,
      contents: [
        TargetContent(
          align: ContentAlign.custom,
          customPosition: CustomTargetContentPosition(
            left: 40,
            top: MediaQuery.of(context).size.height * 0.3,
          ),
          builder: (context, controller) {
            return Container(
              width: MediaQuery.of(context).size.width - 80,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Área de Trabajo",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Text(
                      "Este es tu lienzo. Arrastra los nodos para moverlos. Si mantienes presionado un nodo, podrás arrastrar una flecha para conectarlo con otro.",
                      style: TextStyle(color: Colors.white, fontSize: 16)),
                ],
              ),
            );
          },
        )
      ],
    ));

    targets.add(TargetFocus(
      identify: "save",
      keyTarget: _editorSaveKey,
      contents: [
        TargetContent(
          align: ContentAlign.bottom,
          builder: (context, controller) {
            return const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Guardar Progreso",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                SizedBox(height: 10),
                Text(
                    "Guarda tu diagrama para no perder el trabajo. Si tienes autoguardado activado, se hará solo.",
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              ],
            );
          },
        )
      ],
    ));

    targets.add(TargetFocus(
      identify: "compile",
      keyTarget: _editorCompileKey,
      contents: [
        TargetContent(
          align: ContentAlign.bottom,
          builder: (context, controller) {
            return const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Magia: Generar Código",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                SizedBox(height: 10),
                Text(
                    "Presiona aquí para validar tu diagrama y convertirlo automáticamente a código fuente funcional en lenguaje C.",
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              ],
            );
          },
        )
      ],
    ));

    targets.add(TargetFocus(
      identify: "zoom",
      keyTarget: _editorZoomKey,
      shape: ShapeLightFocus.RRect,
      contents: [
        TargetContent(
          align: ContentAlign.top,
          builder: (context, controller) {
            return const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Control de Vista",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                SizedBox(height: 10),
                Text(
                    "Usa estos botones para acercar, alejar o centrar el diagrama en la pantalla.",
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              ],
            );
          },
        )
      ],
    ));

    TutorialCoachMark(
      targets: targets,
      colorShadow: Colors.black,
      textSkip: "SALTAR",
      paddingFocus: 10,
      opacityShadow: 0.8,
    ).show(context: context);
  }
}
