import 'flow_keywords.dart';
import 'saved_diagram.dart';

/// Dato por el que se ordena la lista de diagramas.
enum DiagramSortField {
  name(startsAscending: true),
  modified(startsAscending: false),
  created(startsAscending: false),

  /// Cantidad de nodos.
  size(startsAscending: false);

  const DiagramSortField({required this.startsAscending});

  /// Sentido al elegirlo: de la A a la Z, o lo más reciente o grande primero.
  final bool startsAscending;
}

/// Orden de una lista de diagramas.
class DiagramSort {
  const DiagramSort(this.field, {required this.ascending});

  DiagramSort.by(this.field) : ascending = field.startsAscending;

  final DiagramSortField field;
  final bool ascending;

  DiagramSort get reversed => DiagramSort(field, ascending: !ascending);

  /// Copia ordenada de [diagrams]. Los empates quedan por nombre, de la A a la
  /// Z en ambos sentidos.
  List<SavedDiagram> apply(List<SavedDiagram> diagrams) {
    final entries = [
      for (final diagram in diagrams)
        (diagram: diagram, name: _nameParts(diagram.name)),
    ];
    entries.sort((a, b) {
      final byName = _compareNames(a.name, b.name);
      final byField = switch (field) {
        DiagramSortField.name => byName,
        DiagramSortField.modified =>
          a.diagram.updatedAt.compareTo(b.diagram.updatedAt),
        DiagramSortField.created =>
          a.diagram.createdAt.compareTo(b.diagram.createdAt),
        DiagramSortField.size =>
          a.diagram.nodes.length.compareTo(b.diagram.nodes.length),
      };
      if (byField != 0) return ascending ? byField : -byField;
      if (byName != 0) return byName;
      return (a.diagram.id ?? 0).compareTo(b.diagram.id ?? 0);
    });
    return [for (final entry in entries) entry.diagram];
  }

  static final RegExp _part = RegExp(r'\d+|\D+');
  static final RegExp _digits = RegExp(r'^\d');
  static final RegExp _leadingZeros = RegExp(r'^0+(?=\d)');

  /// El nombre sin mayúsculas ni acentos, con sus números por separado.
  static List<String> _nameParts(String name) => [
        for (final part in _part.allMatches(FlowKeywords.fold(name.trim())))
          part[0]!.replaceFirst(_leadingZeros, ''),
      ];

  /// Compara los números por su valor: "Tarea 2" va antes que "Tarea 10".
  static int _compareNames(List<String> a, List<String> b) {
    for (var i = 0; i < a.length && i < b.length; i++) {
      final bothNumbers = _digits.hasMatch(a[i]) && _digits.hasMatch(b[i]);
      final byLength = a[i].length.compareTo(b[i].length);
      if (bothNumbers && byLength != 0) return byLength;
      final byText = a[i].compareTo(b[i]);
      if (byText != 0) return byText;
    }
    return a.length.compareTo(b.length);
  }

  @override
  bool operator ==(Object other) =>
      other is DiagramSort &&
      other.field == field &&
      other.ascending == ascending;

  @override
  int get hashCode => Object.hash(field, ascending);
}

/// Listas del inicio; cada una recuerda su propio orden.
enum DiagramList {
  own(DiagramSortField.values, DiagramSortField.modified),

  /// Sin fechas: todas las plantillas se guardan al instalar la app.
  templates(
    [DiagramSortField.name, DiagramSortField.size],
    DiagramSortField.name,
  );

  const DiagramList(this.fields, this._defaultField);

  /// Datos por los que se puede ordenar.
  final List<DiagramSortField> fields;
  final DiagramSortField _defaultField;

  DiagramSort get defaultSort => DiagramSort.by(_defaultField);
}
