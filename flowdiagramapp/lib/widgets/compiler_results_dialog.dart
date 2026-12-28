import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../compiler/compiler.dart';
import '../models/diagram_validator.dart';
import 'onlinegdb_tab.dart';
import '../l10n/app_text.dart';

part 'compiler_results/results_shared_widgets.dart';
part 'compiler_results/results_overview_tab.dart';
part 'compiler_results/results_analysis_tabs.dart';
part 'compiler_results/results_output_tabs.dart';

/// Dialog that displays comprehensive compiler results with tabs for each phase
class CompilerResultsDialog extends StatefulWidget {
  final CompilationResult result;
  final ValidationResult? structuralResult;

  const CompilerResultsDialog({
    super.key,
    required this.result,
    this.structuralResult,
  });

  @override
  State<CompilerResultsDialog> createState() => _CompilerResultsDialogState();
}

abstract class _CompilerResultsDialogStateBase
    extends State<CompilerResultsDialog> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final GlobalKey<OnlineGdbTabState> _gdbTabKey =
      GlobalKey<OnlineGdbTabState>();
}

class _CompilerResultsDialogState extends _CompilerResultsDialogStateBase
    with
        _ResultsSharedWidgetsMixin,
        _ResultsOverviewTabMixin,
        _ResultsAnalysisTabsMixin,
        _ResultsOutputTabsMixin {
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);
    _tabController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.95,
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: theme.cardColor,
        ),
        child: Column(
          children: [
            // Header with status
            _buildHeader(theme, isDark),

            // Tab bar
            Container(
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[850] : Colors.grey[100],
                border: Border(
                  bottom: BorderSide(
                    color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                  ),
                ),
              ),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                labelColor: theme.primaryColor,
                unselectedLabelColor: Colors.grey,
                indicatorColor: theme.primaryColor,
                tabAlignment: TabAlignment.start,
                tabs: [
                  Tab(
                    icon: const Icon(Icons.dashboard, size: 20),
                    text: tr('General'),
                  ),
                  Tab(
                    icon: const Icon(Icons.text_fields, size: 20),
                    text: tr('Léxico'),
                  ),
                  Tab(
                    icon: const Icon(Icons.account_tree, size: 20),
                    text: tr('Sintáctico'),
                  ),
                  Tab(
                    icon: const Icon(Icons.psychology, size: 20),
                    text: tr('Semántico'),
                  ),
                  Tab(
                    icon: const Icon(Icons.speed, size: 20),
                    text: tr('Optimización'),
                  ),
                  Tab(
                    icon: const Icon(Icons.code, size: 20),
                    text: tr('Código'),
                  ),
                  Tab(
                    icon: const Icon(Icons.open_in_browser, size: 20),
                    text: tr('Ejecutar'),
                  ),
                ],
              ),
            ),

            // Tab content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildOverviewTab(theme, isDark),
                  _buildLexicalTab(theme, isDark),
                  _buildSyntacticTab(theme, isDark),
                  _buildSemanticTab(theme, isDark),
                  _buildOptimizationTab(theme, isDark),
                  _buildCodeTab(theme, isDark),
                  OnlineGdbTab(
                    key: _gdbTabKey,
                    cCode: widget.result.generatedCode ?? '',
                    compilationSuccess: widget.result.success &&
                        (widget.structuralResult?.isValid ?? true),
                  ),
                ],
              ),
            ),

            // Footer with actions
            _buildFooter(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, bool isDark) {
    // Verificar si hay errores en la validación estructural
    final structuralResult = widget.structuralResult;
    final hasStructuralErrors =
        structuralResult != null && !structuralResult.isValid;

    // Si hay errores estructurales, mostrar como error. De lo contrario, usar el estado de compilación
    final success = !hasStructuralErrors && widget.result.success;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: success
            ? Colors.green.withValues(alpha: 0.1)
            : Colors.red.withValues(alpha: 0.1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Icon(
            success ? Icons.check_circle : Icons.error,
            color: success ? Colors.green : Colors.red,
            size: 32,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasStructuralErrors
                      ? tr('Validación Estructural con Errores')
                      : (success
                          ? tr('Compilación Exitosa')
                          : tr('Compilación con Errores')),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: success ? Colors.green[700] : Colors.red[700],
                  ),
                ),
                Text(
                  tr('Tiempo total: {0}ms',
                      [widget.result.metrics.compilationTimeMs]),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(ThemeData theme) {
    final showInsertCode = _tabController.index == 6;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(
          top: BorderSide(
            color: theme.dividerColor,
          ),
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      width: double.infinity,
      // En varios renglones si la letra es grande y no caben juntos.
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: 12,
        runSpacing: 8,
        children: [
          if (showInsertCode)
            OutlinedButton.icon(
              onPressed: () {
                _gdbTabKey.currentState?.reinjectCode();
              },
              icon: const Icon(Icons.upload_rounded),
              label: Text(tr('Insertar código')),
            )
          else
            OutlinedButton.icon(
              onPressed: () {
                // Copy full report
                final report = widget.result.generateReport();
                Clipboard.setData(ClipboardData(text: report));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(tr('Reporte copiado al portapapeles')),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              icon: const Icon(Icons.description),
              label: Text(tr('Copiar Reporte')),
            ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr('Cerrar')),
          ),
        ],
      ),
    );
  }
}
