part of '../profile_screen.dart';

/// Recorrido guiado que se muestra la primera vez que se abre el perfil.
mixin _ProfileTourMixin on _ProfileScreenStateBase {
  Future<void> _checkFirstTimeProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final hasShown = prefs.getBool('tutorial_shown_profile') ?? false;
    if (!hasShown && mounted) {
      await prefs.setBool('tutorial_shown_profile', true);
      _showProfileTour();
    }
  }

  void _showProfileTour() {
    List<TargetFocus> targets = [];

    targets.add(TargetFocus(
      identify: "avatar",
      keyTarget: _avatarKey,
      shape: ShapeLightFocus.RRect,
      contents: [
        TargetContent(
          align: ContentAlign.bottom,
          builder: (context, controller) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(tr("Personaliza tu perfil"),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(
                    tr("Aquí puedes ver tu información básica y cambiar tu foto de perfil tocando el ícono de cámara."),
                    style: const TextStyle(color: Colors.white, fontSize: 16)),
              ],
            );
          },
        )
      ],
    ));

    targets.add(TargetFocus(
      identify: "settings",
      keyTarget: _settingsKey,
      shape: ShapeLightFocus.RRect,
      contents: [
        TargetContent(
          align: ContentAlign.top,
          builder: (context, controller) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(tr("Configuración de la app"),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(tr("Ajusta el tema, autoguardado y permisos."),
                    style: const TextStyle(color: Colors.white, fontSize: 16)),
              ],
            );
          },
        )
      ],
    ));

    targets.add(TargetFocus(
      identify: "sync",
      keyTarget: _syncKey,
      shape: ShapeLightFocus.RRect,
      contents: [
        TargetContent(
          align: ContentAlign.top,
          builder: (context, controller) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(tr("Sincronización y datos"),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(tr("Respalda tus diagramas en la nube."),
                    style: const TextStyle(color: Colors.white, fontSize: 16)),
              ],
            );
          },
        )
      ],
    ));

    TutorialCoachMark(
      targets: targets,
      colorShadow: Colors.black,
      textSkip: tr("SALTAR"),
      paddingFocus: 10,
      opacityShadow: 0.8,
    ).show(context: context);
  }
}
