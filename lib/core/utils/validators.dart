/// Validatori za formulare. Vraćaju poruku greške ili null ako je polje ispravno.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? requiredField(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName je obavezno polje';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email je obavezan';
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Unesi ispravnu email adresu';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Lozinka je obavezna';
    }
    if (value.length < 8) {
      return 'Lozinka mora imati najmanje 8 karaktera';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) {
      return 'Potvrdi lozinku';
    }
    if (value != original) {
      return 'Lozinke se ne poklapaju';
    }
    return null;
  }
}