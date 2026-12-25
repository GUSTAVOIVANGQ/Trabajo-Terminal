import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/saved_diagram.dart';
import '../services/database_service.dart';
import '../services/diagram_language_service.dart';
import '../services/auth_service.dart';
import '../services/metrics_service.dart';
import '../services/template_translator.dart';
import '../services/tutorial_service.dart';
import 'editor_screen.dart';
import 'profile_screen.dart';
import 'tutorial_list_screen.dart';
import 'interactive_tutorials_screen.dart';
import 'welcome_screen.dart';
import '../widgets/theme_selector_widget.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import 'settings_screen.dart';
import '../l10n/app_text.dart';

class LoadDiagramScreen extends StatefulWidget {
  const LoadDiagramScreen({super.key});

  @override
  State<LoadDiagramScreen> createState() => _LoadDiagramScreenState();
}

class _LoadDiagramScreenState extends State<LoadDiagramScreen> {
  int _currentIndex = 0; // 0: Mis Diagramas, 1: Plantillas, 2: Ajustes
  final DatabaseService _databaseService = DatabaseService();
  final MetricsService _metricsService = MetricsService();
  final TutorialService _tutorialService = TutorialService();
  final AuthService _authService = AuthService();
  List<SavedDiagram> _diagrams = [];
  List<SavedDiagram> _templates = [];

  /// Nombre original de cada plantilla, para contarla igual en las métricas
  /// sea cual sea el idioma.
  Map<int?, String> _templateNames = {};
  bool _isLoading = true;
  bool _hasShownWelcome = false;
  final TextEditingController _searchController = TextEditingController();

  final GlobalKey _bottomNavKey = GlobalKey();
  final GlobalKey _createBtnKey = GlobalKey();
  final GlobalKey _tutorialsFabKey = GlobalKey();
  final GlobalKey _interactiveTutorialsFabKey = GlobalKey();
  final GlobalKey _profileKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadData();
    _checkFirstTime();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String? _getCurrentUserId() {
    final user = _authService.currentUser;
    if (user == null) return null;
    return user.isGuest ? 'guest_${user.uid}' : user.uid;
  }

