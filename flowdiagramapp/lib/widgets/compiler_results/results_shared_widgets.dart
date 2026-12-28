part of '../compiler_results_dialog.dart';

/// Widgets reutilizados por las pestañas del diálogo de resultados.
mixin _ResultsSharedWidgetsMixin on _CompilerResultsDialogStateBase {
  // Helper widgets
  Widget _buildSectionTitle(String title, ThemeData theme) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildMetricCard(
    String label,
    String value,
    IconData icon,
    Color color,
    bool isDark,
  ) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTimingBar(CompilationMetrics metrics, bool isDark) {
    final total = metrics.compilationTimeMs.toDouble();
    if (total == 0) return const SizedBox.shrink();

    final phases = [
      (tr('Léxico'), metrics.lexicalTimeMs, Colors.purple),
      (tr('Sintáctico'), metrics.syntacticTimeMs, Colors.blue),
      (tr('Semántico'), metrics.semanticTimeMs, Colors.teal),
      (tr('Optimización'), metrics.optimizationTimeMs, Colors.orange),
    ];

    return Column(
      children: [
        Container(
          height: 24,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: isDark ? Colors.grey[800] : Colors.grey[200],
          ),
          child: Row(
            children: phases.map((phase) {
              final width = (phase.$2 / total).clamp(0.0, 1.0);
              if (width == 0) return const SizedBox.shrink();
              return Flexible(
                flex: (width * 100).round().clamp(1, 100),
                child: Container(
                  decoration: BoxDecoration(
                    color: phase.$3,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: phases.map((phase) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: phase.$3,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  tr('{0}: {1}ms', [phase.$1, phase.$2]),
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTokenRow(Token token, int index, bool isDark) {
    Color typeColor = Colors.grey;

    // Color based on token type
    if (token.type == TokenType.identifier) {
      typeColor = Colors.blue;
    } else if (token.type == TokenType.integerLiteral ||
        token.type == TokenType.floatLiteral) {
      typeColor = Colors.green;
    } else if (token.type == TokenType.stringLiteral) {
      typeColor = Colors.orange;
    } else if (token.type.name.startsWith('kw')) {
      typeColor = Colors.purple;
    } else if (token.type.name.startsWith('op')) {
      typeColor = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.grey[850]?.withValues(alpha: 0.5)
            : Colors.grey[100]?.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '$index',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[500],
                fontFamily: 'monospace',
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: typeColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              token.type.name,
              style: TextStyle(
                fontSize: 10,
                color: typeColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '"${token.lexeme}"',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: isDark ? Colors.grey[300] : Colors.grey[800],
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(CompilerError error, bool isDark) {
    Color color;
    IconData icon;

    switch (error.severity) {
      case CompilerSeverity.error:
        color = Colors.red;
        icon = Icons.error;
        break;
      case CompilerSeverity.warning:
        color = Colors.orange;
        icon = Icons.warning;
        break;
      case CompilerSeverity.info:
        color = Colors.blue;
        icon = Icons.info;
        break;
      case CompilerSeverity.fatal:
        color = Colors.red[900]!;
        icon = Icons.dangerous;
        break;
    }

    final nodeText = widget.result.nodeTextOf(error);
    final line = error.location?.line ?? 1;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      // Sin sombra: se vería a través del color y oscurecería el texto.
      elevation: 0,
      color: color.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: color.withValues(alpha: 0.3)),
      ),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(
          error.message,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
        ),
        subtitle: nodeText != null
            ? Text(
                line > 1
                    ? tr('En el nodo: {0} (línea {1})', [nodeText, line])
                    : tr('En el nodo: {0}', [nodeText]),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey[300] : Colors.grey[800],
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildEmptyState(String message, IconData icon, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(DataType type) {
    switch (type) {
      case DataType.integer:
        return Colors.blue;
      case DataType.float:
        return Colors.green;
      case DataType.char:
        return Colors.purple;
      case DataType.string:
        return Colors.orange;
      case DataType.boolean:
        return Colors.teal;
      case DataType.void_:
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
}
