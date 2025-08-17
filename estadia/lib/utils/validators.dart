class Validators {
  static String? validateNotEmpty(String? value) {
    if (value == null || value.isEmpty) {
      return 'Campo obligatorio';
    }
    return null;
  }

  static String? validateNumeric(String? value) {
    if (value == null || value.isEmpty) return 'Campo obligatorio';
    final n = num.tryParse(value);
    if (n == null) return 'Solo números';
    return null;
  }
}
