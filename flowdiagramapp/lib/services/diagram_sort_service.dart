import 'package:shared_preferences/shared_preferences.dart';
import '../models/diagram_sort.dart';

/// Recuerda el orden elegido para cada lista del inicio.
class DiagramSortService {
  static String _fieldKey(DiagramList list) => 'diagram_sort_${list.name}';
  static String _ascendingKey(DiagramList list) =>
      'diagram_sort_${list.name}_ascending';

  /// Lee el orden guardado; sin uno válido queda el predeterminado.
  Future<DiagramSort> load(DiagramList list) async {
    final prefs = await SharedPreferences.getInstance();
    final field =
        DiagramSortField.values.asNameMap()[prefs.getString(_fieldKey(list))];
    if (field == null || !list.fields.contains(field)) return list.defaultSort;
    return DiagramSort(
      field,
      ascending: prefs.getBool(_ascendingKey(list)) ?? field.startsAscending,
    );
  }

  Future<void> save(DiagramList list, DiagramSort sort) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_fieldKey(list), sort.field.name);
    await prefs.setBool(_ascendingKey(list), sort.ascending);
  }
}
