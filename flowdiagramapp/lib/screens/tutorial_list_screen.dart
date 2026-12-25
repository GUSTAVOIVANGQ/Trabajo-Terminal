import 'package:flutter/material.dart';
import '../models/tutorial_step.dart';
import '../services/tutorial_service.dart';
import '../widgets/tutorial_widget.dart';
import '../widgets/gradient_scaffold.dart';
import '../l10n/app_text.dart';

/// Pantalla que muestra la lista de todas las guías de uso disponibles
class TutorialListScreen extends StatefulWidget {
  const TutorialListScreen({super.key});

  @override
  State<TutorialListScreen> createState() => _TutorialListScreenState();
}

class _TutorialListScreenState extends State<TutorialListScreen> {
  final TutorialService _tutorialService = TutorialService();
  late List<TutorialPage> _allTutorials;
  Map<String, bool> _completionStatus = {};

  @override
  void initState() {
    super.initState();
    _allTutorials = _tutorialService.getAllTutorials();
    _loadCompletionStatus();
  }

  Future<void> _loadCompletionStatus() async {
    final status = <String, bool>{};
    for (var tutorial in _allTutorials) {
      status[tutorial.id] =
          await _tutorialService.isTutorialCompleted(tutorial.id);
    }
    if (mounted) {
      setState(() {
        _completionStatus = status;
      });
    }
  }

  List<TutorialPage> _getTutorialsByCategory(TutorialCategory category) {
    return _allTutorials
        .where((tutorial) => tutorial.category == category)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: tr('Guías de Uso'),
      actions: [
        IconButton(
          icon: const Icon(Icons.info_outline, color: Colors.white),
          onPressed: _showAboutDialog,
          tooltip: tr('Acerca de la applicación'),
        ),
      ],
      body: Container(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildWelcomeCard(),
            const SizedBox(height: 16),
            _buildAppTourCard(),
            const SizedBox(height: 24),
            _buildCategorySection(
              tr('Comenzar'),
              TutorialCategory.welcome,
              Icons.waving_hand,
              Colors.blue,
            ),
            const SizedBox(height: 16),
            _buildCategorySection(
              tr('Funcionalidades Principales'),
              TutorialCategory.basics,
              Icons.explore,
              Colors.green,
            ),
            const SizedBox(height: 16),
            _buildCategorySection(
              tr('Símbolos de Nodos'),
              TutorialCategory.nodes,
              Icons.account_tree,
              Colors.purple,
            ),
            const SizedBox(height: 16),
            _buildCategorySection(
              tr('Conexiones'),
              TutorialCategory.connections,
              Icons.share,
              Colors.orange,
            ),
            const SizedBox(height: 16),
            _buildCategorySection(
              tr('Validación'),
              TutorialCategory.validation,
              Icons.check_circle_outline,
              Colors.teal,
            ),
            const SizedBox(height: 16),
            _buildCategorySection(
              tr('Generación de Código'),
              TutorialCategory.codeGeneration,
              Icons.code,
              Colors.indigo,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).colorScheme.primary,
              Theme.of(context).colorScheme.secondary,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.help_outline,
              color: Colors.white,
              size: 40,
            ),
            const SizedBox(height: 12),
            Text(
              tr('Centro de Ayuda'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tr('Aquí encontrarás guías para crear diagramas de flujo y usar las funciones de la aplicación.'),
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 16,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.emoji_events, color: Colors.amber, size: 20),
                const SizedBox(width: 8),
                Text(
                  tr('{0}/{1} completadas', [
                    _completionStatus.values
                        .where((completed) => completed)
                        .length,
                    _allTutorials.length
                  ]),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppTourCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          Navigator.of(context).pop('start_tour');
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.explore,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('Tour interactivo de la App'),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tr('Un recorrido rápido por las áreas principales de la aplicación.'),
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySection(
    String title,
    TutorialCategory category,
    IconData icon,
    Color color,
  ) {
    final tutorials = _getTutorialsByCategory(category);
    if (tutorials.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...tutorials.map((tutorial) => _buildTutorialCard(tutorial, color)),
      ],
    );
  }

  Widget _buildTutorialCard(TutorialPage tutorial, Color categoryColor) {
    final isCompleted = _completionStatus[tutorial.id] ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _openTutorial(tutorial),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icono de estado
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? Colors.green.withOpacity(0.1)
                      : categoryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isCompleted ? Icons.check_circle : Icons.play_circle_outline,
                  color: isCompleted ? Colors.green : categoryColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              // Información del tutorial
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tutorial.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tutorial.subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 14,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.6),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          tr('{0} min', [tutorial.estimatedMinutes]),
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.6),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.article_outlined,
                          size: 14,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.6),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          tr('{0} pasos', [tutorial.steps.length]),
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Flecha
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openTutorial(TutorialPage tutorial) {
    showDialog(
      context: context,
      builder: (context) => TutorialWidget(
        tutorial: tutorial,
        onComplete: () {
          _loadCompletionStatus();
        },
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('Acerca de las Guías')),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tr('Propósito de las Guías'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                tr('Estas guías están diseñadas para ayudarte a familiarizarte con las funcionalidades de la aplicación de forma rápida y sencilla.'),
              ),
              const SizedBox(height: 16),
              Text(
                tr('¿Qué encontrarás aquí?'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(tr('• Descripción de los símbolos y su uso.')),
              Text(tr('• Cómo realizar diferentes operaciones.')),
              Text(tr('• Ejemplos de diagramas de flujo.')),
              Text(tr('• Cómo seguir el flujo de un diagrama.')),
              const SizedBox(height: 16),
              Text(
                tr('Explora las guías a tu ritmo para sacar el máximo provecho de la aplicación.'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr('Entendido')),
          ),
        ],
      ),
    );
  }
}
