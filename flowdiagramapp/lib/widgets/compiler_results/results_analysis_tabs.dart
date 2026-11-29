part of '../compiler_results_dialog.dart';

/// Pestañas de las fases de análisis: léxico, sintáctico y semántico.
mixin _ResultsAnalysisTabsMixin
    on _CompilerResultsDialogStateBase, _ResultsSharedWidgetsMixin {
  Widget _buildLexicalTab(ThemeData theme, bool isDark) {
    // Requerir validación estructural antes de mostrar fases
    if (widget.structuralResult != null && !widget.structuralResult!.isValid) {
      return _buildEmptyState(
        'La validación estructural falló. Corrige los errores antes de ejecutar el análisis léxico.',
        Icons.error,
        isDark,
      );
    }
    final lexicalResult = widget.result.lexicalResult;

    if (lexicalResult == null) {
      return _buildEmptyState(
        'No hay resultados de análisis léxico',
        Icons.text_fields,
        isDark,
      );
    }

    // Count token types
    final identifierCount = lexicalResult.allTokens
        .where((t) => t.type == TokenType.identifier)
        .length;
    final literalCount = lexicalResult.allTokens
        .where((t) =>
            t.type == TokenType.integerLiteral ||
            t.type == TokenType.floatLiteral ||
            t.type == TokenType.stringLiteral)
        .length;
    final operatorCount = lexicalResult.allTokens
        .where((t) => t.type.name.startsWith('op'))
        .length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary cards
          _buildSectionTitle('📊 Resumen del Análisis Léxico', theme),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildMetricCard(
                'Tokens',
                '${lexicalResult.tokenCount}',
                Icons.text_fields,
                Colors.purple,
                isDark,
              ),
              _buildMetricCard(
                'Identificadores',
                '$identifierCount',
                Icons.label,
                Colors.blue,
                isDark,
              ),
              _buildMetricCard(
                'Literales',
                '$literalCount',
                Icons.format_quote,
                Colors.green,
                isDark,
              ),
              _buildMetricCard(
                'Operadores',
                '$operatorCount',
                Icons.calculate,
                Colors.orange,
                isDark,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Token stream
          _buildSectionTitle('🔤 Flujo de Tokens', theme),
          const SizedBox(height: 12),
          Container(
            height: 300,
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[900] : Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
              ),
            ),
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: lexicalResult.allTokens.length,
              itemBuilder: (context, index) {
                final token = lexicalResult.allTokens[index];
                return _buildTokenRow(token, index, isDark);
              },
            ),
          ),

          const SizedBox(height: 24),

          // Node results
          _buildSectionTitle('📦 Tokens por Nodo', theme),
          const SizedBox(height: 12),
          ...lexicalResult.nodeResults.map((nodeResult) {
            return ExpansionTile(
              title: Text(
                'Nodo: ${nodeResult.nodeType.name}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${nodeResult.tokens.length} tokens • ${nodeResult.originalText}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              children: nodeResult.tokens
                  .asMap()
                  .entries
                  .map((e) => Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: _buildTokenRow(e.value, e.key, isDark),
                      ))
                  .toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSyntacticTab(ThemeData theme, bool isDark) {
    if (widget.structuralResult != null && !widget.structuralResult!.isValid) {
      return _buildEmptyState(
        'La validación estructural falló. Corrige los errores antes de ejecutar el análisis sintáctico.',
        Icons.error,
        isDark,
      );
    }
    final syntaxResult = widget.result.syntaxResult;
    final ast = widget.result.ast;

    if (syntaxResult == null) {
      return _buildEmptyState(
        'No hay resultados de análisis sintáctico',
        Icons.account_tree,
        isDark,
      );
    }

    final totalNodes = syntaxResult.nodeResults.length;
    final expressionCount = syntaxResult.totalStatements;
    final statementCount = syntaxResult.totalStatements;
    final errorCount = syntaxResult.getErrorCount(CompilerSeverity.error);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary
          _buildSectionTitle('📊 Resumen del Análisis Sintáctico', theme),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildMetricCard(
                'Nodos AST',
                '$totalNodes',
                Icons.account_tree,
                Colors.blue,
                isDark,
              ),
              _buildMetricCard(
                'Expresiones',
                '$expressionCount',
                Icons.functions,
                Colors.purple,
                isDark,
              ),
              _buildMetricCard(
                'Sentencias',
                '$statementCount',
                Icons.code,
                Colors.teal,
                isDark,
              ),
              _buildMetricCard(
                'Errores',
                '$errorCount',
                Icons.error,
                errorCount > 0 ? Colors.red : Colors.green,
                isDark,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // AST visualization
          _buildSectionTitle('🌳 Árbol de Sintaxis Abstracta (AST)', theme),
          const SizedBox(height: 12),
          if (ast != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[900] : Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                ),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SelectableText(
                  ast.toTreeString(),
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: isDark ? Colors.green[300] : Colors.green[800],
                  ),
                ),
              ),
            ),

          const SizedBox(height: 24),

          // Node analysis results
          _buildSectionTitle('📋 Análisis por Nodo', theme),
          const SizedBox(height: 12),
          ...syntaxResult.nodeResults.map((nodeResult) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(
                  nodeResult.isValid ? Icons.check_circle : Icons.error_outline,
                  color: nodeResult.isValid ? Colors.green : Colors.red,
                ),
                title: Text('Nodo: ${nodeResult.nodeType}'),
                subtitle: Text(
                  nodeResult.isValid
                      ? 'Sintaxis válida - ${nodeResult.statements.length} sentencias'
                      : nodeResult.errors.map((e) => e.message).join(', '),
                ),
                trailing: nodeResult.statements.isNotEmpty
                    ? const Chip(label: Text('AST'))
                    : null,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSemanticTab(ThemeData theme, bool isDark) {
    if (widget.structuralResult != null && !widget.structuralResult!.isValid) {
      return _buildEmptyState(
        'La validación estructural falló. Corrige los errores antes de ejecutar el análisis semántico.',
        Icons.error,
        isDark,
      );
    }
    final semanticResult = widget.result.semanticResult;
    final symbolTable = widget.result.symbolTable;

    if (semanticResult == null) {
      return _buildEmptyState(
        'No hay resultados de análisis semántico',
        Icons.psychology,
        isDark,
      );
    }

    // Count variables
    final variableCount = symbolTable?.allSymbols
            .where((s) => s.category == SymbolCategory.variable)
            .length ??
        0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary
          _buildSectionTitle('📊 Resumen del Análisis Semántico', theme),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildMetricCard(
                'Símbolos',
                '${symbolTable?.symbolCount ?? 0}',
                Icons.table_chart,
                Colors.teal,
                isDark,
              ),
              _buildMetricCard(
                'Variables',
                '$variableCount',
                Icons.data_object,
                Colors.blue,
                isDark,
              ),
              _buildMetricCard(
                'Errores',
                '${semanticResult.errorCount}',
                Icons.error,
                semanticResult.errorCount > 0 ? Colors.red : Colors.green,
                isDark,
              ),
              _buildMetricCard(
                'Advertencias',
                '${semanticResult.warningCount}',
                Icons.warning,
                semanticResult.warningCount > 0 ? Colors.orange : Colors.green,
                isDark,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Symbol table
          if (symbolTable != null && symbolTable.allSymbols.isNotEmpty) ...[
            _buildSectionTitle('📋 Tabla de Símbolos', theme),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                ),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(
                    isDark ? Colors.grey[850] : Colors.grey[100],
                  ),
                  columns: const [
                    DataColumn(label: Text('Nombre')),
                    DataColumn(label: Text('Tipo')),
                    DataColumn(label: Text('Categoría')),
                    DataColumn(label: Text('Inicializado')),
                    DataColumn(label: Text('Usado')),
                    DataColumn(label: Text('Scope')),
                  ],
                  rows: symbolTable.allSymbols.map((symbol) {
                    return DataRow(
                      cells: [
                        DataCell(Text(
                          symbol.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        )),
                        DataCell(Text(
                          symbol.dataType.cRepresentation,
                          style: TextStyle(
                            color: _getTypeColor(symbol.dataType),
                          ),
                        )),
                        DataCell(Text(symbol.category.name)),
                        DataCell(Icon(
                          symbol.isInitialized
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          size: 18,
                          color:
                              symbol.isInitialized ? Colors.green : Colors.grey,
                        )),
                        DataCell(Icon(
                          symbol.isUsed
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          size: 18,
                          color: symbol.isUsed ? Colors.green : Colors.orange,
                        )),
                        DataCell(Text(
                          symbol.scopeLevel == 0 ? 'Global' : 'Local',
                        )),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],

          const SizedBox(height: 24),

          // Semantic errors
          if (semanticResult.errors.isNotEmpty) ...[
            _buildSectionTitle('❌ Errores Semánticos', theme),
            const SizedBox(height: 12),
            ...semanticResult.errors.map((e) => _buildErrorCard(e, isDark)),
          ],

          // Warnings
          if (semanticResult.warnings.isNotEmpty) ...[
            const SizedBox(height: 24),
            _buildSectionTitle('⚠️ Advertencias', theme),
            const SizedBox(height: 12),
            ...semanticResult.warnings.map((w) => _buildErrorCard(w, isDark)),
          ],
        ],
      ),
    );
  }
}