  String _getTutorialUserKey() {
    final user = _authService.currentUser;
    if (user == null || user.isGuest) return 'guest';
    return user.uid;
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final userId = _getCurrentUserId();
      final diagrams = await _databaseService.getAllDiagrams(userId: userId);
      final templates = await _databaseService.getAllTemplates();
      final language = DiagramLanguageService().language;
      setState(() {
        _diagrams = diagrams;
        _templates = [
          for (final template in templates)
            TemplateTranslator.translate(template, language),
        ];
        _templateNames = {
          for (final template in templates) template.id: template.name,
        };
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(tr('Error cargando diagramas: {0}', [e.toString()]))),
        );
      }
    }
  }

  Future<void> _checkFirstTime() async {
    final tutorialUserKey = _getTutorialUserKey();
    final isFirstTime =
        await _tutorialService.isFirstTime(userId: tutorialUserKey);
    if (isFirstTime && mounted && !_hasShownWelcome) {
      _hasShownWelcome = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => WelcomeScreen(
                userId: tutorialUserKey,
                onComplete: () {
                  Navigator.of(context).pop();
                  Future.delayed(const Duration(milliseconds: 500), () {
                    if (mounted) _showAppTour();
                  });
                },
              ),
            ),
          );
        }
      });
    }
  }

  void _showAppTour() {
    List<TargetFocus> targets = [];

    targets.add(TargetFocus(
      identify: "bottomNav",
      keyTarget: _bottomNavKey,
      alignSkip: Alignment.topRight,
      shape: ShapeLightFocus.RRect,
      contents: [
        TargetContent(
          align: ContentAlign.top,
          builder: (context, controller) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr("Navegación Principal"),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(
                    tr("Alterna entre tus diagramas y las plantillas disponibles."),
                    style: const TextStyle(color: Colors.white, fontSize: 16)),
              ],
            );
          },
        )
      ],
    ));

    targets.add(TargetFocus(
      identify: "createBtn",
      keyTarget: _createBtnKey,
      alignSkip: Alignment.topRight,
      shape: ShapeLightFocus.RRect,
      radius: 16,
      contents: [
        TargetContent(
          align: ContentAlign.bottom,
          builder: (context, controller) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr("Nuevo Diagrama"),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(tr("Toca aquí para abrir el editor y comenzar a crear."),
                    style: const TextStyle(color: Colors.white, fontSize: 16)),
              ],
            );
          },
        )
      ],
    ));

    targets.add(TargetFocus(
      identify: "tutorialsFab",
      keyTarget: _tutorialsFabKey,
      alignSkip: Alignment.topRight,
      contents: [
        TargetContent(
          align: ContentAlign.top,
          builder: (context, controller) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr("Guías de Uso"),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(tr("Aquí puedes leer sobre cómo funciona la aplicación."),
                    style: const TextStyle(color: Colors.white, fontSize: 16)),
              ],
            );
          },
        )
      ],
    ));

    targets.add(TargetFocus(
      identify: "interactiveTutorialsFab",
      keyTarget: _interactiveTutorialsFabKey,
      alignSkip: Alignment.topRight,
      contents: [
        TargetContent(
          align: ContentAlign.top,
          builder: (context, controller) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr("Tutoriales Interactivos"),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(
                    tr("Guías interactivas paso a paso para dominar el editor."),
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: _currentIndex == 2
          ? const SettingsScreen(embedded: true)
          : Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? const [
                          Color(0xFF0F172A),
                          Color(0xFF1E1B4B),
                          Color(0xFF020617)
                        ]
                      : const [
                          Color(0xFFD8F2EE),
                          Color(0xFFF3E7FC),
                          Color(0xFFF0F6FF)
                        ],
                  stops: const [0.1, 0.6, 0.9],
                ),
              ),
              child: SafeArea(
                child: Stack(
                  children: [
                    Column(
                      children: [
                        _buildHeader(),
                        Expanded(
                          child: _buildBodyContent(),
                        ),
                      ],
                    ),
                    // Floating Action Buttons for tutorials
                    Positioned(
                      bottom: 16,
                      right: 16,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FloatingActionButton.small(
                            key: _interactiveTutorialsFabKey,
                            heroTag: 'interactive_tutorials_fab',
                            backgroundColor: Colors.teal,
                            child: const Icon(Icons.play_lesson,
                                color: Colors.white),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const InteractiveTutorialsScreen()),
                              );
                            },
                            tooltip: tr('Tutoriales interactivos'),
                          ),
                          const SizedBox(height: 8),
                          FloatingActionButton.small(
                            key: _tutorialsFabKey,
                            heroTag: 'tutorials_fab',
                            backgroundColor: Colors.deepPurple,
                            child: const Icon(Icons.quiz, color: Colors.white),
                            onPressed: () async {
                              final result = await Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const TutorialListScreen()),
                              );
                              if (result == 'start_tour' && mounted) {
                                Future.delayed(
                                    const Duration(milliseconds: 300), () {
                                  if (mounted) _showAppTour();
                                });
                              }
                            },
                            tooltip: tr('Guías de Uso'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: Container(
        key: _bottomNavKey,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            if (index == _currentIndex) return;
            final leavingSettings = _currentIndex == 2;
            setState(() {
              _currentIndex = index;
            });
            if (leavingSettings) _loadData();
          },
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          elevation: 0,
          selectedItemColor: isDark ? const Color(0xFF34D399) : Colors.teal,
          unselectedItemColor: isDark ? Colors.grey[400] : Colors.grey,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home),
              label: tr('Mis Diagramas'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.file_copy_outlined),
              activeIcon: const Icon(Icons.file_copy),
              label: tr('Plantillas'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.settings_outlined),
              activeIcon: const Icon(Icons.settings),
              label: tr('Ajustes'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Flowcode',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Colors.black87,
                  letterSpacing: -0.5,
                ),
              ),
              Row(
                children: [
                  const ThemeToggleButton(),
                  const SizedBox(width: 8),
                  GestureDetector(
                    key: _profileKey,
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (context) => const ProfileScreen()),
                      );
                      if (mounted) _loadData();
                    },
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor:
                          isDark ? Colors.grey[800] : Colors.black54,
                      child: const Icon(Icons.person,
                          color: Colors.white, size: 20),
                    ),
                  ),
                ],
              )
            ],
          ),
          const SizedBox(height: 16),
          // Search Bar
          Container(
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF1E293B).withOpacity(0.9)
                  : Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}),
              // Sin esto, el teclado reaparece al volver del editor.
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
              decoration: InputDecoration(
                hintText: tr('Buscar por nombre'),
                hintStyle:
                    TextStyle(color: isDark ? Colors.grey[400] : Colors.grey),
                prefixIcon: Icon(Icons.search,
                    color: isDark ? Colors.grey[400] : Colors.grey),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: tr('Borrar búsqueda'),
                        color: isDark ? Colors.grey[400] : Colors.grey,
                        onPressed: () => setState(_searchController.clear),
                      ),
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // New Flowchart Button
          GestureDetector(
            key: _createBtnKey,
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const EditorScreen()),
              );
              if (mounted) _loadData();
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF20B2AA),
                    Color(0xFF9370DB)
                  ], // Teal a Morado
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF9370DB).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  )
                ],
              ),
              child: Column(
                children: [
                  const Icon(Icons.add_circle, color: Colors.white, size: 32),
                  const SizedBox(height: 4),
                  Text(
                    tr('Nuevo Diagrama'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isHome = _currentIndex == 0;
    final allItems = isHome ? _diagrams : _templates;
    final query = _searchController.text;
    final items = allItems.where((item) => item.matchesSearch(query)).toList();
    final title = isHome ? tr('Mis Diagramas') : tr('Plantillas Disponibles');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(
                    allItems.isNotEmpty
                        ? tr('Ningún nombre coincide con "{0}"', [query.trim()])
                        : isHome
                            ? tr('No hay diagramas guardados')
                            : tr('No hay plantillas disponibles'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey[700]),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(
                      20, 0, 20, 80), // 80 bottom padding for FABs
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    return _buildDiagramCard(items[index], canDelete: isHome);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildDiagramCard(SavedDiagram item, {bool canDelete = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () async {
        if (!canDelete) {
          _metricsService.trackUserAction(
            action: 'plantilla_usada',
            category: 'templates',
            metadata: {
              'template_name': _templateNames[item.id] ?? item.name,
              'template_id': item.id.toString(),
            },
          );
        }
        await Navigator.of(context).push(
          MaterialPageRoute(
              builder: (context) => EditorScreen(initialDiagram: item)),
        );
        if (mounted) _loadData();
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF1E293B).withOpacity(0.9)
              : Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Preview Area (simulated)
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF334155) : Colors.grey[100],
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Icon(
                        item.isTemplate ? Icons.article : Icons.account_tree,
                        size: 48,
                        color: item.isTemplate
                            ? Colors.amber[300]
                            : const Color(0xFF9370DB).withOpacity(0.5),
                      ),
                    ),
                    if (canDelete)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Material(
                          color: Colors.transparent,
                          child: IconButton(
                            icon: const Icon(Icons.more_vert, size: 20),
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                            onPressed: () {
                              _showDiagramOptions(item);
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // Text Area
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('dd/MM/yy').format(item.updatedAt),
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDiagramOptions(SavedDiagram diagram) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: Text(tr('Eliminar diagrama'),
                    style: const TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDeleteDiagram(diagram);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDeleteDiagram(SavedDiagram diagram) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('Eliminar diagrama')),
        content: Text(
            tr('¿Estás seguro de que deseas eliminar "{0}"?', [diagram.name])),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(tr('Cancelar')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(tr('Eliminar')),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await _databaseService.deleteDiagram(diagram.id!);
        setState(() {
          _diagrams.removeWhere((d) => d.id == diagram.id);
        });
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(tr('Diagrama eliminado'))));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(tr('Error eliminando diagrama: {0}', [e.toString()]))),
        );
      }
    }
  }
}
