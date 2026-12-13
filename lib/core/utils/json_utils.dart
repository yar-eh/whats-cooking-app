/// Trims [value]; returns null for null, blank text and the literal "null"
/// (TheMealDB returns empty strings and "null" for missing fields).
String? cleanNullable(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  if (text.isEmpty || text.toLowerCase() == 'null') return null;
  return text;
}
