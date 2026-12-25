import 'package:flutter/material.dart';
import '../widgets/theme_selector_widget.dart';
import '../widgets/gradient_scaffold.dart';
import '../l10n/app_text.dart';

class ThemeSettingsScreen extends StatelessWidget {
  const ThemeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: tr('Configuración de Tema'),
      body: Container(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Información sobre los temas
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            tr('Sobre los temas'),
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        tr('Los temas cambian la apariencia de toda la aplicación, incluyendo:'),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      _buildFeatureItem(
                        context,
                        Icons.palette,
                        tr('Colores de fondo y elementos'),
                      ),
                      _buildFeatureItem(
                        context,
                        Icons.account_tree,
                        tr('Colores de nodos en diagramas'),
                      ),
                      _buildFeatureItem(
                        context,
                        Icons.bar_chart,
                        tr('Colores de gráficos y métricas'),
                      ),
                      _buildFeatureItem(
                        context,
                        Icons.text_fields,
                        tr('Colores de texto y bordes'),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Selector de temas
              const ThemeSelectorWidget(),

              const SizedBox(height: 16),

              // Preview de los temas
              _buildThemePreview(context),

              const SizedBox(height: 16),

              // Información adicional
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.tips_and_updates_outlined,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            tr('Consejos'),
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildTipItem(
                        context,
                        tr('El modo "Seguir sistema" cambia automáticamente entre claro y oscuro según la configuración de tu dispositivo.'),
                      ),
                      const SizedBox(height: 8),
                      _buildTipItem(
                        context,
                        tr('El modo oscuro puede ser más cómodo para trabajar en ambientes con poca luz.'),
                      ),
                      const SizedBox(height: 8),
                      _buildTipItem(
                        context,
                        tr('Tu preferencia de tema se guardará automáticamente.'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(BuildContext context, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipItem(BuildContext context, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '•',
          style: TextStyle(
            color: Theme.of(context).colorScheme.secondary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  Widget _buildThemePreview(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.visibility_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  tr('Vista previa del tema actual'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Muestra de colores primarios
            Row(
              children: [
                _buildColorSample(
                  context,
                  tr('Primario'),
                  Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                _buildColorSample(
                  context,
                  tr('Secundario'),
                  Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(width: 12),
                _buildColorSample(
                  context,
                  tr('Superficie'),
                  Theme.of(context).colorScheme.surface,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Muestra de elementos UI
            _buildUIPreview(context),
          ],
        ),
      ),
    );
  }

  Widget _buildColorSample(BuildContext context, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildUIPreview(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('Elementos de la interfaz'),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  child: Text(tr('Botón')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  child: Text(tr('Botón')),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            tr('Este es un ejemplo de texto normal en el tema actual.'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
